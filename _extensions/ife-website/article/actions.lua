-- Colonne d'actions d'un article : « Partage & Citation », « Télécharger »,
-- « Annexes et évènements », et les deux fenêtres qu'ouvrent ces boutons.
-- Rendue par `components.article_actions`. Se place dans `.ife-article__end`.
-- Sur ordinateur, la colonne suit le défilement de l'article, à 16px du haut de l'écran ;
-- sur mobile, elle devient une barre fixée en bas de l'écran.
--
-- YAML (en-tête de la page), en plus des champs du bloc Partager :
--   draft: true                  # facultatif, hors de `article` ; brouillon : message
--   version: "v0"                # au-dessus des boutons, Partage et Télécharger
--                                # inactifs, pas de bloc Partager
--   article:
--     downloads:               # facultatif ; un seul format : lien direct
--       - format: "PDF"
--         file: "article.pdf"    # fichier à côté de la page ; son poids est calculé
--     annexes:                   # facultatif ; une liste de liens par partie
--       - title: "Autres contenus"
--         links:
--           - label: "Annexes"
--             url: "https://…"

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-article-actions"] = function(args, kwargs, meta)
        local item = components.article_item(meta)
        if not item then
            return pandoc.Str("")
        end
        return pandoc.RawBlock("html", components.article_actions(
            item,
            components.page_url(meta),
            components.read_bib(item),
            components.draft_version(meta)
        ))
    end
})
