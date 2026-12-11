-- Auteurs en fin d'article : bandeau anthracite au coin coupé, avec les noms des auteurs.
-- Rendu par `components.article_authors`. Les noms viennent de la clé `article`
-- de l'en-tête YAML de la page, comme pour le bandeau. Sans auteur, rien n'est rendu.
--
-- YAML (en-tête de la page) :
--   article:
--     authors: "Pierre Madec, Mathieu Plane"

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-article-authors"] = function(args, kwargs, meta)
        local item = components.article_item(meta)
        if not item then
            return pandoc.Str("")
        end
        return pandoc.RawBlock("html", components.article_authors(item))
    end
})
