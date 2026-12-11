-- Autres résultats d'un listing (personnes, pages, événements), sous les publications.
-- Rendu par `components.listing_others`. Les résultats viennent d'un fichier JSON.
--
-- YAML (en-tête de la page) :
--   extensions:
--     ife-website:
--       ife-listing-others:
--         items: "chemin/autres.json"
--
-- JSON : { "items": [
--   { "kind": "personne", "title": "Nom", "url", "role", "description", "image", "keywords": [] },
--   { "kind": "page", "title": "Nos outils", "url" },
--   { "kind": "evenement", "title", "url", "type": "Séminaire", "date": "2026-09-27", "location" } ] }
--
-- Shortcode : {{< ife-listing-others >}} ou {{< ife-listing-others title="Autres résultats" >}}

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
    ["ife-listing-others"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-listing-others")
        if not cfg or #cfg.items == 0 then
            return pandoc.Str("")
        end
        return pandoc.RawBlock("html", components.listing_others(cfg.items, utils.to_str(renames.arg(kwargs, "title"))))
    end
})
