-- Structure d'une page d'article, avant tout autre filtre.
--
-- Le même fichier peut produire la page et un PDF. La structure (`.ife-article` et ses
-- colonnes) ne concerne que la page : hors HTML, les blocs `.ife-article*` sont retirés et
-- leur contenu reprend sa place au premier niveau, où les autres formats l'attendent.
--
-- En HTML, dans la structure :
--   - un contenu écrit pour la marge (`.column-margin`, `.aside`) reste dans le texte, là où
--     il est écrit : la colonne de droite porte les actions de l'article ;
--   - quand l'article a des intertitres de niveau 1, tous descendent d'un niveau : le h1 de
--     la page est le titre du bandeau. Le titre d'un bloc `.ife-links` garde son niveau ;
--   - un bloc `.ife-links` réservé à la bibliographie (`::: {#refs}`) disparaît quand le texte
--     ne cite aucune référence.
--
-- `at: pre-ast` : Quarto choisit la mise en page d'après `.column-margin`, et les filtres
-- d'un format PDF peuvent chercher un bloc au premier niveau du document.

local MARGIN = { ["column-margin"] = true, ["aside"] = true }

-- Renvois de Quarto, écrits comme des citations (`@fig-pib`) : pas des références.
local CROSSREFS = pandoc.List({ "fig", "tbl", "eq", "sec", "lst", "tip", "nte", "wrn", "imp",
    "cau", "thm", "lem", "cor", "prp", "cnj", "def", "exm", "exr", "sol", "rem", "alg" })

local function is_structure(block)
    return block.t == "Div"
        and block.classes:find_if(function(c) return c:match("^ife%-article") ~= nil end) ~= nil
end

local function without_structure(blocks)
    local flat = pandoc.Blocks({})
    for _, block in ipairs(blocks) do
        if is_structure(block) then
            flat:extend(without_structure(block.content))
        else
            flat:insert(block)
        end
    end
    return flat
end

if not quarto.doc.is_format("html") then
    return {
        Pandoc = function(doc)
            doc.blocks = without_structure(doc.blocks)
            return doc
        end
    }
end

local function out_of_margin(el)
    if not el.classes:find_if(function(c) return MARGIN[c] end) then return nil end
    el.classes = el.classes:filter(function(c) return not MARGIN[c] end)
    return el
end

local function lower_headings(main)
    local top = false
    main:walk({ Header = function(h) top = top or h.level == 1 end })
    if not top then return main end
    return main:walk({
        traverse = "topdown",
        Div = function(div)
            if div.classes:includes("ife-links") then return div, false end
        end,
        Header = function(h)
            h.level = math.min(h.level + 1, 6)
            return h
        end
    })
end

local function cites_references(doc)
    if doc.meta.nocite then return true end
    local found = false
    doc.blocks:walk({
        Cite = function(cite)
            for _, citation in ipairs(cite.citations) do
                local prefix = citation.id:match("^(%a+)%-")
                if not (prefix and CROSSREFS:includes(prefix:lower())) then found = true end
            end
        end
    })
    return found
end

local function has_refs(div)
    local found = false
    div:walk({ Div = function(d) found = found or d.identifier == "refs" end })
    return found
end

return {
    Pandoc = function(doc)
        local cites = cites_references(doc)
        doc.blocks = doc.blocks:walk({
            Div = function(div)
                if not div.classes:includes("ife-article__main") then return nil end
                div = div:walk({
                    Div = function(d)
                        if not cites and d.classes:includes("ife-links") and has_refs(d) then return {} end
                        return out_of_margin(d)
                    end,
                    Span = out_of_margin,
                })
                return lower_headings(div)
            end
        })
        return doc
    end
}
