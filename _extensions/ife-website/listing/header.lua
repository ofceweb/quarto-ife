-- En-tête des résultats d'un listing : titre, nombre de résultats, recherche.
-- Rendu par `components.listing_head`.
--
-- Shortcode : {{< ife-listing-header title="Publications" >}}  (titre facultatif)
-- `masquer="true"` : titre lu par les lecteurs d'écran seulement, quand le bandeau nomme
-- déjà la collection (Ecograph, blog).

-- Se place dans le bloc `::: {.ife-listing}` de la page, qui le range dans sa colonne
-- (listing/layout.lua, avec un exemple).

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-listing-header"] = function(args, kwargs)
        return pandoc.RawBlock("html", components.listing_head(
            pandoc.utils.stringify(renames.arg(kwargs, "title") or ""),
            pandoc.utils.stringify(renames.arg(kwargs, "hide-title") or "") == "true"
        ))
    end
})
