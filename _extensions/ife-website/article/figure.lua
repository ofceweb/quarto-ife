-- Graphique ou tableau d'article : bloc Quarto numéroté, avec sous son contenu la source
-- et le bouton « Données ».
-- Filtre : donne le style IFE (classe `ife-graph`) à tout bloc `#fig-…` (graphique) ou
-- `#tbl-…` (tableau), et lui ajoute un pied quand il porte `source` ou `data`.
--
--   ::: {#fig-douanes source="Sources : U.S. Treasury, calculs de l'auteur." data="donnees/douanes.csv"}
--   ![](images/douanes.png){fig-alt="Description du graphique pour les lecteurs d'écran."}
--
--   Titre du graphique
--   :::
--
-- Quarto numérote le bloc et place le titre au-dessus (« Graphique 1. Titre »,
-- « Tableau 1. Titre »). Un tableau produit en R (gt, comme à l'OFCE) s'écrit de même,
-- dans un bloc `#tbl-…`.
-- `fig-alt` : texte alternatif d'un graphique, obligatoire, car il porte de l'information.
-- `source` (facultatif) : texte de la source, Markdown inline accepté (liens).
-- `data` (facultatif) : fichier ou URL des données. Un fichier du site se télécharge
-- sans quitter la page. Le bouton se lit « Données du graphique 1 (CSV, 2 ko) » ;
-- le format et le poids s'affichent aussi sous le bouton.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local labels = require("components.labels")
local boutons = require("components.buttons")
local renames = require("components.renames")

-- Numérotation propre à chaque type, comme celle de Quarto.
local KINDS = {
    Figure = { label = " du graphique %d", count = 0 },
    Table = { label = " du tableau %d", count = 0 },
}

-- « CSV, 2 ko » : format (extension du chemin, sans domaine ni paramètres) et poids.
local function file_info(href)
    local parts = {}
    local ext = href:gsub("^https?://[^/]*", ""):gsub("[?#].*$", ""):match("%.(%w+)$")
    if ext then table.insert(parts, ext:upper()) end
    local size = utils.file_size(href)
    if size ~= "" then table.insert(parts, size) end
    return table.concat(parts, ", ")
end

local function data_html(href, kind)
    local info = file_info(href)
    local hidden = labels.get(kind.label):format(kind.count)
    if info ~= "" then hidden = hidden .. " (" .. info .. ")" end
    local button = boutons.cta_button(labels.get("Données"), href, "outline-dark", "bi-download", nil, hidden)
    -- Fichier du site : téléchargé directement, sans ouvrir d'onglet (comme à l'OFCE).
    if not href:match("^%a+:") then
        button = button:gsub("^<a ", "<a download ", 1)
    end
    -- Format et poids visibles sous le bouton. Déjà dans le nom du lien : masqués
    -- aux lecteurs d'écran, pour ne pas les entendre deux fois.
    local visible = ""
    if info ~= "" then
        visible = '<p class="ife-graph__file" aria-hidden="true">' .. utils.html_escape(info) .. "</p>"
    end
    return '<div class="ife-graph__data">' .. button .. visible .. "</div>"
end

local function foot_html(source, data, kind)
    local parts = {}
    if source ~= "" then
        table.insert(parts, '<p class="ife-graph__source">' .. utils.rich_inline(source) .. "</p>")
    end
    if data ~= "" then
        table.insert(parts, data_html(data, kind))
    end
    return '<div class="ife-graph__foot">' .. table.concat(parts) .. "</div>"
end

return {
    -- Ordre du document, pour suivre la numérotation de Quarto.
    traverse = "topdown",
    -- Quarto lit un bloc `#fig-…` ou `#tbl-…` comme un objet FloatRefTarget, titre à part.
    FloatRefTarget = function(float)
        local kind = KINDS[float.type]
        if not kind then return nil end
        kind.count = kind.count + 1
        -- Relie le titre de Quarto au graphique ou au tableau, pour les lecteurs d'écran.
        quarto.doc.add_html_dependency({
            name = "ife-legende",
            version = "0.1.0",
            scripts = { "caption.js" },
        })
        -- Style IFE pour tout graphique ou tableau numéroté, même sans source ni données.
        float.classes:insert("ife-graph")
        local source = utils.to_str(float.attributes["source"])
        local data = utils.to_str(renames.attr(float.attributes, "data"))
        if source == "" and data == "" then return float end
        float.attributes["source"] = nil
        float.attributes["data"] = nil
        float.attributes["donnees"] = nil
        -- Le contenu est un bloc seul ou une liste de blocs : le pied vient après.
        local blocks = pandoc.Blocks({})
        if pandoc.utils.type(float.content) == "Blocks" then
            blocks:extend(float.content)
        else
            blocks:insert(float.content)
        end
        blocks:insert(pandoc.RawBlock("html", foot_html(source, data, kind)))
        float.content = blocks
        return float
    end
}
