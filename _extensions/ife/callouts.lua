-- Encadrés et notes de Quarto dans la boîte de l'IFE.
--
-- Les documents de l'OFCE écrivent leurs encadrés et leurs notes avec les blocs de
-- Quarto, qui les numérotent et y renvoient (`@tip-nowcasting` → « encadré 1 ») :
--
--   ::: {#tip-nowcasting .callout-tip title="Prévision en temps réel du PIB"}
--   ::: {#nte-chainage .callout-note title="Les effets de chaînage"}
--
-- Le filtre remplace chaque `.callout-tip` et `.callout-note` par la boîte grise bordée,
-- coin coupé (`ife-box--tip`, `ife-box--note`, style `sass/composants/article/_box.scss`).
-- Les autres blocs de Quarto (warning, important, caution) restent tels quels.
--   Titre : « Encadré 1. Titre », un vrai titre de section hors du sommaire (classe
--     `unlisted`), sans l'icône de lien de Quarto (classe `no-anchor` : le titre n'a pas
--     d'identifiant, l'icône mènerait en haut de la page), du niveau sous le dernier titre qui précède dans la page, ou h2 s'il
--     n'y en a aucun. Le mot vient du réglage `crossref` du format (`tip-title`,
--     `nte-title`), comme dans les renvois. Comme Quarto, seul un identifiant `tip-…`
--     (encadré) ou `nte-…` (note) est numéroté ; un autre identifiant reste l'ancre de
--     la boîte, sans numéro. Sans titre ni numéro, la boîte n'a pas de titre.
--   Repli : la boîte est repliable sauf `collapse="false"` (l'inverse de Quarto). Le
--     script `box.js` la replie si elle dépasse deux lignes, avec « Lire la suite ».
-- Le filtre donne aussi un identifiant au corps de chaque boîte, cible du bouton, et
-- ajoute `box.js` à la page dès qu'elle a une boîte repliable, y compris le résumé et
-- l'ancien `.exergue` construits par ife-website.
--
-- Lancé après les filtres de Quarto (`at: post-quarto`) : les renvois sont déjà résolus
-- vers l'identifiant du bloc, que la boîte garde. Quarto n'a pas encore écrit
-- « Encadré 1. » dans le titre : le filtre compte lui-même, dans l'ordre de la page,
-- comme Quarto (scripts/check-structure.py compare titre et renvoi).

local KINDS = {
    tip = { variant = "tip", prefix = "tip-", key = "tip-title", default = "Encadré" },
    note = { variant = "note", prefix = "nte-", key = "nte-title", default = "Note" },
}

local counters = { tip = 0, note = 0 }
local bodies = 0
local last_level = nil
local needs_script = false
local crossref = {}

--- Inlines d'une valeur de Quarto ou de l'en-tête : texte, inlines ou blocs.
local function to_inlines(value)
    if value == nil then return pandoc.Inlines({}) end
    local kind = pandoc.utils.type(value)
    if kind == "Inlines" then return value end
    if kind == "Inline" then return pandoc.Inlines({ value }) end
    if kind == "Blocks" then return pandoc.utils.blocks_to_inlines(value) end
    if kind == "Block" then
        if value.t == "Plain" or value.t == "Para" then return value.content end
        return pandoc.utils.blocks_to_inlines({ value })
    end
    return pandoc.Inlines(pandoc.utils.stringify(value))
end

local function to_blocks(value)
    if value == nil then return pandoc.Blocks({}) end
    if pandoc.utils.type(value) == "Block" then return pandoc.Blocks({ value }) end
    return value
end

local function is_box_title(header)
    return header.classes:includes("ife-box__title") or header.classes:includes("unlisted")
end

--- Titre de la boîte : « Encadré 1. » + titre, ou nil.
local function box_title(kind, identifier, title)
    local inlines = pandoc.Inlines({})
    local prefix = KINDS[kind].prefix
    if identifier:sub(1, #prefix) == prefix then
        counters[kind] = counters[kind] + 1
        local word = crossref[KINDS[kind].key]
        inlines:extend(word and to_inlines(word) or pandoc.Inlines(KINDS[kind].default))
        inlines:insert(pandoc.Space())
        inlines:insert(pandoc.Str(tostring(counters[kind])))
        inlines:extend(crossref["title-delim"] and to_inlines(crossref["title-delim"]) or pandoc.Inlines("."))
    end
    if #title > 0 then
        if #inlines > 0 then inlines:insert(pandoc.Space()) end
        inlines:extend(title)
    end
    if #inlines == 0 then return nil end
    local level = math.min((last_level or 1) + 1, 6)
    return pandoc.Header(level, inlines, pandoc.Attr("", { "ife-box__title", "unlisted", "no-anchor" }))
end

return {
    {
        Meta = function(meta)
            if type(meta.crossref) == "table" then crossref = meta.crossref end
        end
    },
    {
        traverse = "topdown",
        Header = function(header)
            if not is_box_title(header) then last_level = header.level end
        end,
        Callout = function(el)
            local kind = el.type
            if not KINDS[kind] then return nil end
            local identifier = (el.attr and el.attr.identifier) or el.identifier or ""
            local collapsible = el.collapse ~= false and tostring(el.collapse) ~= "false"
            if collapsible then needs_script = true end

            local box = {}
            local title = box_title(kind, identifier, to_inlines(el.title))
            if title then table.insert(box, title) end
            table.insert(box, pandoc.Div(to_blocks(el.content), pandoc.Attr("", { "ife-box__body" })))

            local classes = { "ife-box", "ife-box--" .. KINDS[kind].variant }
            if collapsible then table.insert(classes, "ife-box--collapsible") end
            return pandoc.Div(
                { pandoc.Div(box, pandoc.Attr("", { "ife-box__box" })) },
                pandoc.Attr(identifier, classes)
            )
        end,
        Div = function(div)
            if div.classes:includes("ife-box--collapsible") then needs_script = true end
            if div.classes:includes("ife-box__body") and div.identifier == "" then
                bodies = bodies + 1
                div.identifier = "ife-box-body-" .. bodies
                return div
            end
        end,
    },
    {
        Pandoc = function()
            if needs_script then
                quarto.doc.add_html_dependency({
                    name = "ife-box",
                    version = "0.1.0",
                    scripts = { "box.js" },
                })
            end
        end
    },
}
