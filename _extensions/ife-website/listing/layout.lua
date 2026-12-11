-- Structure d'une page de listing : la page écrit un seul bloc `.ife-listing` avec les
-- composants voulus, et ce filtre les range en colonnes, dans l'ordre d'écriture.
--
--   ::: {.ife-listing}
--   {{< ife-listing-filters >}}
--
--   {{< ife-listing-header title="Publications" >}}
--
--   {{< ife-listing-results >}}
--
--   {{< ife-listing-pagination >}}
--   :::
--
-- Colonne de gauche : le sommaire (`ife-listing-toc`) et les filtres
-- (`ife-listing-filters`), dans `.ife-listing__aside` avec un sommaire, sinon dans
-- `.ife-listing__filters`. Colonne de droite (`.ife-listing__results`) : tout le reste.
-- Un bloc qui contient déjà `.ife-listing__inner`, écrit à la main, reste tel quel.
-- Filtre placé après les raccourcis (`at: post-quarto`) : il lit le HTML qu'ils produisent.

--- Colonne d'un bloc, d'après le début de son HTML.
local function column(block)
    if block.t ~= "RawBlock" then return "results" end
    if block.text:match('^%s*<nav class="ife%-toc"') then return "toc" end
    if block.text:match('^%s*<div class="ife%-filters') then return "filters" end
    return "results"
end

local function has_inner(div)
    for _, block in ipairs(div.content) do
        if block.t == "Div" and block.classes:includes("ife-listing__inner") then return true end
    end
    return false
end

return {
    Div = function(div)
        if not div.classes:includes("ife-listing") or has_inner(div) then return nil end
        local parts = { toc = pandoc.Blocks({}), filters = pandoc.Blocks({}), results = pandoc.Blocks({}) }
        for _, block in ipairs(div.content) do
            parts[column(block)]:insert(block)
        end
        local inner = pandoc.Blocks({})
        local filters = #parts.filters > 0
            and pandoc.Div(parts.filters, pandoc.Attr("", { "ife-listing__filters" })) or nil
        if #parts.toc > 0 then
            if filters then parts.toc:insert(filters) end
            inner:insert(pandoc.Div(parts.toc, pandoc.Attr("", { "ife-listing__aside" })))
        elseif filters then
            inner:insert(filters)
        end
        inner:insert(pandoc.Div(parts.results, pandoc.Attr("", { "ife-listing__results" })))
        div.content = { pandoc.Div(inner, pandoc.Attr("", { "ife-listing__inner" })) }
        return div
    end
}
