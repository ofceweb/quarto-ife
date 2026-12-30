-- Bandeau d'une page de listing de collection (Ecograph, blog) : nom de la collection,
-- puis sa dernière publication. Rendu par `components.listing_band`.
-- La publication est la plus récente des résultats de la page (`ife-listing-results`).
--
-- Shortcode :
--   {{< bandeaulisting titre="L'Ecograph" categorie="ecograph"
--       bouton="Lire l'Ecograph n°{numero}" image="/www/ecograph_image.png" >}}
-- `categorie` : clé de couleur du filet ($ife-categories).
-- `bouton` : libellé du bouton, « Lire cet article » par défaut ; `{numero}` est remplacé
--   par le numéro de la publication (`number`).
-- `image` : fond décoratif ; `publication` prend l'image de la publication.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-band-listing"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-listing-results")
        if not cfg or #cfg.items == 0 then return pandoc.Str("") end
        -- Publication la plus récente (dates ISO : l'ordre alphabétique est chronologique).
        local latest = cfg.items[1]
        for _, item in ipairs(cfg.items) do
            if utils.to_str(item.date) > utils.to_str(latest.date) then latest = item end
        end
        return pandoc.RawBlock("html", components.listing_band(latest, {
            title = utils.to_str(renames.arg(kwargs, "title")),
            category = utils.to_str(renames.arg(kwargs, "category")),
            button = utils.to_str(renames.arg(kwargs, "button")),
            image = utils.to_str(kwargs["image"]),
            level = utils.band_heading_level(meta),
        }))
    end
})
