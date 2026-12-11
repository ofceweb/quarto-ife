-- Bandeau d'un sous-site (Prévision, Nowcast), en haut de page. Rendu par
-- `components.subsite_band`.
--
-- YAML (en-tête de la page) :
--   ife-subsite:
--     title: "Prévisions"
--     author: "Département Analyse et Prévision"
--     author-url: "…"          # facultatif : le nom devient un lien
--     date: "2026-07-27"
--     updated: "2026-09-28"     # facultatif : « - Màj : … »
--     image: "…"               # fond décoratif
--     category: "prevision"    # clé de couleur du filet, `prevision` par défaut
--     card-title: "Prévision d'octobre 2026"   # facultatif, voir ci-dessous
--     summary: "…"                            # facultatif, voir ci-dessous
--
-- Carte du sous-site dans les listes de publications (Explorer, Anciennes prévisions,
-- accueil) : la carte de publication ordinaire (`cartes.card`), lue dans ce même bloc.
--   card-title : titre de la carte, texte libre qui distingue chaque édition
--                (« Prévision d'octobre 2026 », « Nowcast du 4e trimestre 2026 »).
--                S'il est vide, la carte reprend `title`.
--   summary    : résumé de deux ou trois lignes, écrit à part, sous le titre de la carte.
--   La carte reprend aussi `author`, `date`, `updated` et `image` (facultative : sans
--   image, la carte n'en affiche pas). Son titre, seul lien, mène au sous-site.
-- Le bandeau n'affiche ni `card-title` ni `summary`. Aucun listing ne lit encore ces
-- champs : ils seront repris quand les listings liront le vrai contenu des sous-sites.
--
-- Shortcode : {{< ife-band-subsite >}}

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-band-subsite"] = function(args, kwargs, meta)
        local s = renames.meta(meta, "ife-subsite")
        if type(s) ~= "table" or utils.to_str(s.title) == "" then return pandoc.Str("") end
        return pandoc.RawBlock("html", components.subsite_band({
            title = utils.to_str(s.title),
            author = utils.to_str(s.author),
            author_url = utils.to_str(s["author-url"]),
            date = utils.to_str(s.date),
            updated = utils.to_str(s.updated),
            image = utils.to_str(s.image),
            category = utils.to_str(s.category),
        }, utils.band_heading_level(meta)))
    end
})
