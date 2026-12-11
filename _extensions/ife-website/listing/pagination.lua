-- Pagination des résultats d'un listing. Rendu par `components.listing_pagination`.
--
-- Shortcode : {{< ife-listing-pagination >}}, ou {{< ife-listing-pagination all-url="/publications/explorer.html" >}}
-- `toutes` : bouton « Toutes nos publications » sous la pagination (Ecograph, blog).

-- Se place dans le bloc `::: {.ife-listing}` de la page, qui le range dans sa colonne
-- (listing/layout.lua, avec un exemple).

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-listing-pagination"] = function(args, kwargs)
        return pandoc.RawBlock("html", components.listing_pagination(utils.to_str(renames.arg(kwargs, "all-url"))))
    end
})
