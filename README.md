# quarto-ife

L'extension Quarto `quarto-ife` porte la charte du site de l'IFE : le format `ife-html`, qui dessine l'en-tête, le pied de page et le style des pages, et le type de projet `ife-website`, qui déclare les shortcodes des blocs de la page d'accueil. C'est la seule source de cette extension, et chaque dépôt du site en installe une version publiée.

## Contenu

- `_extensions/ife/` fournit le format `ife-html`. `template.html` dessine la page, avec l'en-tête et le pied de page de `html/header.html` et `html/footer.html`. Le menu principal de l'en-tête vient de `menu.yml`, dont le commentaire décrit les clés d'une entrée, et ne propose que des pages qui existent. Le lien « Archives » du pied de page n'apparaît que si `menu.yml` définit son adresse, `ife-archives-url`. Le champ de recherche de l'en-tête (`html/ife-search.html`, avec le filtre `header/search.lua` d'`ife-website`) est retiré de l'en-tête tant que le moteur de recherche du site n'existe pas ; les recherches des listings fonctionnent sans lui. `sass/` porte la charte et le rendu visuel. `callouts.lua` met les encadrés et les notes de Quarto dans la boîte de l'IFE, que `box.js` replie. `brand.lua` choisit l'habillage selon la marque du dépôt et livre les images du format. `assets/img/` contient toutes les images du format, et `assets/` les fichiers communs de la bande, que le site sert sous `/assets/`.
- `scripts/` contient `build-assets.sh`, qui construit les fichiers communs de la bande, la feuille des images et le partiel des catégories (avec `categories-scss.lua`), `test-site.sh`, qui rend le site de test et vérifie ses images, et `poser-accroche.R`, qui prépare une page figée à recevoir la bande.
- `tests/site-sans-www/` est un site de test sans dossier `www/`, qui appelle les composants dont les pages affichent des images du format.
- `docs/injection-bande.md` décrit l'injection de la bande commune dans toutes les pages du site.
- `_extensions/ife-website/` définit le type de projet `ife-website`. Il pose le favicon et le bandeau cookies, et déclare les shortcodes des blocs, un fichier par bloc, rangé par famille : `band/`, `article/`, `listing/`, `home/`, `subsite/`, `person/`. Les modules partagés sont dans `components/`.

## Installer l'extension

Une version publiée est une étiquette `vX.Y.Z` du dépôt. Dans un projet Quarto, la fonction `update_quarto_ife()` du package [`ofceweb`](https://github.com/ofceweb/ofceweb) installe la dernière version publiée.

``` r
ofceweb::update_quarto_ife()
```

Sans `ofceweb`, l'extension s'installe à la racine du projet avec la version voulue.

``` bash
quarto add ofceweb/quarto-ife@v0.2.0 --no-prompt
```

Quarto nomme le dossier d'installation d'après le propriétaire du dépôt GitHub : l'extension arrive dans `_extensions/ofceweb/`, qui se commite avec le projet. Dans un projet de type `ife-website` dont l'extension manque, `quarto add` s'arrête sur ce type inconnu, alors que `update_quarto_ife()` l'installe sans difficulté.

## Déclarer la marque

Le champ `institution` de `_quarto.yml` déclare la marque du dépôt, et le format `ife-html` en tire l'habillage des pages.

``` yaml
institution: ofce
```

| `institution` | Habillage | Logo, dans `_extensions/ife/assets/img/` | Couleur d'accent |
|---|---|---|---|
| `ife`, ou champ absent | IFE | `IFE_Institut_logo_anthrancite.svg` | anthracite `#29242F` |
| `ofce` | IFE\|OFCE | `IFE-OFCE_logo_anthracite.svg` | bordeaux `#7D0000` |
| `cepii` | IFE\|CEPII | `IFE-CEPII_logo_anthracite.svg` | turquoise `#21606E` |

Une autre valeur produit un avertissement au rendu et l'habillage de l'IFE. Pour IFE|OFCE et IFE|CEPII, `<body>` porte la classe `ife-brand--ofce` ou `ife-brand--cepii`. La couleur d'accent est la variable CSS `--ife-accent`, que les styles des pages emploient à mesure que les maquettes en fixent l'usage.

## Images du format

Toutes les images que le format appelle sont dans `_extensions/ife/assets/img/` : logos, icônes de l'en-tête et du pied de page, masques, pictos des blocs et drapeaux. Au rendu, `brand.lua` les déclare à Quarto comme fichiers de la dépendance `ife-img`, avec la feuille `ife-images.css` qui porte les images des styles. Quarto les copie dans `_site/site_libs/quarto-contrib/ife-img/`, sans rien écrire dans le projet, et rend leur adresse relative à chaque page. Un projet n'a donc à copier aucune image du format : ses pages les affichent en local avec `quarto preview` et sur tout hébergement, y compris dans un sous-dossier.

Le thème n'appelle aucune image : Quarto cherche une image appelée par le thème dans le projet rendu, et le rendu échoue si elle manque. Une nouvelle image de style va dans `sass/_img-pages.scss`, ou dans `sass/_img-band.scss` si la bande l'emploie. En Lua, un composant appelle une image par `IMG .. "/fichier.svg"`, où `IMG` vaut `utils.IMG` de `components/utils.lua`, avec le nom du fichier écrit en entier : c'est ce chemin que `build-assets.sh --check` cherche dans `assets/img/`.

Le format suppose un site Quarto : une page rendue seule, hors d'un projet, range ses dépendances ailleurs que dans `site_libs/`, et ses images n'y sont pas.

Les images de contenu des pages, comme les illustrations des blocs, restent dans le projet qui les emploie.

L'image d'une carte de publication et la photo d'une carte de personne sont en chargement différé (`loading="lazy"`) : le navigateur ne les télécharge qu'à l'approche de l'écran, et pas du tout tant que la pagination ou un filtre masque la carte. Les images visibles dès l'ouverture, comme celles des bandeaux, se chargent tout de suite. `scripts/test-site.sh` vérifie que les images des cartes gardent cet attribut.

## Carte d'un sous-site et source d'une publication

Un sous-site (Prévisions, Nowcast) apparaît dans les listes de publications avec la carte de publication ordinaire. Son auteur la remplit dans le bloc `ife-subsite` de l'en-tête du sous-site, à côté des champs du bandeau, avec deux champs facultatifs que le bandeau n'affiche pas :

- `card-title`, le titre de la carte, un texte libre qui distingue chaque édition, par exemple « Prévision d'octobre 2026 ». S'il est vide, la carte reprend le nom du sous-site (`title`) ;
- `summary`, un résumé de deux ou trois lignes, écrit à part.

La carte reprend aussi l'auteur, les dates et l'image du bandeau. Sans image, elle n'en affiche pas. Son titre est son seul lien et mène au sous-site. Le Nowcast porte le badge de type « Nowcast », dans la couleur des prévisions. Le commentaire de `band/subsite.lua` décrit le bloc en entier.

Le champ `source` d'une publication donne son badge de source : `ife`, `ofce` (IFE|OFCE), `cepii` (IFE|CEPII), ou `externe` (« Publication externe ») pour une publication que l'IFE n'a pas produite. C'est ce champ qui compte, et non l'adresse du lien : une publication de l'IFE déposée sur HAL garde son badge IFE.

Le lien d'une carte, d'un bouton, d'un bandeau ou d'une actualité vers une page d'ife.eco s'ouvre dans le même onglet, que son adresse soit courte (`/ofce/prev/`) ou complète (`https://ife.eco/ofce/prev/`). Un lien vers un autre site ou vers un fichier, comme un PDF, s'ouvre dans un nouvel onglet.

## Catégories de contenu

Les catégories (Blog, Écographe, Prévision…) sont écrites à un seul endroit, `_extensions/ife/categories.yml` : leur clé, leur couleur, les textes qui les reconnaissent dans le libellé d'une publication, et la langue de ce libellé s'il n'est pas en français. L'étiquette, le filet des bandeaux et les filtres en prennent la couleur. Après une modification, `scripts/build-assets.sh` réécrit `sass/base/_categories.scss`, et `scripts/build-assets.sh --check` échoue tant que ce n'est pas fait.

## Page de listing

Une page de listing (Explorer, Blog, Gouvernance…) écrit ses composants dans un seul bloc `::: {.ife-listing}`, dans l'ordre voulu. L'extension les range en colonnes : le sommaire et les filtres à gauche, tout le reste à droite. Le commentaire de `_extensions/ife-website/listing/layout.lua` donne un exemple. Un bloc qui contient déjà sa structure intérieure (`.ife-listing__inner`), écrite à la main, reste tel quel.

Une page de listing contient tous ses éléments, et la pagination, les filtres et la recherche ne font que masquer ceux qui ne s'affichent pas.

## Résumé, encadré et note

Le résumé, l'encadré et la note d'un article prennent la même boîte grise bordée, au coin coupé. Une boîte plus haute que deux lignes est repliée, avec un bouton « Lire la suite » ; `collapse="false"` la laisse ouverte, sans bouton. C'est l'inverse de Quarto, où un bloc est ouvert sauf `collapse="true"`. Le titre de la boîte est un titre de section, qui n'entre pas dans le sommaire.

- **Résumé** : `{{< ife-article-abstract title="Résumé" >}}` affiche le texte de la clé `abstract` de l'en-tête, là où la page écrit le shortcode. Sans `title`, la boîte n'a pas de titre ; sans `abstract`, rien ne s'affiche. Le shortcode est réservé aux articles : sur une autre page, Quarto affiche déjà `abstract` dans le bloc de titre.
- **Encadré** : `::: {#tip-nom .callout-tip title="Titre"}`, comme dans les documents de l'OFCE. Quarto le numérote (« Encadré 1. Titre ») et `@tip-nom` y renvoie (« encadré 1 »). Sans identifiant `#tip-…`, il n'est pas numéroté.
- **Note** : `::: {#nte-nom .callout-note title="Titre"}`, numérotée « Note 1. Titre ».

L'encadré et la note prennent la boîte dans tout document au format `ife-html`, même rendu seul. Les autres blocs de Quarto (`callout-warning`, `callout-important`, `callout-caution`) gardent leur apparence.

## Article avec un PDF

Un article peut produire sa page et un PDF à partir du même fichier, avec un format Typst à côté d'`ife-html`. La structure de la page, c'est-à-dire les blocs `.ife-article*`, n'existe que dans la page : le PDF contient le texte seul, avec la mise en page de son format. Une bande pleine largeur s'écrit alors en HTML brut (`<div class="column-screen">`), parce que la classe `column-screen` d'un bloc Markdown change aussi la mise en page du PDF.

Dans la page, le texte de l'auteur s'adapte à la structure (`_extensions/ife-website/article/page-layout.lua`) :

- un contenu écrit pour la marge (`.column-margin`, `.aside`) s'affiche dans le texte, là où il est écrit, car la colonne de droite porte les boutons de l'article ;
- quand le texte a des intertitres de niveau 1, tous descendent d'un niveau, et le titre du bandeau reste le seul `<h1>` ;
- un bloc `.ife-links` qui ne contient que la bibliographie (`::: {#refs}`) disparaît quand le texte ne cite aucune référence.

## Page en anglais

Une page dont la langue est l'anglais (`lang: en`) affiche en anglais les libellés de l'article et de la liste, textes pour lecteurs d'écran compris, ainsi que les noms des graphiques, des tableaux et des encadrés. Le menu et le pied de page restent en français.

Un composant écrit son libellé en français dans `labels.get("…")`, et `components/labels.lua` en donne la traduction. Un libellé sans traduction reste en français, avec un avertissement au rendu. Les composants de l'accueil, des sous-sites et des personnes n'ont pas de version anglaise.

Une page qui existe dans les deux langues déclare ses deux adresses, relatives à la page. L'en-tête y mène par « FR / EN ». Sans cette clé, il affiche « EN (Coming soon) ».

``` yaml
ife-lang-links:
  fr: "../../../fr/2026/mon-billet/"
  en: "../../../en/2026/mon-billet/"
```

## Site servi dans un sous-dossier

Un dépôt servi dans un sous-dossier d'ife.eco, comme le blog, déclare `ife-root: https://ife.eco` dans `_quarto.yml`. Les liens de l'en-tête et du pied de page écrits au rendu partent alors de la racine d'ife.eco. Sans cette clé, Quarto les rattache à la racine du dépôt, et ils sont faux quand `ife-band.js` ne remplace pas la bande.

## Statistiques de visite

Les visites sont comptées dans la propriété Google Analytics d'ife.eco. Un dépôt qui a la sienne la déclare dans `_quarto.yml` par la clé `ife-analytics`, et `ife-analytics: false` retire le script. Aucun appel ne part avant l'accord du lecteur dans le bandeau de cookies.

## Noms des composants

Les pages appellent les composants par des noms anglais préfixés par `ife-` : shortcodes (`{{< ife-band-info >}}`), clés de l'en-tête (`ife-subsite:`), réglages des blocs sous `extensions: ife-website:`, classes (`::: {.ife-links}`) et attributs. Un nom de plusieurs mots s'écrit avec des tirets (`more-url`). Les fichiers JSON de données gardent leurs noms (`intro_title`, `last_name`).

Les anciens noms français marchent encore pendant une version : ils donnent le même résultat, et le rendu affiche un avertissement qui nomme la page, l'ancien nom et le nouveau. La table ci-dessous est celle de `_extensions/ife-website/components/renames.lua`, et `scripts/check-structure.py` vérifie qu'elles disent la même chose.

**Shortcodes**, et leur bloc de réglages sous `extensions: ife-website:`

| Ancien nom | Nouveau nom |
|---|---|
| `bandeauinformatif` | `ife-band-info` |
| `bandeauspecial` | `ife-band-special` |
| `bandeaupublication` | `ife-band-publication` |
| `bandeaupresentation` | `ife-band-presentation` |
| `ecograph` | `ife-band-ecograph` |
| `bandeauexplorer` | `ife-band-explorer` |
| `bandeaulisting` | `ife-band-listing` |
| `bandeausoussite` | `ife-band-subsite` |
| `bandeaurubrique` | `ife-band-section` |
| `bandeaupersonne` | `ife-band-person` |
| `menusoussite` | `ife-subsite-menu` |
| `indicateurs` | `ife-subsite-indicators` |
| `actionsdonnees` | `ife-subsite-data-actions` |
| `rubriques` | `ife-subsite-pager` |
| `filtreslisting` | `ife-listing-filters` |
| `entetelisting` | `ife-listing-header` |
| `resultatslisting` | `ife-listing-results` |
| `pagination` | `ife-listing-pagination` |
| `autresresultats` | `ife-listing-others` |
| `sectionslisting` | `ife-listing-sections` |
| `sommairelisting` | `ife-listing-toc` |
| `alaune` | `ife-home-featured` |
| `actualite` | `ife-home-news` |
| `publications` | `ife-home-publications` |
| `outils` | `ife-home-tools` |
| `basesdedonnees` | `ife-home-databases` |
| `bandeauarticle` | `ife-article-band` |
| `infosarticle` | `ife-article-info` |
| `auteursarticle` | `ife-article-authors` |
| `partagerarticle` | `ife-article-share` |
| `actionsarticle` | `ife-article-actions` |
| `dumemeauteur` | `ife-article-same-author` |
| `articlessimilaires` | `ife-article-related` |
| `publicationspersonne` | `ife-person-publications` |

**Arguments des shortcodes, et leurs valeurs**

| Ancien nom | Nouveau nom |
|---|---|
| `titre` | `title` |
| `fixe` | `fixed` |
| `bouton` | `button` |
| `categorie` | `category` |
| `masquer` | `hide-title` |
| `toutes` | `all-url` |
| `passer` | `skip-label` |
| `par` | `group-by` |
| `group-by="lettre"` | `group-by="letter"` |
| `paginer` | `paginate` |
| `donnees` | `data` |
| `sujet` | `subject` |

**Clés de l'en-tête**

| Ancien nom | Nouveau nom |
|---|---|
| `article` | `ife-article` |
| `personne` | `ife-person` |
| `soussite` | `ife-subsite` |
| `soussite: titre` | `ife-subsite: title` |
| `soussite: auteur` | `ife-subsite: author` |
| `soussite: auteur_url` | `ife-subsite: author-url` |
| `soussite: categorie` | `ife-subsite: category` |
| `soussite: titre_carte` | `ife-subsite: card-title` |
| `soussite: resume` | `ife-subsite: summary` |
| `rubrique` | `ife-section` |
| `rubrique: titre` | `ife-section: title` |
| `rubrique: chapeau` | `ife-section: lead` |
| `rubrique: reading_time` | `ife-section: reading-time` |
| `rubriques` | `ife-subsite-pager` |
| `rubriques: precedente` | `ife-subsite-pager: previous` |
| `rubriques: suivante` | `ife-subsite-pager: next` |
| `rubriques: precedente: titre` | `ife-subsite-pager: previous: title` |
| `indicateurs` | `ife-subsite-indicators` |
| `indicateurs: titre` | `ife-subsite-indicators: title` |
| `indicateurs: valeur` | `ife-subsite-indicators: value` |
| `indicateurs: icone` | `ife-subsite-indicators: icon` |
| `indicateurs: couleur` | `ife-subsite-indicators: color` |
| `indicateurs: texte` | `ife-subsite-indicators: text` |
| `menusoussite` | `ife-subsite-menu` |
| `article: reading_time` | `ife-article: reading-time` |

Un article écrit son titre, ses dates, ses auteurs, ses mots-clés, sa catégorie JEL, son image et sa langue avec les clés standard de Quarto (`title`, `date`, `date-modified`, `author`, `keywords`, `jel`, `image`, `lang`), comme les documents de l'OFCE. Le bloc `ife-article` ne garde que ce que Quarto n'a pas : `type`, `source`, `region`, `collection`, `reading-time`, `citation`, `bibtex`, `downloads` et `annexes`. Le bandeau de l'article porte le titre de la page, et le format n'affiche pas le titre de Quarto au-dessus. Un article écrit avec l'ancien bloc `article` est lu tel quel, avec un avertissement. Le format garde les dates en ISO (`date-format: iso`) : les composants les écrivent eux-mêmes en français.

**Réglages des blocs, sous `extensions: ife-website: <shortcode>:`**

| Ancien nom | Nouveau nom |
|---|---|
| `more_url` | `more-url` |
| `more_label` | `more-label` |
| `intro_title` | `intro-title` |
| `intro_text` | `intro-text` |

**Classes et attributs que les pages écrivent**

| Ancien nom | Nouveau nom |
|---|---|
| `.champ-libre` | `.ife-free-text` |
| `.liens` | `.ife-links` |
| `.exergue`, avec `titre` et `repliable` | résumé `{{< ife-article-abstract >}}` ou encadré `.callout-tip` (voir « Résumé, encadré et note ») |
| `.personne-body` | `.ife-person-body` |
| `.qui-sommes-nous-body` | `.ife-about-body` |
| `donnees` (graphique ou tableau) | `data` |

Les classes `.section` et `.outils`, que seuls les composants écrivent, deviennent `.ife-section-block` et `.ife-tools`, sans transition.

## Mettre à jour l'extension

Un dépôt de site appelle `update_quarto_ife()` en `pre-render` de son `_quarto.yml`, si bien qu'il récupère la dernière version publiée à chaque rendu, sur le poste comme dans son workflow GitHub. Si GitHub ne répond pas, le rendu garde la version présente et affiche un avertissement.

``` yaml
project:
  pre-render: Rscript -e "ofceweb::update_quarto_ife()"
```

Un dépôt de document (working paper, policy brief, prévision) garde la version installée à sa création, pour qu'un document publié garde sa présentation. Un appel à `ofceweb::update_quarto_ife()` le fait passer à la dernière version.

## Publier une version

Une modification de l'extension n'atteint aucun dépôt tant qu'elle n'est pas publiée. Pour publier une version :

1. Passer `version` au nouveau numéro dans `_extensions/ife/_extension.yml` et `_extensions/ife-website/_extension.yml`, qui gardent toujours le même.
2. Lancer `scripts/build-assets.sh`, qui reconstruit les fichiers communs de la bande à partir de l'en-tête, du pied de page et de leurs styles, ainsi que `ife-images.css`.
3. Lancer `scripts/test-site.sh`, qui rend le site de test sans `www/` et échoue si une image appelée par une page ou une feuille de style manque ou garde un chemin absolu.
4. Commiter, puis pousser `main`.
5. Vérifier avec `scripts/build-assets.sh --check` que les fichiers construits correspondent aux sources et qu'aucune image n'est appelée hors de `assets/img/`, puis créer sur GitHub l'étiquette `vX.Y.Z` et sa release.
6. Déployer `ife_webhome`, dont le rendu met en ligne les fichiers communs sous `/assets/` : une modification de la bande atteint alors toutes les pages, sans nouveau rendu des autres dépôts ([docs/injection-bande.md](docs/injection-bande.md)).

Les sites prennent la nouvelle version à leur rendu suivant.

Le blog garde les pages finies de ses billets et installe la dernière version à chaque rendu. Une version qui change la structure d'une page d'article demande donc un nouveau rendu complet du blog : ses pages enregistrées recevraient sinon des styles qui ne leur correspondent plus.
