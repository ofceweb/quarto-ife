-- Bandeau de page article : ouvre un article et porte son `<h1>`.
-- Rendu par `components.article_band`. Les champs viennent des clés standard de Quarto
-- et du bloc `ife-article` de l'en-tête (`components.article_item`). Sans titre, rien
-- n'est rendu. Le bandeau porte le `<h1>` de la page : le format n'affiche pas le titre
-- de Quarto au-dessus (ife/html/title-block.html).
--
-- YAML (en-tête de la page) :
--   title: "Titre de l'article"
--   date: 2026-11-19
--   date-modified: 2026-11-20       # facultatif : « Màj »
--   author:
--     - name: "Prénom Nom"
--       affiliations: "OFCE"
--   jel: "F13, F14"
--   keywords: ["droits de douane", "USA"]
--   image: "/www/image.png"
--   lang: en
--   ife-article:
--     type: "Working paper"
--     collection: "Lettre n°27"
--     reading-time: 8
-- `type` règle la couleur de la barre, comme le badge de catégorie.
-- `image` est décorative (`alt=""`) : pas de champ `image_alt`.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-article-band"] = function(args, kwargs, meta)
        local item = components.article_item(meta)
        if not item or utils.pick(item, "title") == "" then
            return pandoc.Str("")
        end
        return pandoc.RawBlock(
            "html",
            components.article_band(item, utils.band_heading_level(meta, true))
        )
    end
})
