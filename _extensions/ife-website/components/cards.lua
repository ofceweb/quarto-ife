-- Cartes de publication : vue carte et vue liste.
-- Planche « C6 · Blocs et cartes de l'accueil » du design system.

-- Chargé par un shortcode ou un filtre, qui a déjà ajouté `ife-website/` aux chemins
-- de `require` : les modules partagés y portent le nom `components.<module>`.
local utils = require("components.utils")
local labels = require("components.labels")
local etiquettes = require("components.badges")
local boutons = require("components.buttons")

local cartes = {}

-- Image de carte cliquable, même lien que le titre (`card.js`).
local function add_card_script()
    quarto.doc.add_html_dependency({
        name = "ife-card",
        version = "0.1.0",
        scripts = { "../components/card.js" },
    })
end

--- En-tête d'une publication : badge de type, puce de langue. Omis si vide.
--- @param item table
--- @param class_name string
--- @return string
local function publication_head(item, class_name)
    return utils.el(
        "div",
        class_name,
        etiquettes.badge_type(utils.pick(item, "type", "kicker"))
            .. etiquettes.lang_chip(utils.pick(item, "lang"))
    )
end

--- Titre d'une publication, lié à son URL. Seul lien vers la publication. Omis si vide.
--- Publication en PDF : icône PDF collée au dernier mot (jamais seule sur sa ligne), et le
--- lien s'ouvre dans un nouvel onglet en le disant : « (PDF, nouvelle fenêtre) ».
--- @param item table
--- @param class_name string
--- @param level number|nil Niveau du titre, 3 par défaut
--- @return string
local function publication_title(item, class_name, level)
    local url = utils.pick(item, "url", 1)
    local title = utils.title_html(utils.pick(item, "title", 3))
    if title ~= "" and url ~= "" then
        local attrs, hint = utils.link_attrs(url), utils.new_window_hint(url)
        if etiquettes.is_pdf(url) then
            attrs = ' target="_blank" rel="noopener noreferrer"'
            hint = '<span class="visually-hidden">' .. labels.get(" (PDF, nouvelle fenêtre)") .. "</span>"
            local start, last = title:match("^(.-)(%S+)%s*$")
            -- Ponctuation précédée d'une espace (« décennies ? ») : le mot reste avec elle.
            if last:match("^%p+$") or last == "»" then
                local before, word = start:match("^(.-)(%S+%s+)$")
                if word then start, last = before, word .. last end
            end
            title = start .. '<span class="ife-pdf-end">' .. last .. etiquettes.pdf_icon() .. "</span>"
        end
        title = string.format(
            '<a href="%s"%s>%s%s</a>',
            utils.html_escape(url),
            attrs,
            title,
            hint
        )
    end
    return utils.el("h" .. (level or 3), class_name, title, utils.lang_attr(utils.pick(item, "lang")))
end

--- Carte de publication, vue carte : badge de type, langue, date, titre lié, extrait,
--- auteurs, image, mots-clés, source et temps de lecture. Chaque partie est omise si vide.
--- Mots-clés et source restent en bas de la carte (`ife-card__foot`), même sans mots-clés.
--- L'image est décorative (`alt=""`) et cliquable via card.js, sans second lien.
--- `opts.excerpt` et `opts.image` : `false` masque l'extrait ou l'image (carte courte).
--- `opts.level` : niveau du titre, 3 par défaut.
--- @param item table Champs `url`, `title`, `type`, `lang`, `date`, `updated`, `excerpt`,
---   `authors`, `image`, `keywords`, `source`, `region`, `reading_time`.
---   `source` : `ife`, `ofce`, `cepii`, ou `externe` pour une publication que l'IFE n'a
---   pas produite (badge « Publication externe »).
--- @param opts table|nil
--- @return string
function cartes.card(item, opts)
    opts = opts or {}
    add_card_script()

    local excerpt, image = "", ""
    if opts.excerpt ~= false then
        excerpt = utils.el(
            "p",
            "ife-card__excerpt",
            utils.rich_inline(utils.raw_pick(item, "excerpt", "subtitle", "description")),
            utils.lang_attr(utils.pick(item, "lang"))
        )
    end
    if opts.image ~= false then
        image = utils.image_html(
            utils.pick(item, "image", "img", "cover", 2),
            "",
            "ife-card__media",
            true,
            true
        )
    end

    return table.concat({
        '<article class="ife-card">',
        publication_head(item, "ife-card__head"),
        etiquettes.pub_date(
            "ife-card__date",
            utils.raw_pick(item, "date", "published"),
            utils.raw_pick(item, "updated")
        ),
        publication_title(item, "ife-card__title", opts.level),
        excerpt,
        etiquettes.authors_html(utils.pick(item, "authors", "author"), "ife-card__authors"),
        image,
        utils.el(
            "div",
            "ife-card__foot",
            etiquettes.keywords_row(item.keywords) .. etiquettes.source_line(item)
        ),
        "</article>",
    })
end

--- Carte de publication, vue liste : une ligne à trois colonnes, filet dessous.
--- Colonne 1 : badge de type, langue, date. Colonne 2 : titre lié, auteurs.
--- Colonne 3 : source, temps de lecture, mots-clés. Mêmes champs que `cartes.card`,
--- sans extrait ni image. Les colonnes s'empilent sous $ife-bp-nav.
--- `opts.level` : niveau du titre, 3 par défaut.
--- @param item table
--- @param opts table|nil
--- @return string
function cartes.card_row(item, opts)
    opts = opts or {}
    return table.concat({
        '<article class="ife-card-row">',
        '<div class="ife-card-row__meta">',
        publication_head(item, "ife-card-row__head"),
        etiquettes.pub_date(
            "ife-card-row__date",
            utils.raw_pick(item, "date", "published"),
            utils.raw_pick(item, "updated")
        ),
        "</div>",
        '<div class="ife-card-row__body">',
        publication_title(item, "ife-card-row__title", opts.level),
        etiquettes.authors_html(utils.pick(item, "authors", "author"), "ife-card-row__authors"),
        "</div>",
        '<div class="ife-card-row__aside">',
        etiquettes.source_line(item),
        etiquettes.keywords_row(item.keywords),
        "</div>",
        "</article>",
    })
end

--- Titre lié d'un résultat qui n'est pas une publication. Omis si vide.
--- @param item table
--- @return string
local function result_title(item)
    local url = utils.pick(item, "url")
    local title = utils.html_escape(utils.pick(item, "title"))
    if title ~= "" and url ~= "" then
        title = string.format('<a href="%s"%s>%s%s</a>', utils.html_escape(url),
            utils.link_attrs(url), title, utils.new_window_hint(url))
    end
    return utils.el("h3", "ife-result__title", title)
end

--- Cartes des « Autres résultats » (personne, page, événement) : un seul HTML pour les deux
--- vues, carte et liste ; les styles passent de l'une à l'autre (`listing/_others.scss`).

--- Carte d'une personne (« Autres résultats ») : photo, nom lié à sa fiche, fonction,
--- description, mots-clés. La photo est décorative (le nom est à côté) et cliquable
--- via card.js : même lien que le nom, sans second lien.
--- @param item table Champs `title` (nom), `url`, `role`, `description`, `image`, `keywords`
--- @return string
function cartes.card_person(item)
    add_card_script()
    return table.concat({
        '<article class="ife-result ife-result--person">',
        utils.image_html(utils.pick(item, "image"), "", "ife-result__photo", true, true),
        '<div class="ife-result__body">',
        result_title(item),
        utils.el("p", "ife-result__role", utils.html_escape(utils.pick(item, "role"))),
        utils.el("p", "ife-result__description", utils.html_escape(utils.pick(item, "description"))),
        "</div>",
        utils.el("div", "ife-result__aside", etiquettes.keywords_row(item.keywords)),
        "</article>",
    })
end

--- Carte d'une page du site (« Autres résultats ») : « Page : » et son titre, résumé (vue
--- carte seulement), bouton « Voir la page », qui porte le lien. Le titre de la page
--- complète le libellé du bouton en texte masqué (RGAA 6.1). Le titre est cliquable (card.js)
--- et ouvre le même lien, sans second lien : le bouton reste le seul accès clavier.
--- @param item table Champs `title`, `url`, `summary`
--- @return string
function cartes.card_page(item)
    add_card_script()
    local title = utils.pick(item, "title")
    return table.concat({
        '<article class="ife-result ife-result--page">',
        '<h3 class="ife-result__title ife-btn-trigger">Page : ' .. utils.html_escape(title) .. "</h3>",
        utils.el("p", "ife-result__summary", utils.html_escape(utils.pick(item, "summary"))),
        boutons.cta_button("Voir la page", utils.pick(item, "url"), "solid-dark", "arrow", nil, " : " .. title),
        "</article>",
    })
end

--- Carte d'un événement (« Autres résultats ») : titre lié, puis type, date et lieu
--- (`etiquettes.meta_line`, comme les actualités de l'accueil).
--- @param item table Champs `title`, `url`, `type`, `date`, `location`
--- @return string
function cartes.card_event(item)
    return table.concat({
        '<article class="ife-result ife-result--event">',
        result_title(item),
        etiquettes.meta_line(utils.pick(item, "type"), utils.raw_pick(item, "date"), utils.pick(item, "location")),
        "</article>",
    })
end

--- Section de publications : titre, publications en vue liste ou en vue carte, puis bouton
--- en bas à droite. Sert sous un article (« Du même auteur », « Articles similaires »).
--- Omise sans publication.
--- @param cfg table Configuration du bloc (`utils.block_config`) : `items`, `title`,
---   `more_url`, `more_label`
--- @param opts table `view` (`"list"` ou `"cards"`), `title` et `more_label` par défaut,
---   `light` (fond blanc), `id` (cible des liens d'évitement de la page article),
---   `more_hint` (texte masqué qui complète le bouton ; le titre de la section par défaut)
--- @return string
function cartes.card_section(cfg, opts)
    if #cfg.items == 0 then return "" end
    local title = cfg.title ~= "" and cfg.title or opts.title
    local items = {}
    for _, item in ipairs(cfg.items) do
        if opts.view == "cards" then
            table.insert(items, cartes.card(item, { excerpt = false, image = false }))
        else
            table.insert(items, cartes.card_row(item))
        end
    end
    local body = string.format(
        '<div class="ife-related__%s">%s</div>',
        opts.view == "cards" and "grid" or "list",
        table.concat(items)
    )
    local more = boutons.section_more_button({
        more_url = cfg.more_url,
        more_label = cfg.more_label ~= "" and cfg.more_label or opts.more_label,
    }, utils.to_str(opts.more_hint) ~= "" and opts.more_hint or title)
    if more ~= "" then
        body = body .. '<div class="ife-related__more">' .. more .. "</div>"
    end
    local class_name = "ife-related" .. (opts.light and " ife-related--light" or "")
    return utils.section_html(utils.section_header_html(title, "", ""), body, "", class_name, opts.id)
end

return cartes
