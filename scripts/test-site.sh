#!/usr/bin/env bash
# Rend le site de test tests/site-sans-www/ avec l'extension du dépôt, puis
# vérifie que chaque image locale appelée par les pages rendues (src, srcset)
# et par leurs feuilles de style (url()) a un chemin relatif et existe dans
# _site/, à la racine comme dans le sous-dossier. Le site de test n'a pas de
# dossier www/ : une image appelée hors de l'extension y manque.
# Il vérifie aussi que des pages appellent les images attendues : un drapeau
# introuvable ou un bloc rendu vide disparaît sans casser aucun lien.
# Enfin, scripts/check-structure.py vérifie la structure des pages : un seul h1,
# des identifiants uniques, et les cas de tests/site-sans-www/defauts/.
#
# Le rendu se fait dans un dossier temporaire, où l'extension est installée
# sous _extensions/ofceweb/, comme le fait quarto add : le dépôt reste propre.
#
# Usage, depuis la racine du dépôt :
#   scripts/test-site.sh          rend, vérifie, puis supprime le rendu ;
#   scripts/test-site.sh --keep   garde le rendu et affiche son chemin.
set -euo pipefail

keep=false
case "${1:-}" in
  "") ;;
  --keep) keep=true ;;
  *) echo "Usage: scripts/test-site.sh [--keep]" >&2; exit 2 ;;
esac

if [ ! -d tests/site-sans-www ] || [ ! -d _extensions/ife ]; then
  echo "À lancer depuis la racine du dépôt quarto-ife." >&2
  exit 2
fi

tmp=$(mktemp -d)
if $keep; then
  trap 'echo "Rendu gardé : $tmp/site"' EXIT
else
  trap 'rm -rf "$tmp"' EXIT
fi

cp -r tests/site-sans-www "$tmp/site"
mkdir -p "$tmp/site/_extensions/ofceweb"
cp -r _extensions/ife _extensions/ife-website "$tmp/site/_extensions/ofceweb/"

(cd "$tmp/site" && quarto render > "$tmp/render.log" 2>&1; status=$?; tail -n 30 "$tmp/render.log"; exit "$status")

python3 - "$tmp/site/_site" <<'EOF'
import pathlib, re, sys
from urllib.parse import unquote, urlsplit

site = pathlib.Path(sys.argv[1])
pages = sorted(site.rglob("*.html"))
sheets = sorted(site.rglob("*.css"))
missing = []
checked = 0
# Images que chaque page doit appeler. Un drapeau introuvable est omis par
# badges.lua, et un bloc sans ses données est rendu vide : sans cette
# liste, leur disparition passerait inaperçue.
IMG = "site_libs/quarto-contrib/ife-img/"
expected = {
    "index.html": [IMG + "flags/it.svg"],
    "ofce.html": [IMG + "IFE-OFCE_logo_blanc.svg"],
    "sous/article.html": [IMG + f + "_icon.svg" for f in (
        "share", "mastodon", "linkedin", "facebook", "reddit", "twitter", "bluesky")],
}
called = {}

def local(ref):
    ref = ref.strip().strip("'\"")
    if not ref or ref.startswith(("#", "data:", "mailto:", "javascript:")):
        return None
    parts = urlsplit(ref)
    if parts.scheme or parts.netloc:
        return None
    return unquote(parts.path) or None

def check(owner, ref):
    global checked
    path = local(ref)
    if path is None:
        return
    checked += 1
    called.setdefault(owner, set()).add(path)
    # Un chemin absolu casse les pages ouvertes depuis le disque ou servies
    # dans un sous-dossier : seul un chemin relatif à la page est admis.
    if path.startswith("/"):
        missing.append(f"{owner.relative_to(site)} : {ref} (chemin absolu)")
        return
    if not (owner.parent / path).resolve().is_file():
        missing.append(f"{owner.relative_to(site)} : {ref}")

for page in pages:
    # Une image dans un commentaire HTML n'est pas chargée.
    html = re.sub(r"<!--.*?-->", "", page.read_text(encoding="utf-8"), flags=re.S)
    for ref in re.findall(r'<img[^>]*?\ssrc="([^"]*)"', html):
        check(page, ref)
    for srcset in re.findall(r'\ssrcset="([^"]*)"', html):
        for item in srcset.split(","):
            check(page, item.split()[0] if item.split() else "")
    for style in re.findall(r'style="([^"]*)"', html):
        for ref in re.findall(r'url\(([^)]*)\)', style):
            check(page, ref)
for sheet in sheets:
    css = sheet.read_text(encoding="utf-8")
    for ref in re.findall(r'url\(([^)]*)\)', css):
        check(sheet, ref)

if not pages:
    sys.exit("Aucune page rendue.")

# Images des cartes (publication, personne) en chargement différé : une carte
# masquée par la pagination ou un filtre ne télécharge pas son image.
cards = 0
for page in pages:
    html = page.read_text(encoding="utf-8")
    for wrapper, attrs in re.findall(r'<div class="(ife-card__media|ife-result__photo)"><img([^>]*)>', html):
        cards += 1
        if 'loading="lazy"' not in attrs:
            missing.append(f"{page.relative_to(site)} : image de carte ({wrapper}) sans loading=\"lazy\"")
if cards == 0:
    missing.append("aucune image de carte rendue : la vérification du chargement différé ne prouve rien")
for name, images in expected.items():
    page = site / name
    refs = {(page.parent / ref).resolve() for ref in called.get(page, ())}
    for image in images:
        if (site / image).resolve() not in refs:
            missing.append(f"{name} : {image} (attendue, non appelée)")
if missing:
    print(f"{len(missing)} problème(s) d'image dans _site/ :", file=sys.stderr)
    for line in missing:
        print("  " + line, file=sys.stderr)
    sys.exit(1)
print(f"{len(pages)} pages, {len(sheets)} feuilles de style : {checked} images locales, toutes présentes.")
EOF

# Structure des pages : h1, identifiants, sections et textes.
python3 scripts/check-structure.py "$tmp/site/_site" "$tmp/render.log"
