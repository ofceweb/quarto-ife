-- Indicateurs chiffrés d'un sous-site (Nowcast), en tête du contenu.
-- Rendus par `components.indicators`.
--
-- YAML (en-tête de la page) :
--   ife-subsite-indicators:
--     - { title: "PIB France — 2026T4", value: "+0.22 %", icon: "graph-up", color: "cepii" }
--     - { title: "Principale news", value: "Activité", icon: "graph-down-arrow", color: "primary", text: true }
-- `color` : cepii, ofce, primary ou clair. `text: true` : valeur en mots, plus petite.
--
-- Shortcode : {{< ife-subsite-indicators >}}

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-subsite-indicators"] = function(args, kwargs, meta)
        local list = renames.meta(meta, "ife-subsite-indicators")
        if type(list) ~= "table" then return pandoc.Str("") end
        local items = {}
        for _, it in ipairs(list) do
            table.insert(items, {
                label = utils.to_str(it.title),
                value = utils.to_str(it.value),
                icon = utils.to_str(it.icon),
                color = utils.to_str(it.color),
                text = it.text == true,
            })
        end
        local html = components.indicators(items)
        if html == "" then return pandoc.Str("") end
        return pandoc.RawBlock("html", html)
    end
})
