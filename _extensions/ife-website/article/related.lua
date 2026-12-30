-- « Articles similaires » : sous l'article, bande grise de quatre cartes de publication,
-- puis bouton « En voir plus ». Rendu par `components.card_section`.
-- Omis sans publication.
--
-- YAML (en-tête de la page) :
--   extensions:
--     ife-website:
--       ife-article-related:
--         items: "articles-similaires.json"    # même format que les blocs de l'accueil
--         more-url: "https://…"                # sans URL, pas de bouton
--         title: "…"                           # facultatif
--         more-label: "…"                      # facultatif

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local labels = require("components.labels")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-article-related"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-article-related")
        if not cfg then return pandoc.Str("") end
        return pandoc.RawBlock("html", components.card_section(cfg, {
            view = "cards",
            title = labels.get("Articles similaires"),
            more_label = labels.get("En voir plus"),
            id = "articles-similaires",
        }))
    end
})
