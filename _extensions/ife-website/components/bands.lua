-- Bandeaux pleine largeur : bandeau de publication, bandeau de page article.
-- Planche « C5 · Bandeaux » du design system.

-- Chargé par un shortcode ou un filtre, qui a déjà ajouté `ife-website/` aux chemins
-- de `require` : les modules partagés y portent le nom `components.<module>`.
local utils = require("components.utils")
local labels = require("components.labels")
local boutons = require("components.buttons")
local etiquettes = require("components.badges")

local bandeaux = {}

--- Boutons d'un bandeau de publication, empilés dans `<block>__actions`.
--- « Lire cet article » (`cta_*`, blanc) mène à la publication du bandeau.
--- « Nos publications » (`more_*`, contour) mène à la liste des publications.
--- Chaque bouton est omis sans lien, le conteneur sans bouton.
--- « Lire cet article » reçoit le titre de la publication en texte masqué :
--- plusieurs bandeaux d'une page portent ce libellé (RGAA 6.1).
--- Il porte `ife-band__cta`, que band-publication.js relie au titre de la publication.
--- @param block string Classe du bloc (`ecograph`, …)
--- @param item table
--- @return string
function bandeaux.publication_actions(block, item)
    local buttons = {}

    local url = utils.pick(item, "cta_url", "url")
    if url ~= "" then
        local label = utils.pick(item, "cta_label")
        if label == "" then label = labels.get("Lire cet article") end
        local subtitle = pandoc.utils.stringify(
            pandoc.read(utils.pick(item, "subtitle"), "markdown").blocks
        )
        table.insert(buttons, boutons.cta_button(
            label,
            url,
            "solid-light",
            "arrow",
            nil,
            subtitle ~= "" and (labels.get(" : ") .. subtitle) or nil,
            "ife-band__cta"
        ))
    end

    local more_url = utils.pick(item, "more_url")
    if more_url ~= "" then
        local more_label = utils.pick(item, "more_label")
        if more_label == "" then more_label = "Nos publications" end
        table.insert(buttons, boutons.cta_button(
            more_label,
            more_url,
            "outline-light",
            "arrow"
        ))
    end

    if #buttons == 0 then return "" end
    return utils.el("div", block .. "__actions", table.concat(buttons))
end

--- Bandeau de publication pleine largeur, image décorative en fond.
--- Thème (titre du bandeau), date, titre de la publication, extrait, auteurs, boutons.
--- Partagé par `ife-band-publication`, `ife-band-special` et `ife-band-ecograph`.
--- Les classes suivent le bloc : `<block>__title`, `<block>__date`, …
--- Le titre de la publication prend le niveau sous le thème.
--- Boutons : voir `bandeaux.publication_actions`.
--- Le titre de la publication (`ife-band__subtitle`) ouvre la publication au clic
--- via band-publication.js, sans second lien (voir le script).
--- @param block string Classe du bloc (`ecograph`, …)
--- @param item table
--- @param level number Niveau du thème (voir `utils.band_heading_level`)
--- @param title string Texte du thème, non échappé
--- @param extra_class string|nil Classes ajoutées à la section (filet de catégorie…)
--- @param title_html string|nil HTML du thème à la place de `title` (logo d'une marque)
--- @return string
function bandeaux.publication_band(block, item, level, title, extra_class, title_html)
    quarto.doc.add_html_dependency({
        name = "ife-band-publication",
        version = "0.1.0",
        scripts = { "../components/band-publication.js" },
    })

    return string.format([[
        <section class="ife-band ife-band--cover %s%s">
            %s
            <div class="ife-band__inner">
                <div class="ife-band__content">
                    %s
                    %s
                    %s
                    %s
                    %s
                    %s
                </div>
            </div>
        </section>
    ]],
        block,
        utils.to_str(extra_class) ~= "" and (" " .. extra_class) or "",
        utils.image_html(
            utils.pick(item, "image", "img", "cover"),
            "",
            "ife-band__media",
            true
        ),
        utils.el("h" .. level, block .. "__title", title_html or utils.html_escape(title)),
        etiquettes.pub_date(
            block .. "__date",
            utils.pick(item, "date"),
            utils.pick(item, "updated")
        ),
        utils.el(
            "h" .. (level + 1),
            block .. "__subtitle ife-band__subtitle",
            utils.rich_inline(utils.raw_pick(item, "subtitle"))
        ),
        utils.el(
            "p",
            block .. "__excerpt",
            utils.rich_inline(utils.raw_pick(item, "excerpt"))
        ),
        etiquettes.authors_html(utils.pick(item, "author"), block .. "__author"),
        bandeaux.publication_actions(block, item)
    )
end

--- Bandeau d'une page de listing d'une collection (Ecograph, blog) : nom de la collection
--- en titre de page, puis sa dernière publication (date, titre, extrait, auteurs, bouton),
--- comme l'Ecograph de l'accueil. Filet de couleur de la catégorie à gauche.
--- @param item table Dernière publication : `title`, `url`, `date`, `updated`, `excerpt`,
---   `authors`, `number`
--- @param opts table `title` (« L'Ecograph »), `category` (clé de couleur), `button`
---   (libellé du bouton, `{numero}` remplacé par `number`), `image` (fond décoratif, ou
---   `publication` pour l'image de la publication),
---   `level` (niveau du titre, voir `utils.band_heading_level` ; 1 par défaut)
--- @return string
function bandeaux.listing_band(item, opts)
    local label = utils.to_str(opts.button)
    if label == "" then label = labels.get("Lire cet article") end
    label = label:gsub("{numero}", utils.to_str(utils.pick(item, "number")))
    local band_item = {
        subtitle = utils.pick(item, "title"),
        date = utils.raw_pick(item, "date"),
        updated = utils.raw_pick(item, "updated"),
        excerpt = utils.pick(item, "excerpt"),
        author = utils.pick(item, "authors", "author"),
        cta_url = utils.pick(item, "url"),
        cta_label = label,
        image = opts.image == "publication" and utils.pick(item, "image") or opts.image,
    }
    local key = utils.to_str(opts.category)
    local stripe = "ife-band-category" .. (key ~= "" and (" ife-band-category--" .. key) or "")
    return bandeaux.publication_band("ife-band-listing", band_item, opts.level or 1, utils.to_str(opts.title), stripe)
end

--- Bandeau d'un sous-site (Prévision, Nowcast), en haut de page : nom du sous-site en
--- titre de page, service qui le publie (lien), date de publication et de mise à jour,
--- sur l'image fondue des bandeaux de publication, avec le filet de couleur de la
--- catégorie à gauche. Contenu : mêmes classes que `publication_band`.
--- Les champs `card-title` et `summary` du bloc `ife-subsite` servent à la carte du sous-site
--- dans les listes, pas au bandeau (voir `band/subsite.lua`).
--- @param item table Champs `title`, `author`, `author_url`, `date`, `updated`, `image`,
---   `category` (clé de couleur, `prevision` par défaut)
--- @param level number|nil Niveau du titre (voir `utils.band_heading_level`), 1 par défaut
--- @return string
function bandeaux.subsite_band(item, level)
    local block = "ife-band-subsite"
    local author = utils.html_escape(utils.pick(item, "author"))
    local author_url = utils.pick(item, "author_url")
    if author ~= "" and author_url ~= "" then
        author = string.format('<a href="%s"%s>%s%s</a>', utils.html_escape(author_url),
            utils.link_attrs(author_url), author, utils.new_window_hint(author_url))
    end
    local key = utils.to_str(utils.pick(item, "category"))
    if key == "" then key = "prevision" end
    return table.concat({
        '<section class="ife-band ife-band--cover ', block, ' ife-band-category ife-band-category--', key, '">',
        utils.image_html(utils.pick(item, "image"), "", "ife-band__media", true),
        '<div class="ife-band__inner"><div class="ife-band__content">',
        utils.el("h" .. (level or 1), block .. "__title", utils.html_escape(utils.pick(item, "title"))),
        utils.el("p", block .. "__author", author),
        etiquettes.pub_date(block .. "__date", utils.raw_pick(item, "date"), utils.raw_pick(item, "updated")),
        "</div></div>",
        "</section>",
    })
end

--- Menu secondaire d'un sous-site, sous son bandeau : une entrée par partie, qui déplie
--- la liste de ses rubriques (motif « disclosure » : bouton `aria-expanded`). L'entrée de
--- la partie en cours est en anthracite (`aria-current`), la rubrique en cours aussi.
--- Sur mobile, un bouton « Menu <sous-site> » ouvre le menu en fenêtre plein écran, comme
--- le sommaire d'un article ; la bande du menu reste collée sous le header au défilement
--- (`subsite/menu.js`). Sans script, toutes les listes restent dépliées.
--- @param cfg table `title` (nom du sous-site), `items` :
---   `{ { label, current, links = { { label, href, current } } } }`
--- @return string
function bandeaux.subsite_menu(cfg)
    local items = cfg.items or {}
    if #items == 0 then return "" end
    utils.add_panel_dependency()
    quarto.doc.add_html_dependency({
        name = "ife-menu-soussite",
        version = "0.1.0",
        scripts = { "../components/sticky-bar.js", "../subsite/menu.js" },
    })
    local title = utils.html_escape(utils.to_str(cfg.title))
    local html = {}
    for i, item in ipairs(items) do
        local id = "ife-subsite-nav-" .. i
        local links = {}
        for _, link in ipairs(item.links or {}) do
            local current = link.current == true
            table.insert(links, string.format(
                '<li><a class="ife-btn ife-btn--sous-menu" href="%s"%s>%s</a></li>',
                utils.html_escape(utils.to_str(link.href)),
                current and ' aria-current="page"' or "",
                utils.html_escape(utils.to_str(link.label))
            ))
        end
        table.insert(html, string.format(
            '<li class="ife-subsite-nav__item">'
                .. '<button type="button" class="ife-btn ife-btn--sous-menu" aria-expanded="true" aria-controls="%s"%s>'
                .. '<i class="bi bi-chevron-down" aria-hidden="true"></i>%s</button>'
                .. '<ul class="ife-subsite-nav__panel" id="%s">%s</ul></li>',
            id,
            item.current == true and ' aria-current="true"' or "",
            utils.html_escape(utils.to_str(item.label)),
            id,
            table.concat(links)
        ))
    end
    return table.concat({
        '<nav class="ife-subsite-nav" aria-label="Menu ', title, '">',
        '<button type="button" class="ife-subsite-nav__open" aria-haspopup="dialog" hidden>',
        '<span class="ife-subsite-nav__open-icon"><i class="bi bi-list" aria-hidden="true"></i></span>',
        "<span>Menu ", title, "</span></button>",
        -- Zone de la page : sur ordinateur et sans script, le menu reste affiché. Sur
        -- mobile, menu.js le déplace dans la fenêtre qui suit (components/panel.js).
        '<div class="ife-subsite-nav__content">',
        '<div class="ife-subsite-nav__head">',
        '<p class="ife-subsite-nav__title" id="ife-subsite-nav-title">Menu ', title, "</p>",
        '<button type="button" class="ife-nav-toggle ife-subsite-nav__close" aria-label="Fermer le menu" hidden>',
        '<i class="bi bi-x-lg" aria-hidden="true"></i></button>',
        "</div>",
        '<ul class="ife-subsite-nav__list">', table.concat(html), "</ul>",
        "</div>",
        '<dialog class="ife-subsite-nav__dialog" aria-labelledby="ife-subsite-nav-title"></dialog>',
        "</nav>",
    })
end

--- Bandeau de rubrique d'un sous-site (Prévision), en tête de la colonne de l'article :
--- titre de la rubrique, chapeau, temps de lecture, sur une image décorative fondue.
--- Chaque partie est omise si vide ; le bandeau entier, sans titre.
--- @param item table Champs `title`, `lead`, `reading_time`, `image`, `breadcrumb` (HTML
---   du fil d'Ariane, au-dessus du titre ; facultatif)
--- @param level number Niveau du titre (2 sous le bandeau du sous-site)
--- @return string
function bandeaux.rubrique_band(item, level)
    local title = utils.html_escape(utils.pick(item, "title"))
    if title == "" then return "" end
    return table.concat({
        '<section class="ife-band ife-band--cover ife-band-rubrique">',
        utils.image_html(utils.pick(item, "image"), "", "ife-band__media", true),
        '<div class="ife-band__inner"><div class="ife-band__content">',
        utils.to_str(item.breadcrumb),
        utils.el("h" .. (level or 2), "ife-band-rubrique__title", title),
        utils.el("p", "ife-band-rubrique__lead", utils.rich_inline(utils.raw_pick(item, "lead"))),
        etiquettes.reading_time(utils.pick(item, "reading_time")),
        "</div></div>",
        "</section>",
    })
end

--- Bandeau de page personne, en haut de page : photo, nom en titre de page, fonction,
--- description, mots-clés. Mêmes champs que la carte personne des résultats
--- (`cartes.card_person`). La photo est décorative : le nom est à côté.
--- Chaque partie est omise si vide ; le bandeau entier, sans nom.
--- @param item table Champs `title` (nom), `role`, `description`, `image`, `keywords`
--- @param level number Niveau du titre (voir `utils.band_heading_level`)
--- @return string
function bandeaux.person_band(item, level)
    local block = "ife-band-person"
    local name = utils.html_escape(utils.pick(item, "title"))
    if name == "" then return "" end
    return table.concat({
        '<section class="', block, '"><div class="', block, '__inner">',
        utils.image_html(utils.pick(item, "image"), "", block .. "__photo", true),
        '<div class="', block, '__content">',
        utils.el("h" .. (level or 1), block .. "__title", name),
        utils.el("p", block .. "__role", utils.html_escape(utils.pick(item, "role"))),
        utils.el("p", block .. "__description", utils.rich_inline(utils.raw_pick(item, "description"))),
        etiquettes.keywords_row(item.keywords),
        "</div></div>",
        "</section>",
    })
end

--- Bandeau de page article : titre, collection, temps de lecture, auteurs, codes JEL,
--- mots-clés. Image décorative en fond. Chaque partie est omise si vide.
--- La barre de couleur suit le type de contenu (`type`), comme le badge de catégorie.
--- @param item table Champs `title`, `type`, `collection`, `reading_time`, `authors`,
---   `jel`, `keywords`, `image`, `lang`
--- @param level number Niveau du titre (voir `utils.band_heading_level`)
--- @return string
function bandeaux.article_band(item, level)
    local class_name = "ife-band ife-band--cover ife-band-article ife-band-category"
    local key = etiquettes.category_key(utils.pick(item, "type"))
    if key then class_name = class_name .. " ife-band-category--" .. key end

    local authors = etiquettes.authors_html(utils.pick(item, "authors", "author"), "")
    if authors ~= "" then
        authors = string.format(
            '<p class="ife-band-article__authors"><span class="ife-band-article__by">%s</span><span>%s</span></p>',
            labels.get("Par"),
            (authors:gsub("^<p>", ""):gsub("</p>$", ""))
        )
    end

    local jel = utils.html_escape(utils.pick(item, "jel"))
    if jel ~= "" then
        jel = string.format(
            '<p class="ife-band-article__jel"><abbr title="Journal of Economic Literature" lang="en">JEL</abbr>%s%s</p>',
            labels.get(" : "), jel
        )
    end

    local tags = utils.el("div", "ife-band-article__tags", jel .. etiquettes.keywords_row(item.keywords))
    -- Lien d'évitement des auteurs et mots-clés : vers le contenu de l'article, ou vers
    -- le sommaire quand la page en a un (filtre `article/skip-links.lua`).
    local skip = ""
    if authors ~= "" or tags ~= "" then
        skip = '<a class="ife-skip-inline" href="#ife-article-content">' .. labels.get("Aller au contenu de l'article") .. "</a>"
    end

    return table.concat({
        '<section class="' .. class_name .. '">',
        utils.image_html(utils.pick(item, "image", "img", "cover"), "", "ife-band__media", true),
        '<div class="ife-band__inner"><div class="ife-band__content">',
        utils.el(
            "h" .. level,
            "ife-band-article__title",
            utils.title_html(utils.pick(item, "title")),
            utils.lang_attr(utils.pick(item, "lang"))
        ),
        utils.el("p", "ife-band-article__collection", utils.html_escape(utils.pick(item, "collection"))),
        etiquettes.reading_time(utils.pick(item, "reading_time")),
        skip,
        authors,
        tags,
        "</div></div>",
        "</section>",
    })
end

--- Bandeau Explorer d'une page de listing : image fondue, titre « Explorer », et la
--- liste des filtres actifs, vide au départ. Le script `band/explorer.js` met le
--- bandeau à jour quand les filtres changent (événement `ife:filters`) :
--- aucun filtre, « Explorer » ; un filtre, son nom (et la barre de couleur si c'est une
--- catégorie) ; plusieurs, « Explorer », un badge par filtre et le bouton « Réinitialiser »,
--- qui vide les filtres (événement `ife:filters-reset`, écouté par `listing/filters.js`).
--- Le titre reçoit le focus après ce bouton, qui disparaît (`tabindex="-1"`).
--- @param image string|nil Image de fond, décorative
--- Avec `fixed`, le titre ne change pas et le bandeau ne suit pas les filtres
--- (Gouvernance, Chercheurs : le titre nomme la page, la colonne montre les filtres).
--- @param title string|nil Titre par défaut (« Explorer »)
--- @param fixed boolean|nil Titre fixe, sans script ni badges
--- @param level number|nil Niveau du titre (voir `utils.band_heading_level`), 1 par défaut
--- @return string
function bandeaux.explorer_band(image, title, fixed, level)
    local default = utils.html_escape(utils.to_str(title) ~= "" and utils.to_str(title) or "Explorer")
    local tag = "h" .. (level or 1)
    if fixed then
        return table.concat({
            '<section class="ife-band ife-band--cover ife-band-explorer">',
            utils.image_html(image, "", "ife-band__media", true),
            '<div class="ife-band__inner"><div class="ife-band__content">',
            "<" .. tag .. ' class="ife-band-explorer__title">' .. default .. "</" .. tag .. ">",
            "</div></div>",
            "</section>",
        })
    end
    quarto.doc.add_html_dependency({
        name = "ife-explorer-band",
        version = "0.1.0",
        scripts = { "../band/explorer.js" },
    })
    return table.concat({
        '<section class="ife-band ife-band--cover ife-band-explorer" data-default-title="' .. default .. '">',
        utils.image_html(image, "", "ife-band__media", true),
        '<div class="ife-band__inner"><div class="ife-band__content">',
        "<" .. tag .. ' class="ife-band-explorer__title" tabindex="-1">' .. default .. "</" .. tag .. ">",
        -- Affiché par explorer.js avec les badges : il mène aux filtres de la page.
        '<a class="ife-skip-inline" href="#ife-filters" hidden>Sauter les filtres sélectionnés</a>',
        -- Badges et « Réinitialiser », affichés par explorer.js à partir de deux filtres.
        -- Le bouton est rendu ici, et non à chaque mise à jour des badges, pour ne pas
        -- perdre le focus.
        '<div class="ife-band-explorer__row" hidden>',
        '<ul class="ife-band-explorer__filters" aria-label="Filtres actifs" hidden></ul>',
        '<button type="button" class="ife-band-explorer__reset" hidden>',
        '<i class="bi bi-arrow-counterclockwise" aria-hidden="true"></i>',
        '<span>Réinitialiser<span class="visually-hidden"> les filtres</span></span>',
        "</button>",
        "</div>",
        "</div></div>",
        "</section>",
    })
end

return bandeaux
