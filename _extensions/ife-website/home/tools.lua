-- Nos outils : bandeau sombre, titre à gauche, cartes bordées à droite.
-- 0 item => section omise.
--
-- YAML (index.qmd):
--   extensions:
--     ife-website:
--       ife-home-tools:
--         items: "_index_jsons/outils.json"
--
-- JSON: { "items": [ { "title", "description", "cta_label", "url" } ] }

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

local function create_card(item)
    local title = utils.pick(item, "title")
    local cta = utils.pick(item, "cta_label")
    if cta == "" then cta = title end

    return string.format([[
        <article class="ife-tools__card">
            %s
            %s
            %s
        </article>
    ]],
        utils.el("h3", "ife-tools__title", utils.html_escape(title)),
        utils.el(
            "p",
            "ife-tools__description",
            utils.rich_inline(utils.raw_pick(item, "description"))
        ),
        components.cta_button(
            cta,
            utils.pick(item, "url"),
            "outline-light",
            "arrow"
        )
    )
end

-- `id` : ancre du bloc, visée par le menu principal (menu.yml).
local function create_band(items, title, id)
    local cards_html = {}
    for _, item in ipairs(items) do
        table.insert(cards_html, create_card(item))
    end

    return string.format([[
        <section class="ife-band ife-tools" id="%s">
            <div class="ife-band__inner">
                %s
                <div class="ife-tools__grid">
                    %s
                </div>
            </div>
        </section>
    ]],
        utils.html_escape(id),
        utils.el("h2", "ife-tools__heading", utils.html_escape(title)),
        table.concat(cards_html)
    )
end

-- Première entrée, puis deux entrées tirées au sort parmi les suivantes.
local function draw_cards(items)
    local cards = { items[1] }
    local pool = {}
    for i = 2, #items do
        table.insert(pool, items[i])
    end
    for _ = 1, math.min(2, #pool) do
        table.insert(cards, table.remove(pool, math.random(#pool)))
    end
    return cards
end

return renames.shortcodes({
    ["ife-home-databases"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-home-databases")
        if not cfg then
            return pandoc.Str("")
        end
        if #cfg.items == 0 then
            return pandoc.Str("")
        end
        local title = cfg.title
        if title == "" then title = "Nos bases de données" end
        return pandoc.RawBlock("html", create_band(draw_cards(cfg.items), title, "nos-bases-de-donnees"))
    end,
    ["ife-home-tools"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-home-tools")
        if not cfg then
            return pandoc.Str("")
        end
        if #cfg.items == 0 then
            return pandoc.Str("")
        end
        local title = cfg.title
        if title == "" then title = "Nos outils" end
        return pandoc.RawBlock("html", create_band(cfg.items, title, "nos-outils"))
    end
})
