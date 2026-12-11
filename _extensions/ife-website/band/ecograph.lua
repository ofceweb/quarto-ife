-- L'Ecograph : bannière unique, graphique en fond.
-- 0 item => section omise. Au-delà de 1, seul le premier est rendu.
-- Rendu partagé avec `ife-band-publication` : `components.publication_band`.
--
-- YAML (index.qmd):
--   extensions:
--     ife-website:
--       ife-band-ecograph:
--         items: "_index_jsons/ecograph.json"
--
-- JSON: { "items": [ { "number", "title", "date", "subtitle", "excerpt",
--                     "author", "cta_label", "cta_url", "more_label",
--                     "more_url", "image", "updated" } ] }
-- `updated` (facultatif) : date de mise à jour, affichée après la date (« - Màj : … ») si renseignée.
-- `image` est décorative (`alt=""`) : pas de champ `image_alt`.
-- Boutons : `components.publication_actions`.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

local function heading_text(item)
    local title = utils.pick(item, "title")
    if title ~= "" then return title end
    local number = utils.pick(item, "number")
    if number == "" then return "" end
    return "L'Ecograph n°" .. number
end

return renames.shortcodes({
    ["ife-band-ecograph"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-band-ecograph")
        if not cfg then
            return pandoc.Str("")
        end
        if #cfg.items == 0 then
            return pandoc.Str("")
        end
        local item = cfg.items[1]
        return pandoc.RawBlock(
            "html",
            components.publication_band(
                "ecograph",
                item,
                utils.band_heading_level(meta),
                heading_text(item)
            )
        )
    end
})
