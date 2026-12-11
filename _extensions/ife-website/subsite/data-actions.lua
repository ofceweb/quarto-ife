-- Boutons sous un tableau ou un graphique de données (Nowcast) : télécharger les données,
-- vintages, citation. Rendus par `components.data_actions`.
--
-- Shortcode :
--   {{< ife-subsite-data-actions data="…/construction.xlsx" subject="du groupe Construction"
--       vintages="https://github.com/…" citation="M. Dauvin… (2025), *Document de travail OFCE*…" >}}
-- `citation` : Markdown en ligne (italique, liens). Chaque bouton est omis sans sa donnée.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-subsite-data-actions"] = function(args, kwargs, meta)
        local citation = pandoc.utils.stringify(kwargs["citation"] or "")
        if citation ~= "" then
            citation = utils.rich_inline(citation)
        end
        local html = components.data_actions({
            data = pandoc.utils.stringify(renames.arg(kwargs, "data") or ""),
            subject = pandoc.utils.stringify(renames.arg(kwargs, "subject") or ""),
            vintages = pandoc.utils.stringify(kwargs["vintages"] or ""),
            citation = citation,
        })
        if html == "" then return pandoc.Str("") end
        return pandoc.RawBlock("html", html)
    end
})
