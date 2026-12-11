-- À la une : grille asymétrique, trois cartes larges puis quatre plus courtes.
--
-- YAML (index.qmd):
--   extensions:
--     ife-website:
--       ife-home-featured:
--         items: "_index_jsons/alaune.json"
--
-- JSON: { "items": [ { "url", "image", "kicker", "title",
--                     "date", "authors", "excerpt", "type", "lang",
--                     "keywords", "source", "region", "updated",
--                     "reading_time" } ] }
-- `reading_time` (facultatif) : durée de lecture en minutes, affichée « X min de lecture ».
-- `updated` (facultatif) : date de mise à jour, affichée après la date (« - Màj : … ») si renseignée.
-- `region` : un code (`"fr"`) ou une liste (`["fr", "de", "eu"]`).
-- `image` est décorative (`alt=""`) : pas de champ `image_alt`.
-- Les cartes viennent de `components.card` : les trois premières avec extrait et image.
-- Option `source="ofce"` ou `source="cepii"` (accueils IFE-OFCE et IFE-CEPII) : seules
-- les publications de cette source, les sept premières.
-- Option `items="fichier.json"` : publications lues dans ce fichier plutôt que dans le YAML.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

local FEATURED_COUNT = 3
local COMPACT_COUNT = 4

local function row_html(items, featured)
    if #items == 0 then return "" end
    local cards = {}
    for _, item in ipairs(items) do
        table.insert(cards, components.card(item, {
            excerpt = featured,
            image = featured,
        }))
    end
    local modifier = featured and "featured" or "compact"
    return string.format(
        '<div class="alaune__row alaune__row--%s">%s</div>',
        modifier,
        table.concat(cards)
    )
end

return renames.shortcodes({
    ["ife-home-featured"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-home-featured")
        if not cfg then
            return pandoc.Str("")
        end

        local featured, compact = {}, {}
        local items = utils.to_str(kwargs.items) ~= "" and utils.load_items(utils.to_str(kwargs.items)) or cfg.items
        for i, item in ipairs(components.filter_source(items, kwargs.source)) do
            if i <= FEATURED_COUNT then
                table.insert(featured, item)
            elseif i <= FEATURED_COUNT + COMPACT_COUNT then
                table.insert(compact, item)
            end
        end

        local title = cfg.title
        if title == "" then title = "À la une" end

        local body = string.format([[
                <div class="alaune">
                    <div class="alaune__grid">
                        %s
                        %s
                    </div>
                </div>
        ]], row_html(featured, true), row_html(compact, false))

        local html = utils.section_html(
            utils.section_header_html(title, cfg.url, components.section_more_button(cfg, title)),
            body
        )
        return pandoc.RawBlock("html", html)
    end
})
