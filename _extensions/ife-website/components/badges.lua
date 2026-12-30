-- Étiquettes et métadonnées : badge de catégorie, langue, PDF, source, temps de lecture,
-- mots-clés, auteurs, date de publication, date et lieu d'un événement.
-- Planche « C2 · Étiquettes et métadonnées » du design system.

-- Chargé par un shortcode ou un filtre, qui a déjà ajouté `ife-website/` aux chemins
-- de `require` : les modules partagés y portent le nom `components.<module>`.
local utils = require("components.utils")
local labels = require("components.labels")
local icones = require("components.icons")

local etiquettes = {}

local IMG = utils.IMG

-- Dossier source des drapeaux, pour savoir si un drapeau existe. Résolu
-- depuis le shortcode qui charge ce module, rangé un niveau sous ife-website/
-- (home/, article/…).
local FLAGS_DIR = quarto.utils.resolve_path("../../ife/assets/img/flags")

-- Pictos décoratifs de la ligne de métadonnées d'un événement.
local PICTOS = {
    calendar = IMG .. "/calendar_icon.svg",
    location = IMG .. "/localisation_icon.svg",
}

-- Libellé du badge de source, par clé normalisée (`source_key`). Une autre valeur
-- s'affiche telle quelle (« IFE »), sauf `externe` (`etiquettes.source_badge`).
local SOURCE_LABELS = {
    ofce = "IFE|OFCE",
    cepii = "IFE|CEPII",
}

-- Catégorie de contenu → couleur décorative du badge (`ife-badge--<clé>`), lue dans
-- ife/categories.yml, la seule liste des catégories : { motif, clé, langue }.
-- Premier motif trouvé dans le libellé normalisé (minuscules, sans accent).
-- Un libellé absent de la liste garde la couleur par défaut.
-- Langue : celle du libellé, si elle diffère de la page (RGAA 8.7).
local CATEGORY_PATTERNS = {}
do
    local file = assert(io.open(quarto.utils.resolve_path("../../ife/categories.yml"), "r"))
    local text = file:read("a")
    file:close()
    local meta = pandoc.read("---\n" .. text .. "\n---\n", "markdown").meta
    for _, category in ipairs(meta.categories) do
        local lang = category.lang and utils.to_str(category.lang) or nil
        for _, pattern in ipairs(category.patterns) do
            table.insert(CATEGORY_PATTERNS, { utils.to_str(pattern), utils.to_str(category.key), lang })
        end
    end
end

local function lang_title(code)
    if code == "EN" then return labels.get("Publication en anglais") end
    if code == "FR" then return labels.get("Publication en français") end
end

local REGION_ICONS = {
    fr = IMG .. "/flags/fr_icon.svg",
    us = IMG .. "/flags/us.svg",
    de = IMG .. "/flags/de.svg",
    eu = IMG .. "/flags/eu_icon.svg",
    world = IMG .. "/flags/world_icon.svg",
}

--- Jeton CSS : minuscules, lettres, chiffres et tirets uniquement
--- @param value any
--- @return string
local function css_token(value)
    return utils.to_str(value):lower():gsub("[^a-z0-9%-]+", "")
end

--- @param source any
--- @return string `ofce`, `cepii`, ou jeton normalisé
local function source_key(source)
    local s = utils.to_str(source):lower()
    if s == "" then return "" end
    if s:find("cepii", 1, true) then return "cepii" end
    if s:find("ofce", 1, true) then return "ofce" end
    return css_token(s)
end

--- Publications d'une source (`ofce`, `cepii`), dans leur ordre : option `source` des
--- blocs de l'accueil, sur les accueils IFE-OFCE et IFE-CEPII. Sans source, toutes.
--- @param items table
--- @param source any
--- @return table
function etiquettes.filter_source(items, source)
    local key = source_key(source)
    if key == "" then return items end
    local kept = {}
    for _, item in ipairs(items) do
        if source_key(utils.pick(item, "source")) == key then table.insert(kept, item) end
    end
    return kept
end

--- @param label any
--- @return string|nil Clé de la catégorie (ife/categories.yml), nil pour la couleur par défaut
--- @return string|nil Langue du libellé (`EN`), nil si celle de la page
function etiquettes.category_key(label)
    local s = utils.to_str(label):lower()
    for _, accent in ipairs({ "É", "é", "È", "è", "Ê", "ê" }) do
        s = s:gsub(accent, "e")
    end
    for _, entry in ipairs(CATEGORY_PATTERNS) do
        if s:find(entry[1], 1, true) then return entry[2], entry[3] end
    end
    return nil
end

--- @param region any
--- @return string `fr`, `eu`, `world`, ou jeton normalisé
local function region_key(region)
    local s = utils.to_str(region):lower()
    s = s:match("^%s*(.-)%s*$") or ""
    if s == "" then return "" end
    if s == "fr" or s == "france" or s:match("^fr%-") then return "fr" end
    if s == "ue" or s == "eu" or s:find("europe", 1, true) then return "eu" end
    if s == "world" or s == "monde" or s == "intl"
        or s == "international" or s == "world-wide" then
        return "world"
    end
    return css_token(s)
end

--- Liste JSON, MetaList YAML, ou valeur scalaire.
--- @param region any
--- @return boolean
local function is_region_list(region)
    if type(region) ~= "table" then return false end
    if region.t and region.t ~= "MetaList" then return false end
    return #region > 0
end

--- Codes normalisés, sans doublon, dans l'ordre d'écriture.
--- Accepte `"fr"`, `"fr, de, eu"` ou `{ "fr", "de", "eu" }`.
--- @param region any
--- @return table
local function region_keys(region)
    local raw = {}
    if is_region_list(region) then
        for _, item in ipairs(region) do
            table.insert(raw, item)
        end
    else
        local s = utils.to_str(region)
        for part in string.gmatch(s, "[^,]+") do
            table.insert(raw, part)
        end
    end

    local keys = {}
    local seen = {}
    for _, item in ipairs(raw) do
        local key = region_key(item)
        if key ~= "" and not seen[key] then
            seen[key] = true
            table.insert(keys, key)
        end
    end
    return keys
end

--- Chemin du drapeau. Les codes connus ont une icône dédiée.
--- Les autres codes ISO utilisent `flags/<code>.svg` des images de l'extension
--- s'il existe.
--- @param key string
--- @return string|nil
local function flag_src(key)
    if key == "" then return nil end
    local mapped = REGION_ICONS[key]
    if mapped then return mapped end
    if not key:match("^%l%l$") and not key:match("^%l%l%-[%l%d]+$") then
        return nil
    end

    local file = io.open(FLAGS_DIR .. "/" .. key .. ".svg", "r")
    if not file then return nil end
    file:close()
    return IMG .. "/flags/" .. key .. ".svg"
end

--- Badge de type de contenu (Policy Brief, Séminaire, …). Omis si vide.
--- La barre de couleur est décorative : le libellé porte l'information.
--- @param label string|nil
--- @return string
function etiquettes.badge_type(label)
    local text = utils.html_escape(utils.to_str(label))
    if text == "" then return "" end
    local key, lang = etiquettes.category_key(label)
    local class_name = key and ("ife-badge ife-badge--" .. key) or "ife-badge"
    return string.format(
        '<span class="%s"><span class="ife-badge__label"%s>%s</span></span>',
        class_name,
        utils.lang_attr(lang),
        text
    )
end

--- Chip de langue (`FR`, `EN`). Omis si vide.
--- L'`abbr` porte l'intitulé complet en français.
--- `lang="en"` est sur le code `EN`, pas sur le titre.
--- @param lang string|nil
--- @return string
function etiquettes.lang_chip(lang)
    local raw = utils.to_str(lang)
    if raw == "" then return "" end
    local text = utils.html_escape(raw)
    local title = lang_title(raw:upper())
    if not title then
        return string.format('<span class="ife-lang-chip">%s</span>', text)
    end
    local code = text
    local lang_attr = utils.lang_attr(raw)
    if lang_attr ~= "" then
        code = string.format("<span%s>%s</span>", lang_attr, text)
    end
    return string.format(
        '<span class="ife-lang-chip"><abbr title="%s">%s</abbr></span>',
        utils.html_escape(title),
        code
    )
end

--- Vrai si l'URL pointe un fichier .pdf.
--- @param url string|nil
--- @return boolean
function etiquettes.is_pdf(url)
    return utils.to_str(url):lower():match("%.pdf$") ~= nil
end

--- Icône PDF, au bout du titre d'une publication en PDF (`cards.lua`), là où se
--- mettrait l'icône de lien externe. Décorative : le lien dit « (PDF, nouvelle
--- fenêtre) » en texte masqué. Couleur du texte (masque, `_badge.scss`).
--- @return string
function etiquettes.pdf_icon()
    return '<span class="ife-pdf" aria-hidden="true"></span>'
end

--- Badge de source (IFE, IFE|OFCE, IFE|CEPII ou « Publication externe »), un drapeau
--- par région. `source` accepte `ife`, `ofce`, `cepii` ou `externe` (voir `SOURCE_LABELS`).
--- `region` accepte un code (`fr`, `de`, `eu`, `us`, `world`),
--- une liste (`{ "fr", "de" }`) ou une chaîne `fr, de, eu`.
--- @param source string|nil
--- @param region string|table|nil
--- @return string
function etiquettes.source_badge(source, region)
    local key = source_key(source)
    if key == "" then return "" end
    local label = SOURCE_LABELS[key] or utils.html_escape(utils.to_str(source))
    -- Publication que l'IFE n'a pas produite : même badge anthracite que celui de l'IFE.
    if key == "externe" then label = labels.get("Publication externe") end
    local flags = {}
    for _, region_code in ipairs(region_keys(region)) do
        local src = flag_src(region_code)
        if src then
            table.insert(flags, string.format(
                '<img class="ife-source__flag" src="%s" alt="" aria-hidden="true" />',
                src
            ))
        end
    end
    local flag = ""
    if #flags > 0 then
        flag = '<span class="ife-source__flags">' .. table.concat(flags) .. '</span>'
    end
    return string.format(
        '<span class="ife-source ife-source--%s">%s<span class="ife-source__label">%s</span></span>',
        key,
        flag,
        label
    )
end

--- Puce « X min de lecture ». Omise si la durée est vide.
--- @param minutes any Durée de lecture en minutes (`reading_time` du JSON)
--- @return string
function etiquettes.reading_time(minutes)
    local text = utils.html_escape(utils.to_str(minutes))
    if text == "" then return "" end
    return string.format('<span class="ife-reading-time">%s</span>', labels.get("%s min de lecture"):format(text))
end

--- Ligne de source d'une carte : badge de source, puis puce de temps de lecture.
--- Omise si les deux sont vides.
--- @param item table Champs `source`, `region`, `reading_time`
--- @param class_name string|nil Classe du bloc ajoutée à la ligne (`ife-card__foot`, …)
--- @return string
function etiquettes.source_line(item, class_name)
    local html = etiquettes.source_badge(utils.pick(item, "source"), item.region)
        .. etiquettes.reading_time(utils.pick(item, "reading_time"))
    if html == "" then return "" end
    local class = "ife-source-line"
    if utils.to_str(class_name) ~= "" then class = class_name .. " " .. class end
    return string.format('<div class="%s">%s</div>', class, html)
end

--- Rangée de mots-clés. Accepte une liste ou une chaîne unique. Omis si vide.
--- @param keywords table|string|nil
--- @return string
function etiquettes.keywords_row(keywords)
    local items = {}
    if type(keywords) == "string" then
        local s = utils.to_str(keywords)
        if s ~= "" then table.insert(items, s) end
    elseif type(keywords) == "table" then
        for _, kw in ipairs(keywords) do
            local s = utils.to_str(kw)
            if s ~= "" then table.insert(items, s) end
        end
    end
    if #items == 0 then return "" end

    local lis = {}
    for _, kw in ipairs(items) do
        table.insert(lis, string.format(
            '<li class="ife-keywords__item">%s</li>',
            utils.html_escape(kw)
        ))
    end
    return string.format(
        '<ul class="ife-keywords"><li class="ife-keywords__icon" aria-hidden="true">%s</li>%s</ul>',
        icones.bi_icon("arrow"),
        table.concat(lis)
    )
end

--- Ligne d'auteurs. Chaque nom porte `ife-author`. Omis si vide.
--- @param raw string|nil Chaîne unique, noms séparés par des virgules
--- @param class_name string Classe du paragraphe (`ife-card__authors`, …)
--- @return string
function etiquettes.authors_html(raw, class_name)
    local text = utils.to_str(raw)
    if text == "" then return "" end
    local spans = {}
    for name in string.gmatch(text, "[^,]+") do
        local trimmed = name:match("^%s*(.-)%s*$")
        if trimmed ~= "" then
            table.insert(spans, string.format(
                '<span class="ife-author">%s</span>',
                utils.html_escape(trimmed)
            ))
        end
    end
    if #spans == 0 then return "" end
    return utils.el("p", class_name, table.concat(spans, ", "))
end

--- Date de publication : icône stylo, « Publié le 27 juil. 2024 », puis « - Màj : 28 sept. 2025 »
--- si `updated` est renseigné (publication republiée avec des modifications).
--- Mois abrégés. La mise à jour suit sur la même ligne et passe dessous si la place manque.
--- Omise si la date est vide.
--- @param class_name string Classe du bloc (`ife-card__date`, …)
--- @param date any Date ISO de publication
--- @param updated any Date ISO de mise à jour, facultative
--- @return string
function etiquettes.pub_date(class_name, date, updated)
    local published = utils.html_escape(utils.format_date(date, true))
    if published == "" then return "" end
    local updated_html = ""
    local updated_text = utils.html_escape(utils.format_date(updated, true))
    if updated_text ~= "" then
        updated_html = string.format(
            '<span class="ife-pubdate__updated"><span class="ife-pubdate__label">- %s</span> %s</span>',
            labels.get('<abbr title="Mise à jour">Màj</abbr> :'),
            updated_text
        )
    end
    return string.format(
        '<p class="%s ife-pubdate"><span class="ife-pubdate__icon" aria-hidden="true"></span><span class="ife-pubdate__published">%s</span>%s</p>',
        class_name,
        labels.get("Publié le %s"):format(published),
        updated_html
    )
end

--- Ligne de méta : badge de type, date (calendrier), lieu (épingle).
--- Omis si les trois champs sont vides. La date ISO est formatée en français.
--- Le lieu ouvre Google Maps.
--- @param type_label string|nil
--- @param date any
--- @param location string|nil
--- @return string
function etiquettes.meta_line(type_label, date, location)
    local parts = {}

    local badge = etiquettes.badge_type(type_label)
    if badge ~= "" then table.insert(parts, badge) end

    local date_text = utils.html_escape(utils.format_date(date))
    if date_text ~= "" then
        table.insert(parts, string.format(
            '<span class="ife-meta__date"><img src="%s" alt="" aria-hidden="true" />%s</span>',
            PICTOS.calendar,
            date_text
        ))
    end

    local loc = utils.to_str(location)
    if loc ~= "" then
        local href = "https://www.google.com/maps/search/?api=1&query=" .. utils.url_encode(loc)
        table.insert(parts, string.format(
            '<a class="ife-meta__location" href="%s"%s><img src="%s" alt="" aria-hidden="true" /><span class="visually-hidden">Voir sur Google Maps : </span>%s%s</a>',
            utils.html_escape(href),
            utils.link_attrs(href),
            PICTOS.location,
            utils.html_escape(loc),
            utils.new_window_hint(href)
        ))
    end

    if #parts == 0 then return "" end
    return string.format('<div class="ife-meta">%s</div>', table.concat(parts))
end

return etiquettes
