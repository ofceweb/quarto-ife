-- Bandeau Explorer d'une page de listing. Rendu par `components.explorer_band`.
-- Sans filtre choisi, il affiche « Explorer » ; le script `explorer.js` le met à jour
-- quand les filtres de la page changent.
--
-- Shortcode (corps de la page) :
--   {{< ife-band-explorer image="/www/ecograph_image.png" >}}
-- `image` (facultatif) : image de fond, décorative. `titre` (facultatif) : titre par
-- défaut, « Explorer » sinon.
-- `fixe="true"` (facultatif) : le titre reste celui de la page quand on filtre, sans
-- badges des filtres actifs (Gouvernance, Chercheurs).

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-band-explorer"] = function(args, kwargs, meta)
        return pandoc.RawBlock("html", components.explorer_band(
            pandoc.utils.stringify(kwargs["image"] or ""),
            pandoc.utils.stringify(renames.arg(kwargs, "title") or ""),
            pandoc.utils.stringify(renames.arg(kwargs, "fixed") or "") == "true",
            utils.band_heading_level(meta)
        ))
    end
})
