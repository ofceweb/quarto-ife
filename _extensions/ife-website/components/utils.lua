-- Utils - Fonctions utilitaires partagées par les shortcodes Quarto ife-website
--
-- Dans webhome, `read_items_from_json` était dupliqué dans chaque shortcode.
-- Il est factorisé ici, avec l'échappement HTML repris tel quel.

local utils = {}

-- Anciens noms des shortcodes, arguments et clés, acceptés pendant une version.
local renames = require("components.renames")
local labels = require("components.labels")

-- Dossier où Quarto copie les images de l'extension (ife/assets/img/) : la
-- dépendance ife-img déclarée par ife/brand.lua. Quarto rend relative à
-- chaque page une adresse en /site_libs/.
utils.IMG = "/site_libs/quarto-contrib/ife-img"

--- Échape les caractères HTML spéciaux (& < > ") dans une chaîne de caractères
--- @param text string|nil La chaîne de caractère à échapper
--- @return string La chaîne échappée (chaîne vide si text est nil ou vide)
function utils.html_escape(text)
    if not text then return "" end
    text = string.gsub(text, "&", "&amp;")
    text = string.gsub(text, "<", "&lt;")
    text = string.gsub(text, ">", "&gt;")
    text = string.gsub(text, '"', "&quot;")
    return text
end

--- Titre échappé, dont la ponctuation double reste sur la ligne de son mot : l'espace qui
--- la sépare devient insécable (« perfusion ? »). `*mot*` s'affiche en italique.
--- @param text string|nil
--- @return string
function utils.title_html(text)
    local html = utils.html_escape(text):gsub(" ([?!:;])", "\u{a0}%1")
    html = html:gsub(" »", "\u{a0}»"):gsub("« ", "«\u{a0}")
    html = html:gsub("%*([^%s%*][^%*]*)%*", "<em>%1</em>")
    return html
end

--- Rend un champ texte (Markdown + HTML inline) en HTML inline, sans
--- enveloppe <p>, pour tenir dans un <p> ou un <h3> existant.
--- @param value any Texte Markdown, HTML inline, ou valeur Pandoc
--- @return string HTML inline (chaîne vide si l'entrée est vide)
function utils.rich_inline(value)
    if value == nil then return "" end
    -- Valeur du YAML de la page : Pandoc l'a déjà lue en Markdown, on l'écrit telle quelle
    -- (la passer par `to_str` perdrait l'italique).
    local kind = pandoc.utils.type(value)
    if kind == "Inlines" then
        local html = pandoc.write(pandoc.Pandoc({ pandoc.Plain(value) }), "html")
        return (html:gsub("%s+$", ""))
    end
    if kind == "Blocks" then
        local inlines = pandoc.utils.blocks_to_inlines(value)
        local html = pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), "html")
        return (html:gsub("%s+$", ""))
    end
    local text = utils.to_str(value)
    if text == "" then return "" end
    -- Texte d'un JSON : seule la mise en forme dans la ligne compte. Une marque de bloc en
    -- début de ligne (« - 0,3 % », « 2025. », « # Titre », « > ») est échappée pour rester
    -- du texte ; `*italique*` en début de ligne reste de l'italique.
    text = text:gsub("[^\n]+", function(line)
        line = line:gsub("^%s+", "")
        line = line:gsub("^([%-%+%*])(%s)", "\\%1%2")
        line = line:gsub("^(#+)(%s)", "\\%1%2")
        line = line:gsub("^>", "\\>")
        line = line:gsub("^(%(?%d+)([%.%)])(%s)", "%1\\%2%3")
        return line
    end)
    local doc = pandoc.read(text, "markdown")
    local inlines = pandoc.utils.blocks_to_inlines(doc.blocks)
    local html = pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), "html")
    return (html:gsub("%s+$", ""))
end

--- Convertit une valeur Pandoc (MetaInlines, etc.) ou un string Lua natif (JSON)
--- @param val any
--- @return string
function utils.to_str(val)
    if val == nil then return "" end
    local t = type(val)
    if t == "string" then return val end
    if t == "number" or t == "boolean" then return tostring(val) end
    local ok, s = pcall(pandoc.utils.stringify, val)
    if ok and s then return s end
    return ""
end

local function is_absolute_path(filepath)
    return filepath:match("^/") or filepath:match("^%a:")
end

--- Construit la liste des chemins à essayer pour un fichier relatif au projet
--- @param filepath string
--- @return table
local function candidate_paths(filepath)
    local paths = { filepath }
    if not is_absolute_path(filepath) then
        local cwd = (pandoc.system and pandoc.system.get_working_directory
            and pandoc.system.get_working_directory()) or "."
        local project_dir = (quarto.project and quarto.project.directory) or cwd
        table.insert(paths, 1, project_dir .. "/" .. filepath)
        table.insert(paths, cwd .. "/" .. filepath)
    end
    return paths
end

--- Lit et décode un fichier JSON (UTF-8). Retourne nil si le fichier est
--- introuvable ou si le JSON est invalide.
--- @param filepath string Chemin relatif au projet ou absolu
--- @return table|nil
function utils.read_json(filepath)
    if not filepath or filepath == "" then return nil end

    local content = nil
    for _, path in ipairs(candidate_paths(filepath)) do
        local file = io.open(path, "r")
        if file then
            content = file:read("*all")
            file:close()
            break
        end
    end
    if not content or content == "" then return nil end

    -- BOM UTF-8 éventuellement ajouté par un éditeur Windows
    if content:sub(1, 3) == "\239\187\191" then
        content = content:sub(4)
    end

    local ok, data = pcall(quarto.json.decode, content)
    if not ok or type(data) ~= "table" then return nil end
    return data
end

--- Lit un JSON `{ "items": [...] }` et retourne la table `items`.
--- Retourne une table vide si le fichier est absent, invalide, ou sans `items`.
--- @param filepath string Chemin relatif au projet ou absolu
--- @return table
function utils.read_items_from_json(filepath)
    local data = utils.read_json(filepath)
    if not data or not data.items then return {} end
    return data.items
end

--- True si la valeur stringifiée se termine par `.json`
--- @param val any
--- @return string|nil
local function as_json_path(val)
    if val == nil then return nil end
    local s = utils.to_str(val)
    if s ~= "" and s:match("%.json$") then return s end
    return nil
end

--- Résout les items d'un bloc : chemin JSON (`"file.json"` ou `{ items: "file.json" }`)
--- ou liste YAML inline (`{ items: [ {...}, ... ] }`).
--- @param block_data any Valeur lue dans le YAML du document
--- @return table
function utils.load_items(block_data)
    if not block_data then return {} end

    if type(block_data) == "table" and block_data.items then
        local filepath = as_json_path(block_data.items)
        if filepath then
            return utils.read_items_from_json(filepath)
        end
        local items = {}
        for _, item in ipairs(block_data.items) do
            table.insert(items, item)
        end
        return items
    end

    local filepath = as_json_path(block_data)
    if filepath then
        return utils.read_items_from_json(filepath)
    end
    return {}
end

--- Lit la config d'un shortcode sous `extensions: ife-website: <key>:`
--- (l'ancien nom du shortcode y est encore lu, avec un avertissement).
--- @param meta table Métadonnées Pandoc du document
--- @param key string Nom du shortcode (`ife-band-special`, `ife-home-featured`, ...)
--- @return table|nil `{ items, title, url, more_url, more_label,
---                     intro_title, intro_text, json, raw }`
function utils.block_config(meta, key)
    local data = renames.config(meta, key)
    if not data then return nil end

    local title, url, more_url, more_label = "", "", "", ""
    local intro_title, intro_text = "", ""
    if type(data) == "table" then
        title = utils.to_str(data.title)
        url = utils.to_str(data.url)
        more_url = utils.to_str(data["more-url"] or data.more)
        more_label = utils.to_str(data["more-label"])
        intro_title = utils.to_str(data["intro-title"])
        intro_text = utils.to_str(data["intro-text"])
    end

    local filepath = nil
    if type(data) == "table" then
        filepath = as_json_path(data.items)
    end
    if not filepath then
        filepath = as_json_path(data)
    end
    local json = nil
    if filepath then
        json = utils.read_json(filepath)
        if json then
            if intro_title == "" then
                intro_title = utils.to_str(json.intro_title)
            end
            if intro_text == "" then
                intro_text = utils.to_str(json.intro_text)
            end
        end
    end

    return {
        items = utils.load_items(data),
        title = title,
        url = url,
        more_url = more_url,
        more_label = more_label,
        intro_title = intro_title,
        intro_text = intro_text,
        json = json,
        raw = data
    }
end

--- Première valeur non vide parmi les clés (ou indices) d'un item
--- @param item table
--- @param ... string|number
--- @return any|nil
function utils.raw_pick(item, ...)
    if type(item) ~= "table" then return nil end
    for i = 1, select("#", ...) do
        local val = item[select(i, ...)]
        if val ~= nil and utils.to_str(val) ~= "" then
            return val
        end
    end
    return nil
end

--- Comme `raw_pick`, mais retourne toujours une chaîne
--- @param item table
--- @param ... string|number
--- @return string
function utils.pick(item, ...)
    return utils.to_str(utils.raw_pick(item, ...))
end

local MONTHS_FR = {
    "janvier", "février", "mars", "avril", "mai", "juin",
    "juillet", "août", "septembre", "octobre", "novembre", "décembre"
}

local MONTHS_FR_SHORT = {
    "janv.", "févr.", "mars", "avr.", "mai", "juin",
    "juil.", "août", "sept.", "oct.", "nov.", "déc."
}

local MONTHS_EN = {
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
}

local MONTHS_EN_SHORT = {
    "Jan.", "Feb.", "March", "April", "May", "June",
    "July", "Aug.", "Sept.", "Oct.", "Nov.", "Dec."
}

--- Formate une date ISO (`YYYY-MM-DD` ou `YYYY-MM-DDTHH:MM`) dans la langue de la page.
--- Les autres chaînes sont renvoyées telles quelles.
--- @param value any
--- @param short boolean|nil Mois abrégé (`27 juil. 2024`)
--- @return string
function utils.format_date(value, short)
    local iso = utils.to_str(value)
    if iso == "" then return "" end
    local y, m, d, hh, mm = iso:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)[T ](%d%d):(%d%d)")
    if not y then
        y, m, d = iso:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)")
    end
    if not y then return iso end
    local english = labels.lang() == "en"
    local months = short and MONTHS_FR_SHORT or MONTHS_FR
    if english then months = short and MONTHS_EN_SHORT or MONTHS_EN end
    local month = months[tonumber(m)]
    if not month then return iso end
    local date_text = string.format("%d %s %s", tonumber(d), month, y)
    if not hh then return date_text end
    if english then return date_text .. ", " .. hh .. ":" .. mm end
    local h = tonumber(hh)
    local min = tonumber(mm)
    if min == 0 then
        return string.format("%s, %dh", date_text, h)
    end
    return string.format("%s, %dh%02d", date_text, h, min)
end

--- Élément HTML omis si le contenu est vide
--- @param tag string
--- @param class_name string|nil
--- @param content string|nil Déjà échappé si besoin
--- @param attrs string|nil Attributs HTML déjà formatés (ex. ` lang="en"`)
--- @return string
function utils.el(tag, class_name, content, attrs)
    if not content or content == "" then return "" end
    attrs = attrs or ""
    if class_name and class_name ~= "" then
        return string.format('<%s class="%s"%s>%s</%s>', tag, class_name, attrs, content, tag)
    end
    return string.format("<%s%s>%s</%s>", tag, attrs, content, tag)
end

--- Script commun des panneaux dépliants (`components/panel.js`), chargé une fois par page.
function utils.add_panel_dependency()
    quarto.doc.add_html_dependency({
        name = "ife-panel",
        version = "0.1.0",
        scripts = { "../components/panel.js" },
    })
end

--- Script commun de l'adresse des listings (`listing/url.js`), chargé une fois par page.
function utils.add_url_dependency()
    quarto.doc.add_html_dependency({
        name = "ife-url",
        version = "0.1.0",
        scripts = { "../listing/url.js" },
    })
end

local page_has_h1 = false

--- Niveau du titre d'un bandeau : 1 si la page n'a pas encore de h1, sinon 2.
--- La page a un h1 quand le format affiche le titre de Quarto (`title` renseigné, hors
--- page d'article) ou qu'un bandeau précédent l'a pris. Sur une page d'article
--- (`ife-article-page`, posée par article/page.lua), le format n'affiche pas le titre de
--- Quarto (ife/template.html) : le bandeau d'article, ou le premier bandeau, prend le h1.
--- Un titre Markdown `#` dans le corps de la page n'est pas détecté.
--- @param meta table Métadonnées du document
--- @param page_title boolean|nil Vrai pour un bandeau qui porte le titre de la page
--- @return number
function utils.band_heading_level(meta, page_title)
    local quarto_title = meta and not meta["ife-article-page"]
        and utils.to_str(meta.title) ~= ""
    if page_has_h1 or (not page_title and quarto_title) then
        return 2
    end
    page_has_h1 = true
    return 1
end

--- Encodage pourcent d'une chaîne destinée à une query d'URL.
--- La classe est ASCII : `%w` suit la locale et laisse passer l'octet C3 de « é ».
--- @param text string|nil
--- @return string
function utils.url_encode(text)
    local s = utils.to_str(text)
    if s == "" then return "" end
    return (s:gsub("([^A-Za-z0-9%-_%.~])", function(c)
        return string.format("%%%02X", string.byte(c))
    end))
end

--- Attribut `lang` d'un texte en français ou en anglais, s'il n'est pas dans la langue de
--- la page, sinon chaîne vide
--- @param lang string|nil
--- @return string
function utils.lang_attr(lang)
    local code = utils.to_str(lang):lower()
    if (code == "en" or code == "fr") and code ~= labels.lang() then
        return ' lang="' .. code .. '"'
    end
    return ""
end

--- Hôtes du site lui-même : une adresse complète vers l'un d'eux reste dans l'onglet,
--- y compris sur une recette servie à une autre adresse.
local SITE_HOSTS = { ["ife.eco"] = true, ["www.ife.eco"] = true }

--- Vrai si l'adresse mène à un autre site : `http(s)://` vers un hôte autre qu'ife.eco.
--- Une adresse courte (`/ofce/…`) ou complète vers ife.eco reste dans l'onglet. Les
--- fichiers d'ife.eco sont ouverts dans un nouvel onglet par le script de la page
--- (`_extensions/ife/html/nouvel-onglet.html`).
--- @param url string
--- @return boolean
local function opens_new_tab(url)
    local host = utils.to_str(url):lower():match("^https?://([^/?#:]*)")
    return host ~= nil and not SITE_HOSTS[host]
end

--- Attributs `target`/`rel` d'un lien vers un autre site (`opens_new_tab`)
--- @param url string
--- @return string
function utils.link_attrs(url)
    if opens_new_tab(url) then
        return ' target="_blank" rel="noopener noreferrer"'
    end
    return ""
end

--- Mention masquée « nouvelle fenêtre » d'un lien vers un autre site, avec la même
--- règle que `utils.link_attrs`, pour annoncer exactement les nouveaux onglets
--- @param url string
--- @return string
function utils.new_window_hint(url)
    if opens_new_tab(url) then
        return '<span class="visually-hidden">' .. labels.get(" (nouvelle fenêtre)") .. "</span>"
    end
    return ""
end

--- Balise ouvrante d'une carte : `<a>` si URL, sinon `<div>`
--- @param url string|nil
--- @param class_name string
--- @return string
function utils.item_open(url, class_name)
    local href = utils.to_str(url)
    if href == "" then
        return string.format('<div class="%s">', class_name)
    end
    return string.format(
        '<a href="%s" class="%s"%s>',
        utils.html_escape(href),
        class_name,
        utils.link_attrs(href)
    )
end

--- Balise fermante complémentaire de `item_open`
--- @param url string|nil
--- @return string
function utils.item_close(url)
    if utils.to_str(url) == "" then return "</div>" end
    return utils.new_window_hint(url) .. "</a>"
end

--- Bloc image BEM, omis si `src` est vide.
--- Si `decorative` est vrai, `alt` est une chaîne vide (RGAA 1.1 / 1.2).
--- Sinon `alt` est obligatoire : son absence interrompt le rendu.
--- @param src string|nil
--- @param alt string|nil
--- @param wrapper_class string
--- Si `lazy` est vrai, l'image est en chargement différé (`loading="lazy"`) : le
--- navigateur ne la télécharge qu'à l'approche de l'écran, et pas du tout tant qu'elle
--- est masquée. Réservé aux images répétées et souvent hors de l'écran, comme celles
--- des cartes ; une image visible à l'ouverture (bandeau) n'en a pas.
--- @param decorative boolean|nil
--- @param lazy boolean|nil
--- @return string
function utils.image_html(src, alt, wrapper_class, decorative, lazy)
    local href = utils.html_escape(utils.to_str(src))
    if href == "" then return "" end
    local alt_text = ""
    if not decorative then
        alt_text = utils.html_escape(utils.to_str(alt))
        if alt_text == "" then
            error(string.format(
                "image_alt manquant pour l'image informative « %s ». Renseigne le champ image_alt dans le JSON.",
                utils.to_str(src)
            ))
        end
    end
    return string.format(
        '<div class="%s"><img src="%s" alt="%s"%s /></div>',
        wrapper_class,
        href,
        alt_text,
        lazy and ' loading="lazy"' or ""
    )
end

--- En-tête de section (titre serif, lien optionnel, bouton optionnel à droite)
--- @param title string|nil
--- @param href string|nil
--- @param more_html string|nil Bouton déjà rendu (`components.section_more_button`)
--- @return string
function utils.section_header_html(title, href, more_html)
    title = utils.html_escape(utils.to_str(title))
    if title == "" then return "" end
    href = utils.to_str(href)
    more_html = utils.to_str(more_html)

    local inner = string.format([[
            <h2 class="ife-section-title">%s</h2>
    ]], title)

    local header
    if href ~= "" then
        header = string.format(
            '<a href="%s" class="section-header">%s</a>',
            utils.html_escape(href),
            inner
        )
    else
        header = string.format('<div class="section-header">%s</div>', inner)
    end

    if more_html == "" then return header end
    return string.format([[
        <div class="section-header-row">
            %s
            %s
        </div>
    ]], header, more_html)
end

--- Enveloppe `section.ife-section-block > .container`, plus HTML optionnel hors conteneur
--- @param header_html string|nil
--- @param body_html string|nil
--- @param bleed_html string|nil Rendu après `.container`
--- @param extra_class string|nil Classe BEM additionnelle sur `<section>`
--- @return string
function utils.section_html(header_html, body_html, bleed_html, extra_class, id)
    local class_name = "ife-section-block"
    extra_class = utils.to_str(extra_class)
    if extra_class ~= "" then
        class_name = class_name .. " " .. extra_class
    end
    local id_attr = utils.to_str(id) ~= "" and (' id="' .. utils.html_escape(id) .. '"') or ""
    return string.format([[
        <section class="%s"%s>
            <div class="container">
                %s
                %s
            </div>
            %s
        </section>
    ]], class_name, id_attr, header_html or "", body_html or "", bleed_html or "")
end

--- Poids d'un fichier du site, lu à côté de la page : « 2 ko », « 1,2 Mo ».
--- Chaîne vide pour une URL ou un fichier introuvable.
--- @param href string Chemin relatif à la page
--- @return string
function utils.file_size(href)
    local path = utils.to_str(href)
    if path == "" or path:match("^%a+:") then return "" end
    local dir = quarto.doc.input_file:match("^(.*)/[^/]+$")
    local file = io.open(dir .. "/" .. path, "rb")
    if not file then return "" end
    local bytes = file:seek("end")
    file:close()
    if bytes < 1024 * 1024 then
        return labels.get("%d ko"):format(math.max(1, math.floor(bytes / 1024 + 0.5)))
    end
    local size = string.format("%.1f", bytes / 1024 / 1024)
    if labels.lang() == "en" then return size .. " MB" end
    return (size:gsub("%.", ",")) .. " Mo"
end

return utils
