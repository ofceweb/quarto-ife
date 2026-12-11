-- Ancien bloc `.exergue` : boîte grise bordée, coin coupé, pour un résumé ou un encadré
-- écrit à la main. Gardé une version, comme les autres anciens noms,
-- avec un avertissement qui propose le résumé ou l'encadré à sa place :
--
--   ::: {.exergue titre="Encadré 1. Titre de l'encadré" repliable="true"}
--   Texte de l'encadré, en Markdown.
--   :::
--
-- Rendu de l'ancien bloc : `titre` (ou `title`) est un `<p>`, pas un titre de section, et
-- la boîte ne se replie qu'avec `repliable="true"` (ou `collapsible="true"`).
-- Le résumé (`{{< ife-article-abstract >}}`) et l'encadré (`.callout-tip`) prennent la
-- même boîte. À supprimer avec les anciens noms.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

--- Valeur d'un attribut, sous son nom anglais ou français.
local function attr(div, new, old)
    local value = utils.to_str(div.attributes[new])
    if value == "" then value = utils.to_str(div.attributes[old]) end
    return value
end

return {
    Div = function(div)
        if not div.classes:includes("exergue") then return nil end
        renames.warn_replaced(".exergue",
            "« {{< ife-article-abstract >}} » pour un résumé, ou « .callout-tip » pour un encadré")

        local title = utils.html_escape(attr(div, "title", "titre"))
        local box = components.box(
            nil,
            title ~= "" and pandoc.RawBlock("html", '<p class="ife-box__title">' .. title .. "</p>") or nil,
            div.content,
            attr(div, "collapsible", "repliable") == "true"
        )
        box.identifier = div.identifier
        return box
    end
}
