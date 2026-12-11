-- Menu secondaire d'un sous-site (Prévision, Nowcast), sous le bandeau du sous-site.
-- Rendu par `components.subsite_menu`.
--
-- YAML (en-tête de la page) :
--   ife-subsite-menu:
--     - label: "International"
--       links:
--         - { label: "Synthèse internationale", href: "/previsions/" }
--         - { label: "…", href: "…" }
--     - label: "France"
--       links: [ … ]
-- La rubrique en cours est celle dont l'adresse est celle de la page (`current: true`
-- la force). Dans un sous-site de plusieurs pages, le menu se met dans le `_metadata.yml`
-- du dossier, commun à toutes ses pages.
-- Le nom du sous-site (« Menu Prévisions ») vient de `ife-subsite.title`.
--
-- Shortcode : {{< ife-subsite-menu >}}

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-subsite-menu"] = function(args, kwargs, meta)
        local items = components.menu_items(renames.meta(meta, "ife-subsite-menu"))
        if #items == 0 then return pandoc.Str("") end
        local subsite = renames.meta(meta, "ife-subsite")
        local title = type(subsite) == "table" and utils.to_str(subsite.title) or ""
        local html = components.subsite_menu({ title = title, items = items })
        if html == "" then return pandoc.Str("") end
        return pandoc.RawBlock("html", html)
    end
})
