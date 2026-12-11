-- Barre d'informations d'un article : type et source à gauche, date à droite.
-- Rendue par `components.article_info`. Les champs viennent de la clé `article`
-- de l'en-tête YAML de la page. Sans type, source ni date, rien n'est rendu.
--
-- YAML (en-tête de la page) :
--   article:
--     type: "Working paper"
--     source: "OFCE"
--     region: "fr"
--     date: "2026-07-27"
--     updated: "2026-09-28"
-- `source`, `region`, `date`, `updated` : mêmes règles que dans les blocs de l'accueil.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-article-info"] = function(args, kwargs, meta)
        local item = components.article_item(meta)
        if not item then
            return pandoc.Str("")
        end
        return pandoc.RawBlock("html", components.article_info(item))
    end
})
