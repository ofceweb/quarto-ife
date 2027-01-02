"""Vérifie la structure des pages rendues du site de test.

Appelé par scripts/test-site.sh, avec le dossier _site/ et le journal du rendu :
    python3 scripts/check-structure.py <_site> <render.log>

Toutes les pages : un seul h1, aucun identifiant en double ni avec un chemin, aucun
lien de sommaire vers une section sans nom. Pages de tests/site-sans-www/defauts/ : textes gardés
tels qu'écrits, initiales accentuées rangées avec leur lettre de base, fiches
incomplètes dans la dernière section « Autres », avec un avertissement au rendu.
Noms des composants : anciens noms acceptés avec un avertissement, même
rendu qu'avec les nouveaux, et même table dans renames.lua et le README.
Boîtes : résumé lu dans `abstract`, encadrés et notes de Quarto numérotés,
titres de section hors du sommaire, repli, ancien `.exergue` avec un avertissement.
Liens des composants : même onglet vers ife.eco, nouvel onglet annoncé vers un autre site.
Article avec un PDF : même source Typst avec et sans la structure de page, contenu de marge
dans le texte, intertitres sous le titre de l'article, bibliographie dans l'article.
Statistiques : l'identifiant de la page, et rien avant l'accord du lecteur.
Pages anglaises : aucun libellé français entre l'en-tête et le pied de page, tous les libellés
traduits dans labels.lua, et liens de langue de la page gardés par la bande injectée.
"""
import collections
import pathlib
import re
import sys
from html import unescape
from urllib.parse import unquote

site = pathlib.Path(sys.argv[1])
log = pathlib.Path(sys.argv[2]).read_text(encoding="utf-8")
errors = []


def html(name):
    """Page rendue, sans ses commentaires HTML (ils citent parfois des balises)."""
    return re.sub(r"<!--.*?-->", "", (site / name).read_text(encoding="utf-8"), flags=re.S)


# --- Toutes les pages ---------------------------------------------------------
for page in sorted(site.rglob("*.html")):
    name = str(page.relative_to(site))
    text = html(name)
    h1 = len(re.findall(r"<h1[\s>]", text))
    if h1 != 1:
        errors.append(f"{name} : {h1} h1 au lieu d'un")
    for value, count in collections.Counter(re.findall(r'\sid="([^"]*)"', text)).items():
        if count > 1:
            errors.append(f'{name} : id="{value}" {count} fois')
    # Une page rangée dans un dossier garde des identifiants sans chemin.
    for value in re.findall(r'\s(?:id|aria-controls)="([^"]*\.\./[^"]*)"', text):
        errors.append(f'{name} : identifiant avec un chemin, « {value} »')
    if 'href="#ife-listing-"' in text:
        errors.append(f"{name} : lien de sommaire vers une section sans nom")


# --- Textes -------------------------------------------------------------------
def strip_div(text, cls):
    """Texte sans les blocs `<div class="cls…">`, sous-blocs compris."""
    out, pos = [], 0
    while True:
        m = re.compile(rf'<div(?: id="[^"]*")? class="{cls}').search(text, pos)
        if not m:
            return "".join(out) + text[pos:]
        start = m.start()
        out.append(text[pos:start])
        depth, pos = 0, len(text)
        for m in re.finditer(r"<(/?)(?:div|section)[\s>]", text[start:]):
            depth += -1 if m.group(1) else 1
            if depth == 0:
                pos = start + m.end()
                break


def expect(name, *parts):
    text = html(name)
    for part in parts:
        if part not in text:
            errors.append(f"{name} : « {part} » introuvable")


expect("defauts/titres.html", "- 0,3 % au T3 : la France recule",
       "2025. L’économie française a résisté")
expect("defauts/personne.html", "Responsable <em>X</em>")


# --- Listings en sections -----------------------------------------------------
def sections(name):
    """Sections de la page dans l'ordre : (titre, contenu jusqu'à la section suivante)."""
    text = html(name)
    heads = list(re.finditer(
        r'<h2 class="ife-listing__title[^"]*" id="ife-listing-(?!title")[^"]*"[^>]*>([^<]*)</h2>', text))
    return [(m.group(1), text[m.end():heads[i + 1].start() if i + 1 < len(heads) else len(text)])
            for i, m in enumerate(heads)]


def expect_sections(name, titles, members):
    found = sections(name)
    if [title for title, _ in found] != titles:
        errors.append(f"{name} : sections {[title for title, _ in found]} au lieu de {titles}")
        return
    content = dict(found)
    for person, title in members.items():
        if person not in content[title]:
            errors.append(f"{name} : « {person} » hors de la section {title}")


expect_sections("defauts/chercheurs.html", ["A", "B", "M", "S", "Autres"],
                {"José Álvarez": "A", "Šimić Ivana": "S", "Fiche sans nom": "Autres"})
expect_sections("defauts/gouvernance.html", ["Conseil", "Direction", "Autres"],
                {"Fiche sans groupe": "Autres"})
for person in ("Fiche sans nom", "Fiche sans groupe"):
    if f"« {person} » est rangé dans « Autres »" not in log:
        errors.append(f"rendu : pas d'avertissement pour « {person} »")


# --- Bloc de listing ----------------------------------------------------------
def columns(name):
    """Contenu des colonnes d'un bloc `.ife-listing` : {classe: HTML}."""
    text = html(name)
    out = {}
    for cls in ("ife-listing__aside", "ife-listing__filters", "ife-listing__results"):
        start = text.find(f'<div class="{cls}"')
        out[cls] = "" if start < 0 else text[start:]
    return out


# Sans sommaire : filtres à gauche, puis l'en-tête, les résultats et la pagination.
cols = columns("defauts/liste.html")
if cols["ife-listing__aside"]:
    errors.append("defauts/liste.html : colonne de sommaire sans sommaire")
left = cols["ife-listing__filters"][:len(cols["ife-listing__filters"]) - len(cols["ife-listing__results"])]
if 'class="ife-filters' not in left or "ife-listing__head" in left:
    errors.append("defauts/liste.html : les filtres ne sont pas seuls à gauche")
for part in ("ife-listing__head", "ife-pagination"):
    if part not in cols["ife-listing__results"]:
        errors.append(f"defauts/liste.html : « {part} » hors des résultats")
# Avec sommaire : le sommaire à gauche, les sections à droite.
cols = columns("defauts/gouvernance.html")
left = cols["ife-listing__aside"][:len(cols["ife-listing__aside"]) - len(cols["ife-listing__results"])]
if 'class="ife-toc"' not in left or "ife-listing__section" in left:
    errors.append("defauts/gouvernance.html : le sommaire n'est pas seul à gauche")
if "ife-listing__section" not in cols["ife-listing__results"]:
    errors.append("defauts/gouvernance.html : sections hors des résultats")


# --- Noms des composants ------------------------------------------------------
ROOT = pathlib.Path(__file__).resolve().parent.parent
LUA = (ROOT / "_extensions/ife-website/components/renames.lua").read_text(encoding="utf-8")
PAIR = r'(?:\["([^"]+)"\]|([\w-]+)) = "([^"]+)"'


def lua_table(name):
    """Table `renames.<name>` de renames.lua : [(clé, valeur ou sous-table)]."""
    body = re.search(r"^renames\." + name + r" = \{\n(.*?)^\}", LUA, re.S | re.M).group(1)
    items = []
    for m in re.finditer(r'^    (?:\["([^"]+)"\]|([\w-]+)) = (\{.*?\}|"[^"]*"),?$', body, re.S | re.M):
        key, value = m.group(1) or m.group(2), m.group(3)
        if value.startswith("{"):
            value = {(a or b): c for a, b, c in re.findall(PAIR, value)}
        else:
            value = value.strip('"')
        items.append((key, value))
    return items


lua_pairs = set()
for name in ("SHORTCODES", "ARGS", "KEYS", "ATTRS"):
    lua_pairs |= set(lua_table(name))
lua_pairs |= {("." + old, "." + new) for old, new in lua_table("CLASSES")}
for _, sub in lua_table("SUBKEYS"):
    lua_pairs |= set(sub.items())
for arg, sub in lua_table("VALUES"):
    lua_pairs |= {(f'{arg}="{old}"', f'{arg}="{new}"') for old, new in sub.items()}

# Section « Noms des composants » du README : dernier mot de chaque cellule.
readme = (ROOT / "README.md").read_text(encoding="utf-8")
names = readme.split("## Noms des composants", 1)[1].split("\n## ", 1)[0]
readme_pairs = set()
for old, new in re.findall(r"^\| `([^`]+)`[^|]* \| `([^`]+)` \|$", names, re.M):
    # `soussite: titre` et `.exergue titre` donnent `titre`.
    readme_pairs.add((old.split(" ")[-1], new.split(" ")[-1]))
for pair in sorted(lua_pairs - readme_pairs):
    errors.append(f"README : {pair[0]} → {pair[1]} manque dans « Noms des composants »")
for pair in sorted(readme_pairs - lua_pairs):
    errors.append(f"renames.lua : {pair[0]} → {pair[1]} du README n'y est pas")

# Chaque ancien nom donne un avertissement sur la page qui les écrit tous, et sur
# elle seule.
OLD_PAGES = {"defauts/anciens-noms.qmd", "defauts/ancien-article.qmd"}
warned = set(re.findall(r"(\S+) : « ([^»]+) » est un ancien nom, utilisez « ([^»]+) »", log))
for page, old, new in sorted(warned):
    if page not in OLD_PAGES:
        errors.append(f"rendu : {page} écrit l'ancien nom « {old} »")
pairs_warned = {(old.split(": ")[-1], new.split(": ")[-1]) for page, old, new in warned}
for old, new in sorted(lua_pairs):
    if (old, new) not in pairs_warned:
        errors.append(f"{sorted(OLD_PAGES)} : pas d'avertissement pour « {old} » → « {new} »")

# Même rendu avec les anciens et les nouveaux noms ; une clé écrite des deux façons
# garde la nouvelle.
def body(name):
    text = html(name)
    return re.sub(r"<title>.*?</title>", "", text.split("<body", 1)[1], flags=re.S)


# L'adresse de la page, partagée par le bloc Partager, diffère seule.
# L'ancien `.exergue` et l'encadré qui le remplace ont chacun leur boîte, vérifiée plus
# bas : la comparaison les retire.
if (strip_div(body("defauts/anciens-noms.html"), "ife-box").replace("anciens-noms", "nouveaux-noms")
        != strip_div(body("defauts/nouveaux-noms.html"), "ife-box")):
    errors.append("defauts/anciens-noms.html et nouveaux-noms.html diffèrent")
expect("defauts/nouveaux-noms.html", "Prévisions", "Chapeau de la rubrique", "1,2 %",
       "Rubrique avant", "Toutes les publications", "Titre de l", "Prénom Nom",
       "Source : test.", "ife-free-text", "ife-person-body", "ife-about-body")
if "Ancienne personne" in html("defauts/anciens-noms.html"):
    errors.append("defauts/anciens-noms.html : l'ancienne clé l'emporte sur la nouvelle")

# Article écrit avec les clés standard de Quarto : même contenu qu'avec l'ancien bloc
# `article`, auteurs en liste ou en texte, et un seul h1 (vérifié pour toutes les pages).
def main_block(name):
    return re.search(r"<main.*?</main>", html(name), re.S).group(0)


# L'adresse de la page, partagée par le bloc Partager, diffère seule.
if (main_block("defauts/ancien-article.html").replace("ancien-article", "nouvel-article")
        != main_block("defauts/nouvel-article.html")):
    errors.append("defauts/ancien-article.html et nouvel-article.html diffèrent")
expect("defauts/nouvel-article.html", "Article de test", "Prénom Nom", "Autre Nom",
       "F13, F14", "Lettre n°27", "Working paper")
expect("sous/article.html", "ife-band-article", "Prénom Nom", "Autre Nom")
# Sans bloc `ife-article` : l'article est lu dans les seules clés de Quarto.
expect("defauts/article-quarto.html", "ife-band-article", "Article aux clés de Quarto",
       'class="ife-article-info"', "2026", 'class="ife-article-authors"', "Prénom Nom")



# --- Boîtes : résumé, encadré, note -------------------------------------------
def boxes(name):
    """Boîtes de la page, dans l'ordre : (classes, HTML de la boîte)."""
    text = html(name)
    found = []
    for m in re.finditer(r'<div(?: id="[^"]*")? class="(ife-box(?: [^"]*)?)"', text):
        if "ife-box__" in m.group(1).split()[0]:
            continue
        rest = text[m.start():]
        depth = 0
        for d in re.finditer(r"<(/?)(?:div|section)[\s>]", rest):
            depth += -1 if d.group(1) else 1
            if depth == 0:
                found.append((m.group(1).split(), rest[:d.end()]))
                break
    return found


def plain(fragment):
    """Texte d'un fragment HTML, sans balises, espaces insécables compris."""
    text = re.sub(r"<[^>]+>", "", fragment).replace("&nbsp;", " ").replace("\xa0", " ")
    return re.sub(r"\s+", " ", text).strip()


def title(box):
    """Titre d'une boîte : (balise, texte sans balises), ou None."""
    m = re.search(r'<(h[2-6]|p)\b[^>]*class="[^"]*ife-box__title[^"]*"[^>]*>(.*?)</\1>', box, re.S)
    if not m:
        return None
    return m.group(1), plain(m.group(2))


def check_box(name, box, kind, tag, text, collapsible):
    classes, content = box
    if f"ife-box--{kind}" not in classes:
        errors.append(f"{name} : boîte {classes} au lieu de ife-box--{kind}")
    if ("ife-box--collapsible" in classes) != collapsible:
        errors.append(f"{name} : boîte « {text} » repliable={not collapsible}")
    got = title(content)
    want = None if tag is None else (tag, text)
    if got != want:
        errors.append(f"{name} : titre de boîte {got} au lieu de {want}")
    m = re.search(r'<(h[2-6])\b[^>]*class="[^"]*ife-box__title', content)
    # Hors du sommaire, et sans l'icône de lien de Quarto, qui mènerait en haut de la page.
    for cls in ("unlisted", "no-anchor"):
        if m and cls not in content[m.start():content.find(">", m.start())]:
            errors.append(f"{name} : titre de boîte « {text} » sans la classe {cls}")


page = "defauts/boites.html"
found = boxes(page)
expected = [
    ("abstract", "h2", "Résumé", True),
    ("tip", "h2", "Encadré 1. Avant les parties", False),
    ("tip", "h3", "Ancre libre", True),
    ("tip", "h3", "Encadré 2. Prévision en temps réel du PIB au 3e trimestre", True),
    ("tip", "h3", "Encadré sans identifiant", True),
    ("note", "h3", "Note 1. Les effets de chaînage", True),
    ("tip", None, None, True),
]
if len(found) != len(expected):
    errors.append(f"{page} : {len(found)} boîtes au lieu de {len(expected)}")
else:
    for box, (kind, tag, text, collapsible) in zip(found, expected):
        check_box(page, box, kind, tag, text, collapsible)
    abstract = found[0][1]
    for part in ("Premier paragraphe du résumé", "Second paragraphe du résumé",
                 '<a href="https://www.ofce.sciences-po.fr"', "<em>italique</em>"):
        if part not in abstract:
            errors.append(f"{page} : « {part} » absent du résumé")
    # Le corps de la boîte est la cible du bouton de repli : un identifiant.
    for _, content in found:
        if not re.search(r'<div id="[^"]+" class="ife-box__body"', content):
            errors.append(f"{page} : corps de boîte sans identifiant")
    if 'id="encadre-libre"' not in found[2][1].split(">", 1)[0]:
        errors.append(f"{page} : l'encadré non numéroté perd l'identifiant encadre-libre")
    if 'id="tip-deux"' not in found[3][1].split(">", 1)[0]:
        errors.append(f"{page} : l'encadré 2 ne porte pas l'identifiant tip-deux")
text = html(page)
# Renvoi : même numéro que le titre, lien vers la boîte.
xref = re.search(r'<a href="#tip-deux"[^>]*>(.*?)</a>', text, re.S)
if not xref or plain(xref.group(1)) != "encadré 2":
    errors.append(f"{page} : renvoi @tip-deux {xref and xref.group(1)!r} au lieu de « encadré 2 »")
if "callout-warning" not in text:
    errors.append(f"{page} : l'avertissement de Quarto a perdu son apparence")
if "box.js" not in text:
    errors.append(f"{page} : script de repli box.js absent")
# Sommaire : les trois parties, sans les titres des boîtes.
toc = re.search(r'<nav[^>]*class="[^"]*ife-toc.*?</nav>', text, re.S)
entries = {plain(e) for e in re.findall(r"<a [^>]*>(.*?)</a>", toc.group(0))} if toc else set()
if entries != {"Partie A", "Partie B", "Partie C"}:
    errors.append(f"{page} : sommaire {sorted(entries)} au lieu des trois parties")

page = "defauts/boites-sans-titre.html"
found = boxes(page)
if len(found) != 1:
    errors.append(f"{page} : {len(found)} boîtes au lieu d'une")
else:
    if "ife-box--abstract" not in found[0][0] or title(found[0][1]) is not None:
        errors.append(f"{page} : résumé sans titre attendu, trouvé {found[0][0]} {title(found[0][1])}")
    if "Résumé court, sans titre." not in found[0][1]:
        errors.append(f"{page} : texte du résumé absent")

page = "defauts/boites-sans-resume.html"
if 'class="ife-box' in html(page):
    errors.append(f"{page} : une boîte sans abstract, ou avec .ife-pull-quote")
# Journal du rendu de cette page : de sa ligne de progression à la suivante.
chunk = re.search(r"\] defauts/boites-sans-resume\.qmd(.*?)(?:\[\s*\d+/\d+\]|\Z)", log, re.S)
if chunk and re.search(r"WARNING|\(W\)", chunk.group(1)):
    errors.append("rendu : avertissement pour defauts/boites-sans-resume.qmd")

# Ancien `.exergue` : la boîte d'aujourd'hui, titre en <p>, et un avertissement qui
# propose le résumé ou l'encadré.
page = "defauts/anciens-noms.html"
found = boxes(page)
if len(found) != 1 or "ife-box--collapsible" not in found[0][0] or title(found[0][1]) != ("p", "Encadré 1"):
    errors.append(f"{page} : ancien .exergue mal rendu : {[b[0] for b in found]}")
if not re.search(r"defauts/anciens-noms\.qmd : « \.exergue » est un ancien nom, utilisez "
                 r"« \{\{< ife-article-abstract >\}\} » .*« \.callout-tip »", log):
    errors.append("rendu : pas d'avertissement pour .exergue qui propose le résumé et l'encadré")
found = boxes("defauts/nouveaux-noms.html")
if len(found) != 1 or "ife-box--tip" not in found[0][0]:
    errors.append("defauts/nouveaux-noms.html : encadré absent")


# --- Liens des composants : même onglet ou nouvel onglet ----------------------
# Une adresse d'ife.eco, même écrite en entier, reste dans l'onglet ; un autre site
# s'ouvre dans un nouvel onglet et le dit (« (nouvelle fenêtre) »). Les fichiers sont
# traités par le script de la page, que ce contrôle ne voit pas.
def links(name, href):
    """Liens de la page vers `href` : [(attributs de la balise, contenu)]."""
    return re.findall(rf'<a\s([^>]*href="{re.escape(href)}"[^>]*)>(.*?)</a>', html(name), re.S)


def expect_links(name, href, new_tab):
    found = links(name, href)
    if not found:
        errors.append(f"{name} : aucun lien vers {href}")
    for attrs, content in found:
        if ('target="_blank"' in attrs) != new_tab or ("(nouvelle fenêtre)" in content) != new_tab:
            where = "un nouvel onglet" if new_tab else "le même onglet"
            errors.append(f"{name} : le lien vers {href} ne s'ouvre pas dans {where}")


for href in ("https://ife.eco/ofce/pb/ife/4/", "http://ife.eco/ofce/agenda/",
             "https://www.IFE.eco/ofce/nowcast/"):
    expect_links("index.html", href, False)
for href in ("https://www.ofce.fr/", "https://www.cepii.fr/", "https://ife.economie.fr/"):
    expect_links("index.html", href, True)
expect_links("ofce.html", "https://ife.eco/", False)

# Boutons de marque de l'en-tête et du pied de page : la page de l'OFCE est sur
# ife.eco et reste dans l'onglet, le site du CEPII est un autre site.
for name, ofce in (("index.html", r"(?:\./|/)?ofce/"),
                   ("defauts/anglais-liste.html", r"https://ife\.eco/ofce/")):
    for part in ("header", "footer"):
        chrome = re.search(rf'<{part} class="ife-chrome.*?</{part}>', html(name), re.S)
        for brand, href, new_tab in (("ofce", ofce, False), ("cepii", r"https://www\.cepii\.fr/", True)):
            button = chrome and re.search(rf'<a class="[^"]*ife-brand-btn--{brand}"([^>]*)>(.*?)</a>', chrome[0], re.S)
            if not button or not re.search(rf'href="{href}"', button[1]):
                errors.append(f"{name} : bouton {brand} du {part} absent ou vers une autre adresse")
            elif ("target=" in button[1]) != new_tab or ("(nouvelle fenêtre)" in button[2]) != new_tab:
                where = "un nouvel onglet" if new_tab else "le même onglet"
                errors.append(f"{name} : le bouton {brand} du {part} ne s'ouvre pas dans {where}")


# --- Article avec un PDF --------------------------------------------------------
# La structure de page n'atteint pas le PDF : le source Typst est celui du texte seul.
def typst(name):
    return (site.parent / "defauts" / f"{name}.typ").read_text(encoding="utf-8")


if typst("article-pdf") != typst("article-pdf-nu"):
    errors.append("defauts/article-pdf.typ : la structure de page change le PDF")

page = "defauts/article-pdf.html"
text = html(page)
if re.search(r'class="[^"]*(?:column-margin|margin-aside|page-columns page-full)', body(page)):
    errors.append(f"{page} : contenu resté en marge")
headings = re.findall(r"<h([1-6])[^>]*>(Première partie|Sous-partie|Deuxième partie|Bibliographie)</h", text)
if headings != [("2", "Première partie"), ("3", "Sous-partie"), ("2", "Deuxième partie"), ("2", "Bibliographie")]:
    errors.append(f"{page} : intertitres {headings}")
if not 0 < text.find("Texte de la troisième partie") < text.find('id="refs"') < text.find('class="ife-share"'):
    errors.append(f"{page} : bibliographie hors de l'article")

if ">Article\u00a0: un PDF\u00a0?</h1>" not in unescape(text) or "<title>Article : un PDF ? –" not in text:
    errors.append(f"{page} : ponctuation du titre")

page = "defauts/article-sans-citation.html"
text = html(page)
if ">Bibliographie</h" in text or 'id="refs"' in text:
    errors.append(f"{page} : bibliographie vide affichée")
toc = re.search(r'<ul class="ife-toc__list">(.*?)</ul>', text, re.S)
entries = re.findall(r">([^<]+)</a>", toc.group(1)) if toc else []
if entries != ["Partie A", "Partie B", "Partie C", "Voir aussi"]:
    errors.append(f"{page} : sommaire {entries}")

# Adresse partagée : sous-dossier du site (`site-path`), sans `index.html`.
for name, url in (("defauts/dossier/index.html", "https://exemple.org/sous-site/defauts/dossier/"),
                  ("defauts/article-pdf.html", "https://exemple.org/sous-site/defauts/article-pdf.html")):
    shared = re.search(r'sharer\.php\?u=([^"&]*)', html(name))
    if not shared or unquote(shared.group(1)) != url:
        errors.append(f"{name} : adresse partagée {shared and unquote(shared.group(1))}, au lieu de {url}")


# --- Site dans un sous-dossier -------------------------------------------------
# Avec `ife-root`, les liens de la bande partent de la racine d'ife.eco.
name = "defauts/anglais-liste.html"
band = "".join(re.findall(r"<(?:header|footer)\b.*?</(?:header|footer)>", html(name), re.S))
hrefs = re.findall(r'href="([^"]*)"', band)
for url in ("https://ife.eco/", "https://ife.eco/blog/fr/", "https://ife.eco/#nos-outils",
            "https://ife.eco/legal/cookies.html"):
    if url not in hrefs:
        errors.append(f"{name} : pas de lien vers {url} dans la bande")
for url in hrefs:
    if not re.match(r"https?://|mailto:|#", url):
        errors.append(f"{name} : lien de la bande relatif au dépôt, {url}")


# --- Audience -------------------------------------------------------------------
# Un seul identifiant par page, et aucun script qui parte avant l'accord du lecteur.
for page in sorted(site.rglob("*.html")):
    name = str(page.relative_to(site))
    text = html(name)
    wanted = "G-TEST000000" if name == "defauts/anglais-liste.html" else "G-TRYS77TF8H"
    if set(re.findall(r"\bG-[A-Z0-9]{10}\b", text)) != {wanted}:
        errors.append(f"{name} : statistiques envoyées à {set(re.findall(r'G-[A-Z0-9]{10}', text))}")
    for script in re.findall(r"<script[^>]*>[^<]*", text):
        if re.search(r"googletagmanager|gtag\(", script) and 'type="text/plain"' not in script:
            errors.append(f"{name} : statistiques envoyées sans accord")


# --- Pages anglaises ------------------------------------------------------------
EXT = ROOT / "_extensions/ife-website"
source = (EXT / "components/labels.lua").read_text(encoding="utf-8")
table = re.search(r"^local EN = \{\n(.*?)^\}", source, re.S | re.M).group(1)
english = {a or b: c for a, b, c in
           re.findall(r"""^    \[(?:"([^"]*)"|'([^']*)')\] = "([^"]*)",$""", table, re.M)}
if len(english) != len(re.findall(r"^    \[", table, re.M)):
    errors.append("labels.lua : une ligne de la table EN n'est pas lue par ce contrôle")
for path in sorted(set(EXT.rglob("*.lua")) - {EXT / "components/labels.lua"}):
    for a, b in re.findall(r"""labels\.get\((?:"([^"]*)"|'([^']*)')\)""", path.read_text(encoding="utf-8")):
        if (a or b) not in english:
            errors.append(f"{path.relative_to(ROOT)} : « {a or b} » sans traduction dans labels.lua")


def labels_of(name):
    """Textes et attributs lus de la page, entre l'en-tête et le pied de page."""
    text = re.sub(r"<(script|style)\b.*?</\1>", "", html(name), flags=re.S)
    text = re.search(r"</header>(.*)<footer", text, re.S).group(1)
    skip = re.search(r'<a class="ife-skip-link"[^>]*>([^<]*)<', html(name)).group(1)
    found = re.findall(r'\s(?:aria-label|title|placeholder|alt)="([^"]+)"', text)
    found += re.findall(r">([^<]+)", text)
    return [skip] + [re.sub(r"\s+", " ", s).strip() for s in found if s.strip()]


french = {re.sub(r"<[^>]+>", "", fr).strip() for fr, en in english.items() if fr != en} - {":", "%s", ""}
for name in ("defauts/anglais-article.html", "defauts/anglais-liste.html"):
    texts = labels_of(name)
    for label in sorted(french):
        pattern = re.escape(label).replace("%s", ".+").replace("%d", r"\d+")
        if any(re.fullmatch(pattern + r"( \(.*\))?", s) for s in texts):
            errors.append(f"{name} : libellé français « {label} »")
    if any("Aller " in s for s in texts):
        errors.append(f"{name} : lien d'évitement en français")
expect("defauts/anglais-article.html", "Published on 3 Dec. 2026", "Skip to the contents",
       "Creative Commons licence", "deed.en", "By the same author", "Related articles")
for name, expected in (
    ("defauts/anglais-article.html",
     ("Box 1. A box", "Figure 1. A caption", "Table 1. A table", "See box 1, figure 1 and table 1.")),
    # La page a son propre `crossref`, sans les mots des encadrés.
    ("defauts/anglais-encadre.html", ("Box 1. A box", "See box 1.")),
):
    numbered = unescape(re.sub(r"<[^>]+>", "", html(name))).replace("\u00a0", " ")
    for words in expected:
        if words not in re.sub(r"\s+", " ", numbered):
            errors.append(f"{name} : « {words} » absent")
expect("defauts/anglais-liste.html", "Search the publications", "Card view",
       'lang="fr">', "External publication")

# Liens de langue : ceux de la page s'il y en a, « EN (Coming soon) » sinon.
nav = re.search(r'<nav class="ife-lang".*?</nav>', html("defauts/anglais-article.html"), re.S).group(0)
if ("data-page-links" not in nav or 'href="article-sans-citation.html"' not in nav
        or not re.search(r'aria-current="true" href="anglais-article.html"', nav) or "Coming soon" in nav):
    errors.append(f"defauts/anglais-article.html : liens de langue {nav}")
if "Coming soon" not in html("defauts/anglais-liste.html"):
    errors.append("defauts/anglais-liste.html : « Coming soon » attendu sans liens de langue")


if errors:
    print(f"{len(errors)} défaut(s) de structure :", file=sys.stderr)
    for line in errors:
        print("  " + line, file=sys.stderr)
    sys.exit(1)
print("Structure : un h1 par page, identifiants uniques, sections et textes attendus, "
      "anciens et nouveaux noms des composants, boîtes, liens des composants, article avec un PDF, statistiques, pages anglaises.")
