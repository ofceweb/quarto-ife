-- Bloc Partager d'un article : réseaux, citation, référence BibTeX, licence.
-- Rendu par `components.article_share`. Les champs viennent de la clé `article`
-- de l'en-tête YAML de la page. Le bloc s'affiche en fin d'article ; le bouton
-- « Partage & Citation » de la colonne d'actions l'ouvre aussi en fenêtre
-- (raccourci `ife-article-actions`).
--
-- YAML (en-tête de la page) :
--   article:
--     title: "Titre de l'article"
--     citation: "Largier B. (2026). « Titre », *La Lettre de l'IFE* n°27."
--     bibtex: "largier2026.bib"
-- `citation` (Markdown inline accepté) est saisie telle quelle. `bibtex` est un fichier
-- .bib, à côté de la page : le bouton « Copier » copie son contenu, « Télécharger »
-- le télécharge. Les deux champs sont facultatifs.
-- L'adresse partagée est `site-url` (`_quarto.yml`) suivie du chemin de la page.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-article-share"] = function(args, kwargs, meta)
        local item = components.article_item(meta)
        -- Brouillon (`draft: true`) : ni citation ni partage.
        if not item or components.draft_version(meta) then
            return pandoc.Str("")
        end
        return pandoc.RawBlock("html", components.article_share(
            item,
            components.page_url(meta),
            components.read_bib(item)
        ))
    end
})
