-- Bandeau de rubrique d'un sous-site (Prévision), en tête de la colonne de l'article.
-- Rendu par `components.rubrique_band`. Se place en premier dans `.ife-article__main`.
--
-- YAML (en-tête de la page) :
--   ife-section:
--     title: "Croissance mondiale : entre guerres et IA"
--     lead: "Perspectives 2026-2027 pour l'économie française, européenne et mondiale"
--     reading-time: 12        # minutes, facultatif
--     image: "…"             # fond décoratif, facultatif
--
-- Shortcode : {{< ife-band-section >}}

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-band-section"] = function(args, kwargs, meta)
        local r = renames.meta(meta, "ife-section")
        if type(r) ~= "table" then return pandoc.Str("") end
        -- Fil d'Ariane du menu secondaire (« International › Synthèse internationale »).
        local html = components.rubrique_band({
            breadcrumb = components.breadcrumb(renames.meta(meta, "ife-subsite-menu"), utils.to_str(r.title)),
            title = utils.to_str(r.title),
            lead = r.lead,
            reading_time = utils.to_str(r["reading-time"]),
            image = utils.to_str(r.image),
        }, 2)
        if html == "" then return pandoc.Str("") end
        return pandoc.RawBlock("html", html)
    end
})
