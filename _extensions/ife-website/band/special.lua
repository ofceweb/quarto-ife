-- Bandeau spécial : bannière unique, dégradé CEPII → OFCE.
-- Même contenu que `ife-band-publication`, habillage aux couleurs de l'IFE.
-- 0 item => section omise. Au-delà de 1, seul le premier est rendu.
--
-- YAML (index.qmd):
--   extensions:
--     ife-website:
--       ife-band-special:
--         items: "_index_jsons/bandeauspecial.json"
--
-- JSON: { "items": [ { "title", "date", "subtitle", "excerpt", "author",
--                     "cta_label", "cta_url", "more_label", "more_url",
--                     "image", "updated" } ] }
-- `updated` (facultatif) : date de mise à jour, affichée après la date (« - Màj : … ») si renseignée.
-- `title` est le thème, `subtitle` le titre de la publication.
-- `image` est décorative (`alt=""`) : pas de champ `image_alt`.
-- Boutons : `components.publication_actions`.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-band-special"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-band-special")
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
                "bandeauspecial",
                item,
                utils.band_heading_level(meta),
                utils.pick(item, "title")
            )
        )
    end
})
