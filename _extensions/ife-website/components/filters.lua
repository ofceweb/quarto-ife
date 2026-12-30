-- Filtres d'une page de listing (colonne de gauche).
-- Planche « Formulaires » du design system (select, champ date, bouton plein).

-- Chargé par un shortcode ou un filtre, qui a déjà ajouté `ife-website/` aux chemins
-- de `require` : les modules partagés y portent le nom `components.<module>`.
local utils = require("components.utils")
local labels = require("components.labels")
local etiquettes = require("components.badges")
local boutons = require("components.buttons")
local icones = require("components.icons")

local filtres = {}

-- Période : deux champs date côte à côte, « Du » et « Au ». Pour une date précise,
-- la même date dans les deux.
local function period_field(f)
    local id = "ife-filter-" .. f.id
    return string.format(
        '<fieldset class="ife-field ife-field--period">'
            .. '<legend class="ife-field__label">%s</legend>'
            .. '<div class="ife-field__pair">'
            .. '<div class="ife-field__col"><label class="ife-field__sublabel" for="%s-du">%s</label>'
            .. '<input class="ife-field__input" type="date" id="%s-du" name="%s-du" /></div>'
            .. '<div class="ife-field__col"><label class="ife-field__sublabel" for="%s-au">%s</label>'
            .. '<input class="ife-field__input" type="date" id="%s-au" name="%s-au" /></div>'
            .. "</div>"
            .. "</fieldset>",
        utils.html_escape(f.label), id, labels.get("Du"), id, f.id, id, labels.get("Au"), id, f.id
    )
end

-- Choix multiple : un bouton à l'allure de liste déroulante, qui déplie des cases à
-- cocher. Sans script, les cases restent visibles (filters.js les replie).
-- Les types de publication portent leur clé de couleur (`data-category`).
-- La case est dans son libellé : toute la ligne coche ou décoche.
local function choices_field(f)
    local id = "ife-filter-" .. f.id
    local options = {}
    for i, o in ipairs(f.options or {}) do
        local label = utils.to_str(utils.pick(o, "label"))
        local value = utils.to_str(utils.pick(o, "value"))
        if value == "" then value = label end
        local key = f.category and etiquettes.category_key(label) or nil
        table.insert(options, string.format(
            '<li><label><input type="checkbox" id="%s-%d" name="%s" value="%s"%s />'
                .. '<span>%s</span></label></li>',
            id, i, f.id, utils.html_escape(value),
            key and (' data-category="' .. key .. '"') or "",
            utils.html_escape(label)
        ))
    end
    return string.format(
        '<div class="ife-field ife-field--choices">'
            .. '<span class="ife-field__label" id="%s-label">%s</span>'
            .. '<button type="button" class="ife-select" aria-expanded="true" aria-controls="%s-options" '
            .. 'aria-labelledby="%s-label %s-value">'
            -- Vide : « - » affiché, « tous » lu par les lecteurs d'écran.
            .. '<span class="ife-select__value" id="%s-value"><span aria-hidden="true">-</span><span class="visually-hidden">' .. labels.get("tous") .. '</span></span>'
            .. '<i class="bi bi-chevron-down" aria-hidden="true"></i></button>'
            .. '<fieldset class="ife-select__options" id="%s-options">'
            .. '<legend class="visually-hidden">%s</legend><ul>%s</ul></fieldset>'
            .. "</div>",
        id, utils.html_escape(f.label), id, id, id, id, id,
        utils.html_escape(f.label), table.concat(options)
    )
end

--- Colonne de filtres d'un listing : titre, champs, bouton « Filtrer », choix de la vue
--- (carte ou liste). Sur ordinateur, la colonne est affichée ; sur mobile, un bouton
--- « Filtres » l'ouvre en fenêtre plein écran (`listing/filters.js`).
--- Le formulaire annonce les filtres choisis par l'événement `ife:filters`, que le
--- bandeau Explorer écoute ; la vue choisie, par `ife:view`.
--- @param fields table Champs : `{ id, label, type = "period" | "choices", category, options = { { label, value } } }`
--- @param opts table|nil `skip_label` : lien d'évitement vers les résultats (« Voir les publications » par
---   défaut). Sans champ (Gouvernance), seul le choix de la vue est rendu : ni titre
---   « Filtres », ni lien d'évitement, ni fenêtre sur mobile.
--- @return string
function filtres.listing_filters(fields, opts)
    opts = opts or {}
    utils.add_panel_dependency()
    utils.add_url_dependency()
    quarto.doc.add_html_dependency({
        name = "ife-filtres",
        version = "0.1.0",
        scripts = { "../components/sticky-bar.js", "../listing/filters.js" },
    })
    local html = {}
    for _, f in ipairs(fields) do
        if utils.to_str(f.id) ~= "" and utils.to_str(f.label) ~= "" then
            table.insert(html, f.type == "period" and period_field(f) or choices_field(f))
        end
    end
    local views = table.concat({
        '<div class="ife-filters__views" role="group" aria-label="', labels.get("Affichage des résultats"), '">',
        '<button type="button" aria-pressed="true" data-view="cards">', labels.get("Vision carte"), "</button>",
        '<button type="button" aria-pressed="false" data-view="list">', labels.get("Vision liste"), "</button>",
        "</div>",
    })
    if #html == 0 then
        return '<div class="ife-filters ife-filters--views">' .. views .. "</div>"
    end
    return table.concat({
        -- Cible de « Sauter les filtres sélectionnés » (bandeau Explorer).
        '<div class="ife-filters" id="ife-filters" tabindex="-1">',
        -- Sur ordinateur, passe la colonne de filtres (sur mobile, elle tient dans un bouton).
        '<a class="ife-skip-inline ife-filters__skip" href="#ife-listing-title">',
        utils.html_escape(utils.to_str(opts.skip_label) ~= "" and utils.to_str(opts.skip_label) or labels.get("Voir les publications")),
        "</a>",
        -- Affiché par filters.js quand la page a des autres résultats.
        '<a class="ife-skip-inline ife-filters__skip ife-filters__skip--others" href="#ife-other-results" hidden>', labels.get("Voir les autres résultats"), "</a>",
        '<button type="button" class="ife-filters__open" aria-haspopup="dialog" hidden>',
        '<span class="ife-filters__open-icon"><i class="bi bi-sliders" aria-hidden="true"></i></span>',
        "<span>", labels.get("Filtres"), "</span></button>",
        -- Colonne de la page : sans script, les filtres restent affichés. Sur mobile,
        -- filters.js la déplace dans la fenêtre qui suit (components/panel.js).
        '<div class="ife-filters__panel">',
        '<div class="ife-filters__head">',
        '<h2 class="ife-filters__title" id="ife-filters-title" tabindex="-1">', labels.get("Filtres"), "</h2>",
        '<button type="button" class="ife-nav-toggle ife-filters__close" aria-label="', labels.get("Fermer les filtres"), '" hidden>',
        '<i class="bi bi-x-lg" aria-hidden="true"></i></button>',
        "</div>",
        '<form class="ife-filters__form" aria-labelledby="ife-filters-title">',
        table.concat(html),
        '<button type="submit" class="ife-btn ife-btn--solid-dark ife-filters__submit">',
        icones.bi_icon("arrow"), "<span>", labels.get("Filtrer"), "</span></button>",
        -- Sous « Filtrer », affiché par filters.js tant qu'un filtre est appliqué.
        '<button type="button" class="ife-filters__reset" hidden>',
        '<i class="bi bi-arrow-counterclockwise" aria-hidden="true"></i>',
        '<span>', labels.get("Réinitialiser"), '<span class="visually-hidden">', labels.get(" les filtres"), "</span></span></button>",
        "</form>",
        views,
        "</div>",
        '<dialog class="ife-filters__dialog" aria-labelledby="ife-filters-title"></dialog>',
        "</div>",
    })
end

return filtres
