-- Liste des résultats d'un listing. Rendu par `components.listing_results`.
-- Les publications viennent d'un fichier JSON.
--
-- YAML (en-tête de la page) :
--   extensions:
--     ife-website:
--       ife-listing-results:
--         items: "chemin/resultats.json"
--
-- JSON : { "items": [ { "url", "title", "type", "lang", "date", "excerpt", "authors",
--   "image", "keywords", "source", "reading_time",
--   "filters": { "type": ["Working paper"], "theme": ["Conjoncture"], … } } ] }
-- `filters` : noms et valeurs des filtres de la page (`ife-listing-filters`).
--
-- Shortcode : {{< ife-listing-results >}}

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
    ["ife-listing-results"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-listing-results")
        if not cfg or #cfg.items == 0 then
            return pandoc.Str("")
        end
        return pandoc.RawBlock("html", components.listing_results(cfg.items))
    end
})
