-- « Du même auteur » : sous l'article, bande blanche de publications en vue liste,
-- puis bouton « Tous les articles de cet auteur ». Rendu par `components.card_section`.
-- Omis sans publication.
--
-- YAML (en-tête de la page) :
--   extensions:
--     ife-website:
--       ife-article-same-author:
--         items: "publications-auteur.json"   # même format que les blocs de l'accueil
--         more-url: "https://…"                # page de l'auteur ; sans URL, pas de bouton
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
    ["ife-article-same-author"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-article-same-author")
        if not cfg then return pandoc.Str("") end
        return pandoc.RawBlock("html", components.card_section(cfg, {
            view = "list",
            title = labels.get("Du même auteur"),
            more_label = labels.get("Tous les articles de cet auteur"),
            light = true,
            id = "du-meme-auteur",
        }))
    end
})
