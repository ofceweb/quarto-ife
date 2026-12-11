-- Composants propres aux sous-sites (Prévision, Nowcast).
-- Le bandeau et le menu secondaire d'un sous-site sont dans `bands.lua`.

-- Chargé par un shortcode ou un filtre, qui a déjà ajouté `ife-website/` aux chemins
-- de `require` : les modules partagés y portent le nom `components.<module>`.
local utils = require("components.utils")
local boutons = require("components.buttons")
local article = require("components.article")

local soussite = {}

-- Adresse de la page dans le site : « /nowcast/construction.html », « /nowcast/ » pour
-- un index.
local function page_path()
    local rel = quarto.doc.input_file:sub(#quarto.project.directory + 2):gsub("%.qmd$", ".html")
    return "/" .. rel:gsub("index%.html$", "")
end

--- Menu secondaire d'un sous-site, lu dans l'en-tête de la page (`ife-subsite-menu`) :
--- entrées et rubriques en texte. La rubrique en cours est celle dont l'adresse est
--- celle de la page (ou marquée `current: true`) ; son entrée est l'entrée en cours.
--- Les pages d'un sous-site partagent ainsi un seul menu (`_metadata.yml` du dossier).
--- @param menu table|nil `ife-subsite-menu`
--- @return table `{ { label, current, links = { { label, href, current } } } }`
function soussite.menu_items(menu)
    local items = {}
    if type(menu) ~= "table" then return items end
    local here = page_path()
    for _, entry in ipairs(menu) do
        local links, entry_current = {}, entry.current == true
        for _, link in ipairs(entry.links or {}) do
            local href = utils.to_str(link.href)
            local current = link.current == true or href:gsub("index%.html$", "") == here
            if current then entry_current = true end
            table.insert(links, { label = utils.to_str(link.label), href = href, current = current })
        end
        table.insert(items, { label = utils.to_str(entry.label), current = entry_current, links = links })
    end
    return items
end

--- Partie et rubrique en cours du menu secondaire.
--- @param menu table|nil `ife-subsite-menu`
--- @return table|nil entry `{ label, links }`, table|nil link `{ label, href }`
function soussite.current_section(menu)
    for _, entry in ipairs(soussite.menu_items(menu)) do
        for _, link in ipairs(entry.links) do
            if link.current then return entry, link end
        end
    end
    return nil
end

--- Fil d'Ariane d'une page de sous-site, au-dessus du titre du contenu : partie, puis
--- rubrique en cours (« International › Synthèse internationale »). La partie mène à
--- sa première rubrique ; la rubrique, page en cours, est marquée `aria-current`.
--- Zone de navigation nommée « Fil d'Ariane » (RGAA 12.1).
--- Quand la rubrique porte le nom du titre du contenu, le fil d'Ariane le répète : il
--- est remplacé par la seule partie (« Données »), en étiquette, affichée sur mobile
--- seulement, où le menu replié ne montre plus la partie en cours (`.ife-part-label`).
--- @param menu table|nil `ife-subsite-menu`
--- @param title string|nil Titre du contenu, sous le fil d'Ariane
--- @return string Chaîne vide sans rubrique en cours
function soussite.breadcrumb(menu, title)
    local entry, link = soussite.current_section(menu)
    if not entry then return "" end
    if utils.to_str(title) ~= "" and utils.to_str(title) == link.label then
        return '<p class="ife-part-label">' .. utils.html_escape(entry.label) .. "</p>"
    end
    local first = entry.links[1]
    local function item(label, href, current)
        return string.format('<li><a href="%s"%s>%s</a></li>', utils.html_escape(href),
            current and ' aria-current="page"' or "", utils.html_escape(label))
    end
    return '<nav class="ife-breadcrumb" aria-label="Fil d\'Ariane"><ol>'
        .. item(entry.label, first.href, false)
        .. item(link.label, link.href, true)
        .. "</ol></nav>"
end

-- Couleurs des indicateurs (Figma « indicateur ») : fond et texte.
local COLORS = { cepii = true, ofce = true, primary = true, clair = true }

--- Indicateurs chiffrés d'un sous-site (Nowcast) : une rangée de cartes de couleur,
--- chacune avec une icône, un intitulé et sa valeur. Liste de définitions : l'intitulé
--- (`dt`) et la valeur (`dd`) sont lus ensemble. Les icônes sont décoratives.
--- @param items table `{ { label, value, icon, color, text } }`
---   `icon` : nom Bootstrap Icons (`graph-up`, `sliders`, `clock`…) ;
---   `color` : `cepii`, `ofce`, `primary` ou `clair` ;
---   `text` : vrai pour une valeur en mots (« Activité ») plutôt qu'un chiffre, plus petite.
--- @return string
function soussite.indicators(items)
    local html = {}
    for _, item in ipairs(items) do
        local label = utils.html_escape(utils.to_str(item.label))
        local value = utils.html_escape(utils.to_str(item.value))
        if label ~= "" and value ~= "" then
            local color = utils.to_str(item.color)
            if not COLORS[color] then color = "primary" end
            local icon = utils.to_str(item.icon)
            table.insert(html, string.format(
                '<div class="ife-indicator ife-indicator--%s%s"><dt class="ife-indicator__label">%s<span>%s</span></dt>'
                    .. '<dd class="ife-indicator__value">%s</dd></div>',
                color,
                item.text and " ife-indicator--text" or "",
                icon ~= "" and ('<i class="bi bi-' .. utils.html_escape(icon) .. '" aria-hidden="true"></i>') or "",
                label,
                value
            ))
        end
    end
    if #html == 0 then return "" end
    return '<dl class="ife-indicators">' .. table.concat(html) .. "</dl>"
end

--- Boutons sous un tableau ou un graphique de données (Nowcast), à la suite comme le
--- bouton « Données » d'un graphique d'article : télécharger les données (format écrit
--- dessous), accéder aux vintages, et « Citation », qui ouvre la référence à citer dans
--- une fenêtre, comme « Partage & Citation » d'un article (`article.citation_modal`).
--- Chaque bouton est omis sans sa donnée.
--- @param opts table `data` (adresse du fichier), `data_label` (« Données »),
---   `vintages` (adresse), `citation` (HTML de la référence), `subject` (ce que
---   concernent les données, lu par les lecteurs d'écran : « du groupe Construction »)
--- @return string
function soussite.data_actions(opts)
    local parts = {}
    local subject = utils.to_str(opts.subject)
    local data = utils.to_str(opts.data)
    if data ~= "" then
        local ext = data:gsub("[?#].*$", ""):match("%.(%w+)$")
        local info = ext and ext:upper() or ""
        local hidden = (subject ~= "" and (" " .. subject) or "") .. (info ~= "" and (" (" .. info .. ")") or "")
        local label = utils.to_str(opts.data_label)
        if label == "" then label = "Données" end
        local button = boutons.cta_button(label, data, "outline-dark", "bi-download", nil, hidden)
        if not data:match("^%a+:") then button = button:gsub("^<a ", "<a download ", 1) end
        table.insert(parts, '<div class="ife-data-actions__item">' .. button
            .. (info ~= "" and ('<p class="ife-data-actions__file" aria-hidden="true">' .. info .. "</p>") or "")
            .. "</div>")
    end
    local vintages = utils.to_str(opts.vintages)
    if vintages ~= "" then
        table.insert(parts, '<div class="ife-data-actions__item">'
            .. boutons.cta_button("Vintages hebdomadaires", vintages, "outline-dark", "bi-clock-history")
            .. "</div>")
    end
    local citation = utils.to_str(opts.citation)
    local modal = ""
    if citation ~= "" then
        table.insert(parts, '<div class="ife-data-actions__item">'
            .. '<button type="button" class="ife-btn ife-btn--outline-dark" aria-haspopup="dialog" data-modal="ife-cite-modal">'
            .. '<i class="bi bi-quote" aria-hidden="true"></i><span>Citation</span></button></div>')
        modal = article.citation_modal(citation, "ife-cite-modal")
    end
    if #parts == 0 then return "" end
    return '<div class="ife-data-actions">' .. table.concat(parts) .. "</div>" .. modal
end

return soussite
