-- Bandeau de page personne : ouvre la page d'une personne et porte son `<h1>`.
-- Rendu par `components.person_band`. Les champs viennent de la clé `ife-person`
-- de l'en-tête YAML de la page. Sans `ife-person.title`, rien n'est rendu.
-- La page n'a pas de `title` : le bandeau porte le nom.
--
-- YAML (en-tête de la page) :
--   pagetitle: "Prénom Nom"
--   ife-person:
--     title: "Prénom Nom"
--     role: "Économiste"
--     description: "Responsable de …"        # Markdown inline accepté
--     image: "/images/photo.jpg"
--     keywords: ["conjoncture", "commerce international"]
-- `image` est décorative (`alt=""`) : le nom est écrit à côté.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-band-person"] = function(args, kwargs, meta)
        local item = renames.meta(meta, "ife-person")
        if type(item) ~= "table" or utils.pick(item, "title") == "" then
            return pandoc.Str("")
        end
        return pandoc.RawBlock(
            "html",
            components.person_band(item, utils.band_heading_level(meta))
        )
    end
})
