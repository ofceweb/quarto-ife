-- Listing en sections (Gouvernance, Chercheurs) : une section titrée par groupe de
-- résultats, avec les filtres et la vue de la page. Rendu par `components.listing_groups`.
-- Les résultats viennent d'un fichier JSON.
--
-- YAML (en-tête de la page) :
--   extensions:
--     ife-website:
--       ife-listing-sections:
--         items: "chemin/personnes.json"
--
-- JSON : { "items": [
--   { "kind": "personne", "title": "Prénom Nom", "last_name": "Nom", "group": "Secrétariat",
--     "url", "role", "description", "image", "keywords": [], "filters": { … } } ] }
-- Tout type de résultat est accepté (`kind` : `personne`, `page`, `evenement`, ou
-- publication sans `kind`).
--
-- Shortcode : {{< ife-listing-sections >}} (sections par `group`, sans pagination), ou
-- {{< ife-listing-sections group-by="letter" paginate="true" >}} (sections A, B… d'après `last_name`,
-- pagination commune à toutes les sections).
-- Un résultat sans `group`, sans `last_name` ou dont l'initiale n'est pas une lettre de
-- A à Z va dans une dernière section « Autres », et le rendu affiche un avertissement.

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
    ["ife-listing-sections"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-listing-sections")
        if not cfg or #cfg.items == 0 then
            return pandoc.Str("")
        end
        return pandoc.RawBlock("html", components.listing_groups(cfg.items, {
            by = renames.value("group-by", renames.arg(kwargs, "group-by")) == "letter" and "letter" or "group",
            paged = pandoc.utils.stringify(renames.arg(kwargs, "paginate") or "") == "true",
        }))
    end
})
