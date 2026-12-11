-- Boutons « Rubrique précédente » et « Rubrique suivante » d'un sous-site (Prévision,
-- Nowcast), sous le contenu. Rendus par `components.article_rubriques`.
-- Ils se calculent à partir du menu secondaire (`ife-subsite-menu`) : la rubrique avant et
-- la rubrique après la rubrique en cours (celle de l'adresse de la page), dans l'ordre
-- du menu. En bout
-- d'entrée, ils passent à l'entrée voisine. Le menu boucle : la « précédente » de la
-- toute première rubrique est la toute dernière, et inversement ; les deux boutons sont
-- donc toujours là.
--
-- Sans rubrique en cours dans le menu, ils viennent de l'en-tête de la page :
--   ife-subsite-pager:
--     previous: { title: "…", url: "…" }
--     next: { title: "…", url: "…" }
--
-- Shortcode : {{< ife-subsite-pager >}}

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local components = require("components.components")
local renames = require("components.renames")

-- Rubriques voisines de la rubrique en cours, dans l'ordre du menu secondaire.
local function from_menu(menu)
    local links = {}
    for _, entry in ipairs(components.menu_items(menu)) do
        for _, link in ipairs(entry.links) do
            table.insert(links, { title = link.label, url = link.href, current = link.current })
        end
    end
    local n = #links
    if n < 2 then return nil end
    for i, link in ipairs(links) do
        if link.current then return links[(i - 2) % n + 1], links[i % n + 1] end
    end
    return nil
end

return renames.shortcodes({
    ["ife-subsite-pager"] = function(args, kwargs, meta)
        local prev, next = from_menu(renames.meta(meta, "ife-subsite-menu"))
        local pager = renames.meta(meta, "ife-subsite-pager")
        if not prev and not next and type(pager) == "table" then
            prev = renames.subkeys(pager.previous, "ife-subsite-pager-link")
            next = renames.subkeys(pager.next, "ife-subsite-pager-link")
        end
        local html = components.article_rubriques(prev, next)
        if html == "" then return pandoc.Str("") end
        return pandoc.RawBlock("html", html)
    end
})
