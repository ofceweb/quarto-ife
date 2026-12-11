-- Dernières publications : liste de cartes en vue liste (`components.card_row`), puis panneau
-- sombre vers les sites OFCE et CEPII.
-- 0 item => section omise. `sites` vide => panneau omis.
-- Option `panel="false"` : panneau omis (accueils IFE-OFCE et IFE-CEPII).
-- Option `source="ofce"` ou `source="cepii"` : seules les publications de cette source.
-- Option `max` : nombre de publications affichées au plus.
-- Option `items="fichier.json"` : publications lues dans ce fichier plutôt que dans le YAML.
--
-- YAML (index.qmd):
--   extensions:
--     ife-website:
--       ife-home-publications:
--         items: "_index_jsons/publications.json"
--
-- JSON: { "intro_title", "intro_text",
--         "sites": [ { "url", "title", "description", "cta_label",
--                      "theme", "image" } ],
--         "items": [ { "url", "kicker", "title", "authors", "date",
--                      "type", "lang", "keywords", "source", "region",
--                      "updated", "reading_time" } ] }
-- `reading_time` (facultatif) : durée de lecture en minutes, affichée « X min de lecture ».
-- `updated` (facultatif) : date de mise à jour, affichée après la date (« - Màj : … ») si renseignée.
-- `region` : un code (`"fr"`) ou une liste (`["fr", "de", "eu"]`).
-- `image` est décorative (`alt=""`) : pas de champ `image_alt`.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

local function theme_key(item)
    local t = utils.pick(item, "theme", "kicker", "source"):lower()
    if t:find("cepii", 1, true) then return "cepii" end
    if t:find("ofce", 1, true) then return "ofce" end
    local url = utils.pick(item, "url"):lower()
    if url:find("cepii", 1, true) then return "cepii" end
    if url:find("ofce", 1, true) then return "ofce" end
    return ""
end

local function card_class(item)
    local theme = theme_key(item)
    if theme == "" then return "publications__site" end
    return "publications__site publications__site--" .. theme
end

local function create_card(item)
    local title = utils.pick(item, "title")
    local image = utils.pick(item, "image", "img", "cover")
    local cta = utils.pick(item, "cta_label", "cta")
    if cta == "" then cta = "Visiter le site" end

    return string.format([[
        <article class="%s">
            %s
            <div class="publications__site-content">
                %s
                %s
            </div>
            %s
        </article>
    ]],
        card_class(item),
        utils.image_html(image, "", "publications__site-media", true),
        utils.el("h3", "publications__site-title", utils.html_escape(title)),
        utils.el(
            "p",
            "publications__site-description",
            utils.rich_inline(utils.raw_pick(item, "description", "excerpt"))
        ),
        components.cta_button(
            cta,
            utils.pick(item, "url"),
            "solid-light",
            "arrow"
        )
    )
end

local function create_panel(sites, intro_title, intro_text)
    local cards_html = {}
    for _, item in ipairs(sites) do
        table.insert(cards_html, create_card(item))
    end

    return string.format([[
        <div class="ife-band publications__panel">
            <div class="ife-band__inner">
                <div class="publications__panel-intro">
                    %s
                    %s
                </div>
                <div class="publications__sites">
                    %s
                </div>
            </div>
        </div>
    ]],
        utils.el("h3", "publications__panel-heading", utils.html_escape(intro_title)),
        utils.el("p", "publications__panel-text", utils.rich_inline(intro_text)),
        table.concat(cards_html)
    )
end

return renames.shortcodes({
    ["ife-home-publications"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-home-publications")
        if not cfg then
            return pandoc.Str("")
        end
        local items = utils.to_str(kwargs.items) ~= "" and utils.load_items(utils.to_str(kwargs.items)) or cfg.items
        items = components.filter_source(items, kwargs.source)
        if #items == 0 then
            return pandoc.Str("")
        end

        local max = tonumber(utils.to_str(kwargs.max)) or #items
        local items_html = {}
        for i, item in ipairs(items) do
            if i > max then break end
            table.insert(items_html, components.card_row(item))
        end

        local title = cfg.title
        if title == "" then title = "Dernières publications" end

        local body = string.format([[
                <div class="publications__list">
                    %s
                </div>
        ]], table.concat(items_html))

        local sites = {}
        if cfg.json and type(cfg.json.sites) == "table" then
            sites = cfg.json.sites
        end
        if #sites > 0 and utils.to_str(kwargs.panel) ~= "false" then
            local intro_title = cfg.intro_title
            if intro_title == "" then
                intro_title = "Explorez nos publications !"
            end
            body = body .. create_panel(sites, intro_title, cfg.intro_text)
        end

        local html = utils.section_html(
            utils.section_header_html(title, cfg.url, components.section_more_button(cfg, title)),
            body,
            "",
            "publications"
        )
        return pandoc.RawBlock("html", html)
    end
})
