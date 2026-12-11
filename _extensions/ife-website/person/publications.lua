-- « Ses publications » : sur une page personne, sous la présentation, ses trois
-- dernières publications en vue liste, puis le bouton « Tous les articles de cet auteur »,
-- qui ouvre Explorer filtré sur son nom. Rendu par `components.card_section`.
-- Le nom vient de la clé `ife-person.title` de la page (bandeau `ife-band-person`).
-- Seules les publications dont `authors` contient ce nom sont gardées, dans l'ordre du
-- JSON : le bloc montre les mêmes publications qu'Explorer filtré.
-- Omis sans nom ou sans publication de la personne.
--
-- YAML (en-tête de la page) :
--   extensions:
--     ife-website:
--       ife-person-publications:
--         items: "publications.json"   # format d'Explorer (champ `authors`)
--         title: "…"                   # facultatif
--         more-label: "…"              # facultatif

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

local MAX_ITEMS = 3
local EXPLORER_URL = "/publications/explorer.html"

--- Vrai si `name` figure parmi les auteurs (`authors`, noms séparés par des virgules).
local function has_author(item, name)
    for author in string.gmatch(utils.to_str(utils.pick(item, "authors", "author")), "[^,]+") do
        if author:match("^%s*(.-)%s*$") == name then return true end
    end
    return false
end

return renames.shortcodes({
    ["ife-person-publications"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-person-publications")
        local person = renames.meta(meta, "ife-person")
        local name = type(person) == "table" and utils.pick(person, "title") or ""
        if not cfg or name == "" then return pandoc.Str("") end
        local items = {}
        for _, item in ipairs(cfg.items) do
            if #items == MAX_ITEMS then break end
            if has_author(item, name) then table.insert(items, item) end
        end
        return pandoc.RawBlock("html", components.card_section({
            items = items,
            title = cfg.title,
            -- Espace en `+` : Quarto décode `%20` en espace brute dans l'adresse.
            more_url = EXPLORER_URL .. "?auteur=" .. (utils.url_encode(name):gsub("%%20", "+")),
            more_label = cfg.more_label,
        }, {
            view = "list",
            title = "Ses publications",
            more_label = "Tous les articles de cet auteur",
            light = true,
            id = "ses-publications",
            more_hint = name,
        }))
    end
})
