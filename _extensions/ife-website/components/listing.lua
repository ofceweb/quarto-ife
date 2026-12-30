-- Zone de résultats d'une page de listing : en-tête (titre, nombre de résultats,
-- recherche), liste des résultats, pagination.
-- Scripts : `listing/results.js` (en-tête, pagination), `listing/list.js` (liste).

-- Chargé par un shortcode ou un filtre, qui a déjà ajouté `ife-website/` aux chemins
-- de `require` : les modules partagés y portent le nom `components.<module>`.
local utils = require("components.utils")
local labels = require("components.labels")
local cartes = require("components.cards")
local boutons = require("components.buttons")
local article = require("components.article")

local listing = {}

-- Date et valeurs de filtres d'un résultat, lues par `listing/list.js`.
local function filter_attrs(item)
    local filters = type(item.filters) == "table" and item.filters or {}
    return string.format(' data-date="%s" data-filters="%s"',
        utils.html_escape(utils.to_str(item.date)),
        utils.html_escape(quarto.json.encode(filters)))
end

local function add_script()
    utils.add_url_dependency()
    quarto.doc.add_html_dependency({
        name = "ife-resultats",
        version = "0.1.0",
        -- Suggestions de la recherche des publications : le listing les charge lui-même,
        -- sans dépendre de la recherche du header.
        scripts = { "../components/suggestions.js", "../listing/results.js" },
    })
end

-- Vrai quand la page a un en-tête de résultats (`listing_head`) : il porte alors la
-- cible des liens d'évitement (`ife-listing-title`). Sinon, le bloc des sections la
-- porte (`listing_groups`).
local has_head = false

--- En-tête des résultats : titre, nombre de résultats (« 8 sur 150 résultats »), champ de
--- recherche dans les publications. Le nombre est annoncé aux lecteurs d'écran quand il
--- change, pas au chargement : `listing/results.js` pose `role="status"` une fois la
--- page chargée. Pendant la saisie, le champ suggère des titres et des auteurs
--- des publications filtrées (`components/suggestions.js`).
--- @param title string|nil Titre (« Publications » par défaut)
--- @param hidden boolean|nil Titre lu par les lecteurs d'écran seulement (Ecograph, blog :
---   le bandeau nomme déjà la collection)
--- @return string
function listing.listing_head(title, hidden)
    add_script()
    has_head = true
    local text = utils.html_escape(utils.to_str(title) ~= "" and utils.to_str(title) or labels.get("Publications"))
    return table.concat({
        '<div class="ife-listing__head">',
        -- Cible de « Voir les publications » et du focus après un changement de page.
        '<h2 class="ife-listing__title' .. (hidden and " visually-hidden" or "") .. '" id="ife-listing-title" tabindex="-1">' .. text .. "</h2>",
        -- Nombre de résultats et recherche restent ensemble, même quand ils passent sous
        -- le titre.
        '<div class="ife-listing__tools">',
        '<p class="ife-listing__count"></p>',
        '<form class="ife-search ife-listing__search" role="search">',
        '<label class="visually-hidden" for="ife-listing-search">', labels.get("Rechercher dans les publications"), "</label>",
        '<input class="ife-search__input" id="ife-listing-search" type="search" name="q" placeholder="', labels.get("Rechercher"), '" autocomplete="off"',
        ' role="combobox" aria-autocomplete="list" aria-expanded="false" aria-controls="ife-listing-suggestions">',
        '<button class="ife-search__btn" type="submit" aria-label="', labels.get("Lancer la recherche"), '">',
        '<i class="bi bi-search" aria-hidden="true"></i></button>',
        '<div class="ife-suggest" id="ife-listing-suggestions" role="listbox" aria-label="', labels.get("Suggestions"), '" hidden></div>',
        '<p class="ife-suggest__status visually-hidden" role="status"></p>',
        "</form>",
        "</div>",
        "</div>",
    })
end

-- Carte d'un résultat selon son type (`kind`). Une publication porte ses deux vues
-- (carte et ligne) ; les autres résultats, un seul HTML pour les deux vues.
local CARDS = { personne = cartes.card_person, page = cartes.card_page, evenement = cartes.card_event }

-- Ordre des « Autres résultats » ; dans chaque type, l'ordre du JSON.
local OTHERS_ORDER = { "evenement", "page", "personne" }

local function card_html(item)
    local card = CARDS[utils.to_str(item.kind)]
    if card then return card(item) end
    return cartes.card(item) .. cartes.card_row(item)
end

-- Majuscules latines accentuées (Latin-1 et Latin étendu A) ramenées à leur lettre de
-- base, pour trier et regrouper par initiale : Á avec A, Š avec S. Le texte passe d'abord
-- en majuscules (`pandoc.text.upper`, qui connaît l'UTF-8) : une seule casse suffit.
local BASE_LETTERS = {
    ["À"] = "A", ["Á"] = "A", ["Â"] = "A", ["Ã"] = "A", ["Ä"] = "A", ["Å"] = "A", ["Ā"] = "A", ["Ă"] = "A", ["Ą"] = "A",
    ["Ç"] = "C", ["Ć"] = "C", ["Ĉ"] = "C", ["Ċ"] = "C", ["Č"] = "C",
    ["Ď"] = "D", ["Đ"] = "D",
    ["È"] = "E", ["É"] = "E", ["Ê"] = "E", ["Ë"] = "E", ["Ē"] = "E", ["Ĕ"] = "E", ["Ė"] = "E", ["Ę"] = "E", ["Ě"] = "E",
    ["Ĝ"] = "G", ["Ğ"] = "G", ["Ġ"] = "G", ["Ģ"] = "G",
    ["Ĥ"] = "H", ["Ħ"] = "H",
    ["Ì"] = "I", ["Í"] = "I", ["Î"] = "I", ["Ï"] = "I", ["Ĩ"] = "I", ["Ī"] = "I", ["Ĭ"] = "I", ["Į"] = "I", ["İ"] = "I",
    ["Ĵ"] = "J",
    ["Ķ"] = "K",
    ["Ĺ"] = "L", ["Ļ"] = "L", ["Ľ"] = "L", ["Ŀ"] = "L", ["Ł"] = "L",
    ["Ñ"] = "N", ["Ń"] = "N", ["Ņ"] = "N", ["Ň"] = "N",
    ["Ò"] = "O", ["Ó"] = "O", ["Ô"] = "O", ["Õ"] = "O", ["Ö"] = "O", ["Ø"] = "O", ["Ō"] = "O", ["Ŏ"] = "O", ["Ő"] = "O",
    ["Ŕ"] = "R", ["Ŗ"] = "R", ["Ř"] = "R",
    ["Ś"] = "S", ["Ŝ"] = "S", ["Ş"] = "S", ["Š"] = "S",
    ["Ţ"] = "T", ["Ť"] = "T", ["Ŧ"] = "T",
    ["Ù"] = "U", ["Ú"] = "U", ["Û"] = "U", ["Ü"] = "U", ["Ũ"] = "U", ["Ū"] = "U", ["Ŭ"] = "U", ["Ů"] = "U", ["Ű"] = "U", ["Ų"] = "U",
    ["Ŵ"] = "W",
    ["Ý"] = "Y", ["Ŷ"] = "Y", ["Ÿ"] = "Y",
    ["Ź"] = "Z", ["Ż"] = "Z", ["Ž"] = "Z",
}

--- Texte en capitales, lettres latines sans accent : clé de tri et initiale.
local function sort_key(text)
    local s = pandoc.text.upper(utils.to_str(text))
    return (s:gsub("[\xC3-\xC5][\x80-\xBF]", BASE_LETTERS))
end

-- Titre de la dernière section d'un listing en sections : fiches sans nom ou sans
-- groupe, et initiales hors de A-Z.
local OTHERS = "Autres"

--- Identifiant tiré d'un titre : « Membres du conseil » → `membres-du-conseil`.
local function slug(text)
    return (sort_key(text):lower():gsub("[^%w]+", "-"):gsub("^%-+", ""):gsub("%-+$", ""))
end

-- Navigation d'une pagination, remplie par `listing/results.js`.
local function pagination_nav(class_name, label)
    return table.concat({
        '<nav class="', class_name, '" aria-label="', label, '" hidden>',
        '<p class="ife-pagination__count"></p>',
        '<div class="ife-pagination__pager">',
        '<button type="button" class="ife-pagination__btn" data-page="prev" aria-label="', labels.get("Page précédente"), '">',
        '<i class="bi bi-chevron-left" aria-hidden="true"></i></button>',
        '<span class="ife-pagination__current" aria-current="page"></span>',
        '<button type="button" class="ife-pagination__btn" data-page="next" aria-label="', labels.get("Page suivante"), '">',
        '<i class="bi bi-chevron-right" aria-hidden="true"></i></button>',
        "</div>",
        '<p class="ife-pagination__pages" aria-hidden="true"></p>',
        "</nav>",
    })
end

--- Section de résultats d'un listing : titre facultatif, nombre de résultats facultatif,
--- liste de cartes. Toutes les sections d'une page suivent les filtres et la vue (carte
--- ou liste) ; `listing/list.js` les filtre, cherche et pagine ensemble.
--- Omise sans résultat.
--- @param items table Résultats : publications (champs de `cartes.card`), ou autres
---   résultats avec `kind` (`personne`, `page`, `evenement`). Chacun porte `date` et
---   `filters` : `{ type = { "Working paper" }, theme = { … } }`, avec les noms et
---   valeurs des filtres de la page.
--- @param opts table
---   `title` : titre (h2) ; sans titre, la section n'a pas d'en-tête.
---   `id` : identifiant du titre (cible d'un lien d'évitement).
---   `count` : nombre de résultats à côté du titre.
---   `search` : la recherche de l'en-tête porte sur la section.
---   `paged` : la section est paginée, avec les autres sections paginées de la page, dans
---   l'ordre de la page.
---   `keep` : la section reste affichée sans résultat après filtrage (son nombre dit
---   « Aucun résultat ») ; sinon elle disparaît, titre compris.
---   `per_page` : la section a sa propre pagination, de ce nombre de résultats.
---   `any` : un résultat s'affiche dès qu'un seul filtre choisi lui correspond (voir
---   `listing/list.js`) ; sans filtre choisi, la section est vide.
---   `list` : `results` (publications : grille de deux cartes) ou `others` (autres
---   résultats : grille de cartes étroites).
---   `class` : classe ajoutée à la section.
--- @return string
function listing.listing_section(items, opts)
    -- `results.js` avant `list.js` : il écoute déjà quand la liste annonce son premier
    -- affichage (nombres de résultats, pagination), même si la page n'a pas d'en-tête.
    add_script()
    utils.add_url_dependency()
    quarto.doc.add_html_dependency({
        name = "ife-liste",
        version = "0.1.0",
        scripts = { "../listing/list.js" },
    })
    local html = {}
    for _, item in ipairs(items) do
        table.insert(html, string.format(
            '<li class="ife-results__item"%s>%s</li>',
            filter_attrs(item),
            card_html(item)
        ))
    end
    if #html == 0 then return "" end

    local head = ""
    local title = utils.html_escape(utils.to_str(opts.title))
    local id = utils.to_str(opts.id)
    if title ~= "" then
        -- Identifiant stable, tiré du titre : cible du sommaire (`listing_toc`).
        if id == "" then id = "ife-listing-" .. slug(opts.title) end
        head = table.concat({
            '<div class="ife-listing__head ife-listing__section-head">',
            -- Cible d'un lien d'évitement, et du focus après un changement de page.
            '<h2 class="ife-listing__title" id="', id, '" tabindex="-1">', title, "</h2>",
            opts.count and '<p class="ife-listing__count"></p>' or "",
            "</div>",
        })
    end
    local list = opts.list == "others" and "ife-others" or "ife-results"
    local class_name = "ife-listing__section"
    if utils.to_str(opts.class) ~= "" then class_name = class_name .. " " .. opts.class end
    return table.concat({
        '<section class="', class_name, '"',
        head ~= "" and (' aria-labelledby="' .. id .. '"') or "",
        ' data-search="', opts.search and "true" or "false", '"',
        ' data-paged="', opts.paged and "true" or "false", '"',
        opts.keep and " data-keep" or "",
        opts.any and " data-any" or "",
        opts.per_page and (' data-per-page="' .. opts.per_page .. '"') or "",
        ">",
        head,
        -- `role="list"` : sans puces, Safari ne lit plus la liste comme une liste.
        '<ul class="', list, " ", list, '--cards" role="list">', table.concat(html), "</ul>",
        opts.per_page and pagination_nav("ife-pagination ife-pagination--section", "Pagination : " .. title) or "",
        "</section>",
    })
end

--- Publications d'un listing (Explorer, Ecograph, blog), sous l'en-tête des résultats :
--- section sans titre, cherchable et paginée. Sans script, toutes les publications
--- s'affichent en vue carte.
--- @param items table Publications (voir `listing_section`)
--- @return string
function listing.listing_results(items)
    return listing.listing_section(items, { search = true, paged = true, keep = true })
end

--- Autres résultats, sous les publications : événements, puis pages du site, puis personnes.
--- Section titrée avec son nombre de résultats, non cherchée, avec sa propre pagination
--- (6 par page). Un résultat s'affiche dès qu'un seul filtre choisi lui correspond. La
--- section, titre compris, n'apparaît que lorsqu'elle a au moins un résultat : sans filtre
--- choisi, elle est masquée. Cible du lien d'évitement « Voir les autres résultats »
--- (`id="ife-other-results"`), qui suit son affichage (`listing/filters.js`).
--- @param items table Résultats, chacun avec `kind` (voir `listing_section`)
--- @param title string|nil Titre (« Autres résultats » par défaut)
--- @return string
function listing.listing_others(items, title)
    local kept = {}
    for _, kind in ipairs(OTHERS_ORDER) do
        for _, item in ipairs(items) do
            if utils.to_str(item.kind) == kind then table.insert(kept, item) end
        end
    end
    return listing.listing_section(kept, {
        title = utils.to_str(title) ~= "" and utils.to_str(title) or labels.get("Autres résultats"),
        id = "ife-other-results",
        count = true,
        any = true,
        per_page = 6,
        list = "others",
        class = "ife-listing__others",
    })
end

--- Groupes de résultats : `group` (dans l'ordre de leur première apparition) ou initiale
--- de `last_name` (résultats triés par nom). Un résultat sans groupe, sans nom ou dont
--- l'initiale n'est pas une lettre de A à Z va dans le groupe « Autres », toujours le
--- dernier.
--- @return table, table Noms des groupes dans l'ordre, résultats de chaque groupe
local function group_items(items, by_letter)
    local list = {}
    for i, item in ipairs(items) do list[i] = item end
    if by_letter then
        table.sort(list, function(a, b)
            local ka = sort_key(utils.pick(a, "last_name")) .. " " .. sort_key(utils.pick(a, "title"))
            local kb = sort_key(utils.pick(b, "last_name")) .. " " .. sort_key(utils.pick(b, "title"))
            return ka < kb
        end)
    end
    local order, groups = {}, {}
    for _, item in ipairs(list) do
        local name
        if by_letter then
            name = sort_key(utils.pick(item, "last_name")):sub(1, 1)
            if not name:match("^%u$") then name = OTHERS end
        else
            name = utils.pick(item, "group")
            if name == "" then name = OTHERS end
        end
        if not groups[name] then
            groups[name] = {}
            if name ~= OTHERS then table.insert(order, name) end
        end
        table.insert(groups[name], item)
    end
    if groups[OTHERS] then table.insert(order, OTHERS) end
    return order, groups
end

--- Listing en sections (Gouvernance, Chercheurs) : une section titrée par groupe de
--- résultats. Les groupes viennent de `group` (dans l'ordre de leur première apparition)
--- ou de l'initiale de `last_name` (sections A, B…, résultats triés par nom). Une section
--- sans résultat après filtrage disparaît.
--- @param items table Résultats (voir `listing_section`)
--- @param opts table `by` : `group` ou `letter` ; `paged` : pagination commune à toutes
---   les sections
--- @return string
function listing.listing_groups(items, opts)
    local by_letter = opts.by == "letter"
    local order, groups = group_items(items, by_letter)
    -- Une fiche rangée dans « Autres » signale une donnée à compléter : le rendu le dit.
    for _, item in ipairs(groups[OTHERS] or {}) do
        quarto.log.warning(string.format(
            "Listing en sections : « %s » est rangé dans « %s », faute de %s.",
            utils.pick(item, "title"), OTHERS,
            by_letter and "nom de famille (last_name) commençant par une lettre" or "groupe (group)"))
    end
    local html = {}
    for _, name in ipairs(order) do
        table.insert(html, listing.listing_section(groups[name], {
            title = name,
            paged = opts.paged,
            list = "others",
            class = by_letter and "ife-listing__section--letter" or nil,
        }))
    end
    if has_head then return table.concat(html) end
    -- Sans en-tête de résultats, le bloc des sections est la cible des liens d'évitement.
    return '<div class="ife-listing__sections" id="ife-listing-title" tabindex="-1">'
        .. table.concat(html) .. "</div>"
end

--- Sommaire d'un listing en sections : un lien par section, vers son titre. C'est le
--- sommaire des articles (`components.toc_html`) : liste dans la colonne de gauche sur
--- ordinateur, bande « ☰ Sommaire » et fenêtre plein écran sur mobile.
--- Omis avec moins de deux sections.
--- @param items table Résultats (les mêmes que `listing_groups`)
--- @param by string `group` ou `letter`
--- @return string
function listing.listing_toc(items, by)
    local order = group_items(items, by == "letter")
    if #order < 2 then return "" end
    quarto.doc.add_html_dependency({
        name = "ife-sommaire",
        version = "0.1.0",
        scripts = { "../components/sticky-bar.js", "../article/toc.js" },
    })
    local entries = {}
    for _, name in ipairs(order) do
        table.insert(entries, { id = "ife-listing-" .. slug(name), html = utils.html_escape(name) })
    end
    return article.toc_html(entries)
end

--- Pagination des résultats : nombre de résultats, page précédente, numéro de la page,
--- page suivante, nombre de pages. Masquée tant qu'il n'y a qu'une page.
--- @param all_url string|nil Bouton « Toutes nos publications » dessous, toujours affiché
--- @return string
function listing.listing_pagination(all_url)
    add_script()
    return table.concat({
        pagination_nav("ife-pagination", labels.get("Pagination des résultats")),
        utils.to_str(all_url) ~= "" and utils.el("div", "ife-listing__all",
            boutons.cta_button(labels.get("Toutes nos publications"), all_url, "outline-dark", "arrow")) or "",
    })
end

return listing
