-- Filtres d'une page de listing (colonne de gauche) : Explorer, Ecograph, blog.
-- Rendu par `components.listing_filters`. Les champs et leurs options viennent d'un
-- fichier JSON.
--
-- YAML (en-tête de la page) :
--   extensions:
--     ife-website:
--       ife-listing-filters:
--         items: "chemin/filtres.json"
--
-- JSON : { "filters": [
--   { "id": "dates", "label": "Dates", "type": "period" },
--   { "id": "type", "label": "Types de publication", "category": true,
--     "options": [ { "label": "Working paper" }, … ] },
--   { "id": "theme", "label": "Thèmes", "options": [ { "label": "Conjoncture" }, … ] } ] }
-- `type` : "period" (dates Du / Au) ou choix multiple (par défaut).
-- `category` : les options sont des types de publication ; leur couleur vient de leur nom.
-- `value` (facultatif) : valeur de l'option dans l'adresse de la page ; le libellé sinon.
--
-- Shortcode : {{< ife-listing-filters >}}
-- `passer` : libellé du lien d'évitement vers les résultats (« Voir les publications »
-- par défaut ; « Voir les chercheurs »…).
-- Sans `ife-listing-filters` dans le YAML, seul le choix de la vue est rendu, sans titre
-- « Filtres » (Gouvernance, sous son sommaire).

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
    ["ife-listing-filters"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-listing-filters")
        local fields = {}
        if cfg then
            if not cfg.json or type(cfg.json.filters) ~= "table" then
                return pandoc.Str("")
            end
            fields = cfg.json.filters
        end
        return pandoc.RawBlock("html", components.listing_filters(fields, {
            skip_label = utils.to_str(renames.arg(kwargs, "skip-label")),
        }))
    end
})
