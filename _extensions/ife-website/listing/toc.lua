-- Sommaire d'un listing en sections (Gouvernance) : un lien par section, au-dessus du
-- choix de la vue. C'est le sommaire des articles : liste sur ordinateur, bande
-- « ☰ Sommaire » sur mobile. Rendu par `components.listing_toc`, avec les résultats de
-- `ife-listing-sections` ; omis avec moins de deux sections.
--
-- Shortcode : {{< ife-listing-toc >}}, ou {{< ife-listing-toc group-by="letter" >}} pour des
-- sections A, B… (même réglage `group-by` que `ife-listing-sections`).

-- Se place dans le bloc `::: {.ife-listing}` de la page, qui le range dans sa colonne
-- (listing/layout.lua, avec un exemple).

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

return renames.shortcodes({
    ["ife-listing-toc"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-listing-sections")
        if not cfg or #cfg.items == 0 then
            return pandoc.Str("")
        end
        local by = renames.value("group-by", renames.arg(kwargs, "group-by")) == "letter" and "letter" or "group"
        return pandoc.RawBlock("html", components.listing_toc(cfg.items, by))
    end
})
