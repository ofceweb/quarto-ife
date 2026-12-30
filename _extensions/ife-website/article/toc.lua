-- Sommaire d'un article : liste des intertitres, dans la colonne de gauche (`.ife-article__start`).
-- Filtre : le sommaire apparaît tout seul dès que l'article a au moins MIN_HEADINGS
-- intertitres (3). Un article court, sans parties, n'en a pas besoin : c'est le cas de
-- la plupart des billets de l'OFCE. La bibliographie et les listes de liens (`.ife-links`)
-- figurent dans le sommaire mais ne comptent pas pour ce seuil : ce ne sont pas des
-- parties du texte. `toc: false` retire le sommaire même au-delà du seuil.
-- Un titre de classe `unlisted` (titre du résumé, d'un encadré ou d'une note) n'y entre pas.
-- Sans sommaire, la colonne de gauche disparaît et le texte s'élargit (pages/_article.scss).
-- Les entrées sont les intertitres du premier niveau utilisé dans le texte (`##`, ou `###`
-- dans un article sans `##`), et les titres des listes de liens, avec leur ancre. Le sommaire ne s'écrit jamais à la main.
-- Script `toc.js` : entrée active, fenêtre sur mobile, masquage au défilement.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local components = require("components.components")

-- Nombre d'intertitres du texte à partir duquel le sommaire s'affiche (seuil à valider
-- avec le client).
local MIN_HEADINGS = 3

-- Intertitres de l'article (colonne `.ife-article__main`), au premier niveau utilisé,
-- et le nombre de ceux du texte (hors bibliographie et listes de liens).
local function article_headers(blocks)
    local found = {}
    local function walk(list, inside, in_links)
        for _, block in ipairs(list) do
            if block.t == "Div" then
                walk(block.content, inside or block.classes:includes("ife-article__main"),
                    in_links or block.classes:includes("ife-links"))
            elseif block.t == "Header" and inside and block.identifier ~= ""
                and not block.classes:includes("unlisted") then
                table.insert(found, { header = block, links = in_links })
            end
        end
    end
    walk(blocks, false, false)
    local level = 6
    for _, f in ipairs(found) do
        if not f.links then level = math.min(level, f.header.level) end
    end
    local headers, text_count = {}, 0
    for _, f in ipairs(found) do
        if f.header.level == level or (f.links and f.header.level < level) then
            table.insert(headers, f.header)
            if not f.links then text_count = text_count + 1 end
        end
    end
    return headers, text_count
end

local function toc_html(headers)
    local entries = {}
    for _, h in ipairs(headers) do
        local text = pandoc.write(pandoc.Pandoc({ pandoc.Plain(h.content) }), "html", { wrap_text = "none" })
        table.insert(entries, { id = h.identifier, html = (text:gsub("%s+$", "")) })
    end
    return components.toc_html(entries)
end

return {
    Pandoc = function(doc)
        if not PANDOC_WRITER_OPTIONS.table_of_contents then return nil end
        local headers, text_count = article_headers(doc.blocks)
        if text_count < MIN_HEADINGS then return nil end
        local html = pandoc.RawBlock("html", toc_html(headers))
        local placed = false
        doc.blocks = doc.blocks:walk({
            Div = function(div)
                if placed or not div.classes:includes("ife-article__start") then return nil end
                placed = true
                div.content = pandoc.Blocks({ html })
                return div
            end
        })
        if placed then
            quarto.doc.add_html_dependency({
                name = "ife-sommaire",
                version = "0.1.0",
                scripts = { "../components/sticky-bar.js", "toc.js" },
            })
        end
        return doc
    end
}
