-- Composants propres à une page article.
-- Planche « C7 · Composants d'article » du design system.

-- Chargé par un shortcode ou un filtre, qui a déjà ajouté `ife-website/` aux chemins
-- de `require` : les modules partagés y portent le nom `components.<module>`.
local utils = require("components.utils")
local labels = require("components.labels")
local etiquettes = require("components.badges")
local boutons = require("components.buttons")
local icones = require("components.icons")
local renames = require("components.renames")
local project = require("components.project")

local article = {}

local IMG = utils.IMG

-- Réseaux du bloc Partager, dans l'ordre de Figma. `%s` : URL de la page, puis titre.
-- Mastodon n'a pas d'adresse commune : share.js demande le serveur de l'utilisateur.
local SHARE_NETWORKS = {
    { name = "Mastodon", icon = IMG .. "/mastodon_icon.svg" },
    { name = "LinkedIn", icon = IMG .. "/linkedin_icon.svg",
      href = "https://www.linkedin.com/sharing/share-offsite/?url=%s" },
    { name = "Facebook", icon = IMG .. "/facebook_icon.svg",
      href = "https://www.facebook.com/sharer/sharer.php?u=%s" },
    { name = "Reddit", icon = IMG .. "/reddit_icon.svg",
      href = "https://www.reddit.com/submit?url=%s&title=%s" },
    { name = "X", icon = IMG .. "/twitter_icon.svg",
      href = "https://twitter.com/intent/tweet?url=%s&text=%s" },
    { name = "Bluesky", icon = IMG .. "/bluesky_icon.svg",
      href = "https://bsky.app/intent/compose?text=%s%%20%s", title_first = true },
}

-- Icône du bouton « Partage & Citation ».
local SHARE_ICON = IMG .. "/share_icon.svg"

local LICENCE_URL = "https://creativecommons.org/licenses/by/4.0/deed."

-- Croix des fenêtres : ferme la fenêtre (actions.js), le focus revient au bouton.
local function close_button()
    return '<button type="button" class="ife-modal__close" aria-label="' .. labels.get("Fermer la fenêtre") .. '">'
        .. '<i class="bi bi-x-lg" aria-hidden="true"></i></button>'
end

local function share_networks(url, title)
    local u, t = utils.url_encode(url), utils.url_encode(title)
    local items = {}
    for _, n in ipairs(SHARE_NETWORKS) do
        local inner = string.format(
            '<img src="%s" alt="" width="16" height="16" />'
                .. '<span class="visually-hidden">%s</span>',
            n.icon, labels.get("Partager sur %s (nouvelle fenêtre)"):format(n.name)
        )
        local item
        if n.href then
            local href = n.title_first and string.format(n.href, t, u)
                or string.format(n.href, u, t)
            item = string.format(
                '<a class="ife-share__network" href="%s" target="_blank" rel="noopener noreferrer">%s</a>',
                utils.html_escape(href), inner
            )
        else
            item = string.format(
                '<button type="button" class="ife-share__network" data-mastodon="%s">%s</button>',
                utils.html_escape(title .. " " .. url), inner
            )
        end
        table.insert(items, "<li>" .. item .. "</li>")
    end
    return '<ul class="ife-share__networks">' .. table.concat(items) .. "</ul>"
end

local function share_part(title, body)
    return '<div class="ife-share__part"><h3 class="ife-share__subtitle">'
        .. title .. "</h3>" .. body .. "</div>"
end

--- Barre d'informations d'un article, sous son bandeau : badge de type et source à gauche,
--- date de publication à droite. Omise si les trois sont vides.
--- @param item table Champs `type`, `source`, `region`, `date`, `updated`
--- @return string
function article.article_info(item)
    local labels = etiquettes.badge_type(utils.pick(item, "type"))
        .. etiquettes.source_badge(utils.pick(item, "source"), item.region)
    local date = etiquettes.pub_date(
        "ife-article-info__date",
        utils.raw_pick(item, "date", "published"),
        utils.raw_pick(item, "updated")
    )
    if labels == "" and date == "" then return "" end
    return '<div class="ife-article-info"><div class="ife-article-info__inner">'
        .. utils.el("div", "ife-article-info__labels", labels)
        .. date
        .. "</div></div>"
end

--- Auteurs en fin d'article : bandeau anthracite au coin coupé, avec les noms des auteurs.
--- Un texte masqué « Auteur : » ou « Auteurs : » les annonce aux lecteurs d'écran.
--- Omis sans auteur.
--- @param item table Champ `authors` (ou `author`) : noms séparés par des virgules
--- @return string
function article.article_authors(item)
    local names = etiquettes.authors_html(utils.pick(item, "authors", "author"), "")
    if names == "" then return "" end
    local label = names:find("</span>, <span", 1, true) and labels.get("Auteurs :") or labels.get("Auteur :")
    return string.format(
        '<div class="ife-article-authors"><p class="ife-article-authors__list">'
            .. '<span class="visually-hidden">%s </span>%s</p></div>',
        label,
        (names:gsub("^<p>", ""):gsub("</p>$", ""))
    )
end

--- Fenêtre « Pour citer » seule, sur le modèle de la fenêtre « Partage & Citation » d'un
--- article (même habillage, même croix, même script `article/actions.js`). Ouverte par
--- un bouton `data-modal="<id>"` (Nowcast : sous un tableau de données). Titre unique,
--- « Pour citer », comme la mention du Nowcast de l'OFCE.
--- @param citation string HTML de la référence
--- @param id string Identifiant de la fenêtre
--- @return string
function article.citation_modal(citation, id)
    quarto.doc.add_html_dependency({
        name = "ife-actions",
        version = "0.1.0",
        scripts = { "../article/actions.js" },
    })
    return '<dialog class="ife-modal ife-share" id="' .. id .. '" aria-labelledby="' .. id .. '-title">'
        .. close_button()
        .. '<h2 class="ife-share__title" id="' .. id .. '-title">' .. labels.get("Pour citer") .. '</h2>'
        .. '<p class="ife-share__citation">' .. citation .. "</p>"
        .. "</dialog>"
end

--- Bloc Partager : réseaux, citation, référence BibTeX (copier, télécharger), licence.
--- La citation et le fichier BibTeX sont fournis tels quels ; chaque partie est omise
--- si elle manque. En fenêtre (`modal`), le bloc devient un `<dialog>` avec une croix,
--- ouvert par le bouton « Partage & Citation » de la colonne d'actions.
--- @param item table Champs `title` et `citation` (Markdown inline)
--- @param url string Adresse complète de la page, partagée sur les réseaux
--- @param bib table|nil `{ href = "largier2026.bib", text = "@article{…}" }`
--- @param modal boolean|nil Vrai pour la version en fenêtre
--- @return string
function article.article_share(item, url, bib, modal)
    quarto.doc.add_html_dependency({
        name = "ife-share",
        version = "0.1.0",
        scripts = { "../article/share.js" },
    })
    local title = utils.pick(item, "title")
    local parts = { share_networks(url, title) }

    -- Écrite depuis les éléments Pandoc, pour garder l'italique du titre de revue.
    if item.citation then
        local citation = pandoc.write(
            pandoc.Pandoc({ pandoc.Plain(pandoc.Inlines(item.citation)) }),
            "html",
            { wrap_text = "none" }
        ):gsub("%s+$", "")
        table.insert(parts, share_part(labels.get("Citation"), '<p class="ife-share__citation">' .. citation .. "</p>"))
    end

    if bib then
        local hidden = labels.get(" la référence BibTeX")
        table.insert(parts, share_part("BibTeX", string.format(
            '<div class="ife-share__actions">'
                .. '<button type="button" class="ife-btn ife-btn--outline-dark" data-copy="%s">'
                .. '%s<span class="visually-hidden">%s</span></button>'
                .. '<a class="ife-btn ife-btn--outline-dark" href="%s" download>'
                .. '%s<span>%s<span class="visually-hidden">%s (BIB)</span></span></a>'
                .. "</div>"
                .. '<p class="ife-share__status" role="status"></p>',
            utils.html_escape(bib.text), labels.get("Copier"), hidden,
            utils.html_escape(bib.href),
            icones.bi_icon("bi-download"), labels.get("Télécharger"), hidden
        )))
    end

    table.insert(parts, string.format(
        '<div class="ife-links"><h3>%s</h3><ul><li><a href="%s">'
            .. '<span class="visually-hidden">%s</span>CC BY 4.0</a></li></ul></div>',
        labels.get("Réutilisation"), LICENCE_URL .. labels.lang(), labels.get("Licence Creative Commons ")
    ))

    if modal then
        return '<dialog class="ife-modal ife-share" id="ife-share-modal" aria-labelledby="ife-share-modal-title">'
            .. close_button()
            .. '<h2 class="ife-share__title" id="ife-share-modal-title">' .. labels.get("Partager") .. '</h2>'
            .. table.concat(parts)
            .. "</dialog>"
    end
    return '<section class="ife-share" aria-labelledby="ife-share-title">'
        .. '<h2 class="ife-share__title" id="ife-share-title">' .. labels.get("Partager") .. '</h2>'
        .. table.concat(parts)
        .. "</section>"
end

--- Noms des auteurs écrits dans `author`, en texte ou en liste, chaque auteur en texte
--- ou en bloc (`name`, ou `name: { given, family }`, comme le lit Quarto).
--- @param author any Valeur de `author`
--- @return string Noms séparés par des virgules
local function author_names(author)
    if author == nil then return "" end
    local list = type(author) == "table" and author[1] ~= nil and author or { author }
    local names = {}
    for _, person in ipairs(list) do
        local name = person
        if type(person) == "table" and person.name ~= nil then
            name = person.name
            if type(name) == "table" and (name.given or name.family or name.literal) then
                name = name.literal
                    or utils.to_str(person.name.given) .. " " .. utils.to_str(person.name.family)
            end
        end
        name = utils.to_str(name):gsub("^%s+", ""):gsub("%s+$", "")
        if name ~= "" then table.insert(names, name) end
    end
    return table.concat(names, ", ")
end

--- Champs d'un article, lus dans l'en-tête de la page : les clés standard de Quarto
--- (`title`, `date`, `date-modified`, `author`, `keywords`, `jel`, `image`, `lang`),
--- complétées par le bloc `ife-article` (`type`, `source`, `region`, `collection`,
--- `reading-time`, `citation`, `bibtex`, `downloads`, `annexes`). Sans bloc, l'article
--- est lu dans les seules clés de Quarto. Une page écrite avec l'ancien bloc `article`
--- est lue telle quelle, avec un avertissement.
--- @param meta table Métadonnées du document
--- @return table Champs de l'article
function article.article_item(meta)
    local block = renames.meta(meta, "ife-article")
    if type(block) ~= "table" then
        block = {}
    elseif meta["ife-article"] == nil then
        -- Ancien bloc `article` : il porte lui-même titre, auteurs et dates.
        return block
    end
    return {
        title = meta.title,
        date = meta.date,
        updated = meta["date-modified"],
        authors = author_names(meta.author),
        keywords = meta.keywords,
        jel = meta.jel,
        image = meta.image,
        lang = meta.lang,
        type = block.type,
        source = block.source,
        region = block.region,
        collection = block.collection,
        reading_time = block["reading-time"],
        citation = block.citation,
        bibtex = block.bibtex,
        downloads = block.downloads,
        annexes = block.annexes,
    }
end

--- Adresse complète de la page : `site-url` et `site-path` du site, puis le chemin de la
--- page, sans `index.html`.
--- @return string
function article.page_url()
    local site = project.website()
    local base = utils.to_str(site["site-url"] or "https://ife.eco"):gsub("/+$", "")
    local path = utils.to_str(site["site-path"]):gsub("^/+", ""):gsub("/+$", "")
    if path ~= "" and base:sub(-#path - 1) ~= "/" .. path then base = base .. "/" .. path end
    local rel = quarto.doc.input_file:sub(#quarto.project.directory + 2):gsub("%.qmd$", ".html")
    if rel == "index.html" then rel = "" else rel = rel:gsub("/index%.html$", "/") end
    return base .. "/" .. rel
end

--- Fichier BibTeX de l'article (champ `bibtex`), lu à côté de la page.
--- @param item table Champs de l'article
--- @return table|nil `{ href, text }`, ou nil sans fichier
function article.read_bib(item)
    local href = item.bibtex and pandoc.utils.stringify(item.bibtex) or ""
    if href == "" then return nil end
    local dir = quarto.doc.input_file:match("^(.*)/[^/]+$")
    local file = io.open(dir .. "/" .. href, "r")
    if not file then
        quarto.log.warning("article : fichier BibTeX introuvable : " .. href)
        return nil
    end
    local text = file:read("a")
    file:close()
    return { href = href, text = (text:gsub("%s+$", "")) }
end

--- Brouillon : l'en-tête de la page porte `draft: true` (et le numéro
--- `version: "v0"`), comme dans les formats OFCE. Ne pas citer, ne pas diffuser :
--- pas de bloc Partager, boutons Partage et Télécharger inactifs.
--- Le site doit avoir `website: draft-mode: visible`, sinon Quarto rend la page vide.
--- @param meta table Métadonnées de la page
--- @return string|nil Numéro de version ("" sans `version`), nil si la page est publiée
function article.draft_version(meta)
    if not (meta.draft == true or utils.to_str(meta.draft) == "true") then
        return nil
    end
    return utils.to_str(meta.version)
end

-- Bouton « Télécharger » : un lien direct pour un seul format ; pour plusieurs, un
-- bouton qui déplie la liste des formats juste dessous (motif « disclosure »).
local function download_html(downloads, draft)
    local links = {}
    for _, d in ipairs(downloads) do
        local href = utils.to_str(utils.raw_pick(d, "file"))
        local format = utils.to_str(utils.raw_pick(d, "format"))
        if href ~= "" and format ~= "" then
            local size = utils.file_size(href)
            table.insert(links, {
                href = utils.html_escape(href),
                label = utils.html_escape(format .. (size ~= "" and ", " .. size or "")),
            })
        end
    end
    if #links == 0 then return "" end
    local icon = icones.bi_icon("bi-download")
    local label = '<span class="ife-actions__label">' .. labels.get("Télécharger") .. "</span>"
    local object = labels.get(" l'article")
    -- Brouillon : bouton inactif, sans lien ni liste de formats.
    if draft then
        return '<li class="ife-actions__item ife-actions__item--download">'
            .. '<button type="button" class="ife-btn ife-btn--outline-dark ife-actions__btn" disabled>'
            .. icon .. label
            .. '<span class="visually-hidden">' .. object .. '</span></button></li>'
    end
    if #links == 1 then
        return string.format(
            '<li class="ife-actions__item ife-actions__item--download">'
                .. '<a class="ife-btn ife-btn--outline-dark ife-actions__btn" href="%s" download>'
                .. '%s%s<span class="visually-hidden">%s (%s)</span></a></li>',
            links[1].href, icon, label, object, links[1].label
        )
    end
    local items = {}
    for _, l in ipairs(links) do
        table.insert(items, string.format('<li><a href="%s" download>%s</a></li>', l.href, l.label))
    end
    return string.format(
        '<li class="ife-actions__item ife-actions__item--download">'
            .. '<button type="button" class="ife-btn ife-btn--outline-dark ife-actions__btn" '
            .. 'aria-expanded="false" aria-controls="ife-downloads">'
            .. '%s%s<span class="visually-hidden">%s</span>'
            .. '<i class="bi bi-chevron-down ife-actions__chevron" aria-hidden="true"></i></button>'
            .. '<ul class="ife-actions__formats" id="ife-downloads" hidden>%s</ul></li>',
        icon, label, object, table.concat(items)
    )
end

-- Fenêtre « Annexes et évènements » : une liste de liens par partie.
local function annexes_modal(annexes)
    local parts = {}
    for _, a in ipairs(annexes) do
        local items = {}
        for _, l in ipairs(a.links or {}) do
            local href = utils.to_str(utils.raw_pick(l, "url"))
            local label = utils.rich_inline(utils.raw_pick(l, "label"))
            if href ~= "" and label ~= "" then
                table.insert(items, string.format(
                    '<li><a href="%s">%s</a></li>', utils.html_escape(href), label
                ))
            end
        end
        local title = utils.html_escape(utils.pick(a, "title"))
        if #items > 0 and title ~= "" then
            table.insert(parts, '<div class="ife-links"><h3>' .. title .. "</h3><ul>"
                .. table.concat(items) .. "</ul></div>")
        end
    end
    if #parts == 0 then return "" end
    return '<dialog class="ife-modal ife-annexes" id="ife-annexes-modal" aria-labelledby="ife-annexes-modal-title">'
        .. close_button()
        .. '<h2 class="ife-annexes__title" id="ife-annexes-modal-title">' .. labels.get("Annexes et évènements") .. "</h2>"
        .. table.concat(parts)
        .. "</dialog>"
end

--- Colonne d'actions d'un article : « Partage & Citation », « Télécharger »,
--- « Annexes et évènements ». Sur ordinateur, elle suit le défilement de l'article ;
--- sur mobile, elle devient une barre fixée en bas de l'écran. Les boutons Télécharger
--- et Annexes sont omis sans données. Les deux fenêtres sont rendues à la suite.
--- @param item table Champs `downloads` ({ format, file }), `annexes` ({ title, links = { { label, url } } })
--- @param url string Adresse complète de la page
--- @param bib table|nil Fichier BibTeX (`article.read_bib`)
--- @param draft string|nil Numéro de version du brouillon (`article.draft_version`)
--- @return string
function article.article_actions(item, url, bib, draft)
    utils.add_panel_dependency()
    quarto.doc.add_html_dependency({
        name = "ife-actions",
        version = "0.1.0",
        scripts = { "../article/actions.js" },
    })
    local annexes = annexes_modal(item.annexes or {})
    -- Brouillon : message au-dessus des boutons, et
    -- « Partage & Citation » et « Télécharger » inactifs.
    local notice = ""
    local share_attrs = 'aria-haspopup="dialog" data-modal="ife-share-modal"'
    if draft then
        local version = utils.html_escape(draft)
        notice = '<p class="ife-actions__draft">' .. labels.get("Brouillon")
            .. (version ~= "" and (" (" .. version .. ")") or "")
            .. "&middot;" .. labels.get("ne pas citer") .. "&middot;" .. labels.get("ne pas diffuser") .. "</p>"
        share_attrs = "disabled"
    end
    local buttons = {
        '<li class="ife-actions__item ife-actions__item--share">'
            .. '<button type="button" class="ife-btn ife-btn--solid-dark ife-actions__btn" '
            .. share_attrs .. '>'
            .. '<img class="ife-actions__icon" src="' .. SHARE_ICON .. '" alt="" width="16" height="16" />'
            .. '<span class="ife-actions__label">' .. labels.get("Partage &amp; Citation") .. '</span></button></li>',
        download_html(item.downloads or {}, draft ~= nil),
    }
    if annexes ~= "" then
        table.insert(buttons, '<li class="ife-actions__item ife-actions__item--annexes">'
            .. '<button type="button" class="ife-btn ife-btn--outline-dark ife-actions__btn" '
            .. 'aria-haspopup="dialog" data-modal="ife-annexes-modal">'
            .. labels.get("Annexes et évènements") .. "</button></li>")
    end
    return '<nav class="ife-actions" aria-label="' .. labels.get("Actions de l'article") .. '">' .. notice
        .. '<ul class="ife-actions__list">'
        .. table.concat(buttons)
        .. "</ul></nav>"
        -- Fenêtre Partager : inutile quand son bouton est inactif.
        .. (draft and "" or article.article_share(item, url, bib, true))
        .. annexes
end

--- Boutons « Rubrique précédente » et « Rubrique suivante » d'un sous-site, sous le
--- contenu, avec le titre de la rubrique écrit dessous. Pour les lecteurs d'écran, ce
--- titre est dans le nom du bouton (« Rubrique suivante : Finances publiques », RGAA 6.1)
--- et le texte affiché dessous est masqué, pour ne pas être lu deux fois (même principe
--- que le format sous le bouton « Données » d'un graphique). Chaque bouton est omis sans
--- URL ; le bloc entier, sans aucun des deux.
--- @param prev table|nil `{ title, url }`
--- @param next table|nil `{ title, url }`
--- @return string
function article.article_rubriques(prev, next)
    local function button(item, label, icon, modifier)
        if type(item) ~= "table" then return "" end
        local url = utils.to_str(item.url)
        if url == "" then return "" end
        local title = utils.to_str(item.title)
        return '<div class="ife-rubriques__item ife-rubriques__item--' .. modifier .. '">'
            .. boutons.cta_button(label, url, "solid-dark", icon, nil,
                title ~= "" and (" : " .. title) or nil)
            .. (title ~= "" and ('<p class="ife-rubriques__title" aria-hidden="true">'
                .. utils.html_escape(title) .. "</p>") or "")
            .. "</div>"
    end
    local html = button(prev, "Rubrique précédente", "bi-arrow-left", "prev")
        .. button(next, "Rubrique suivante", "bi-arrow-right", "next")
    if html == "" then return "" end
    return '<nav class="ife-rubriques" aria-label="Rubriques">' .. html .. "</nav>"
end

--- Sommaire : titre « Sommaire » et liste de liens vers les titres de la page.
--- Ordinateur : liste dans la colonne. Mobile : bande « ☰ Sommaire » qui ouvre la même
--- liste en fenêtre plein écran (`article/toc.js`, styles `article/_toc.scss`).
--- Sert à l'article (filtre `article/toc.lua`) et au listing en sections
--- (`listing.listing_toc`). Le script est à charger par l'appelant.
--- @param entries table `{ { id = "ancre", html = "Titre" } }`, HTML inline déjà échappé
--- @return string
function article.toc_html(entries)
    local items = {}
    -- La liste sert deux fois : dans la colonne (ordinateur) et dans la fenêtre (mobile).
    for _, e in ipairs(entries) do
        table.insert(items, string.format(
            '<li><a href="#%s">%s</a></li>',
            utils.html_escape(e.id), e.html
        ))
    end
    local title = labels.get("Sommaire")
    local list = '<ul class="ife-toc__list">' .. table.concat(items) .. "</ul>"
    return '<nav class="ife-toc" id="ife-toc" aria-label="' .. title .. '">'
        .. '<p class="ife-toc__title" aria-hidden="true">' .. title .. '</p>'
        .. '<button type="button" class="ife-toc__toggle" aria-haspopup="dialog" aria-controls="ife-toc-dialog">'
        .. '<i class="bi bi-list" aria-hidden="true"></i><span>' .. title .. '</span></button>'
        .. list
        -- Mobile : fenêtre plein écran, comme le menu du header, croix à droite.
        .. '<dialog class="ife-toc__dialog" id="ife-toc-dialog" aria-labelledby="ife-toc-dialog-title">'
        .. '<div class="ife-toc__dialog-head">'
        .. '<p class="ife-toc__dialog-title" id="ife-toc-dialog-title">' .. title .. '</p>'
        .. '<button type="button" class="ife-nav-toggle ife-toc__close" aria-label="' .. labels.get("Fermer le sommaire") .. '">'
        .. '<i class="bi bi-x-lg" aria-hidden="true"></i></button>'
        .. "</div>"
        .. list
        .. "</dialog>"
        .. "</nav>"
end


-- ------ Boîte : résumé, ancien exergue --------------------------------------

--- Boîte grise bordée, coin coupé (style `ife/sass/composants/article/_box.scss`).
--- Même structure que les encadrés et les notes que construit le filtre du format
--- (`ife/callouts.lua`), qui donne aussi un identifiant au corps de chaque boîte et
--- ajoute le script de repli `box.js` à la page.
--- @param kind string|nil Variante (`abstract`), ou nil pour l'ancien `.exergue`
--- @param title any Titre : bloc `Header` ou `RawBlock`, ou nil sans titre
--- @param content any Blocs du texte
--- @param collapsible boolean Repliée au-delà de deux lignes, avec « Lire la suite »
--- @return pandoc.Div
function article.box(kind, title, content, collapsible)
    local classes = { "ife-box" }
    if kind then table.insert(classes, "ife-box--" .. kind) end
    if collapsible then table.insert(classes, "ife-box--collapsible") end
    local box = {}
    if title then table.insert(box, title) end
    table.insert(box, pandoc.Div(content, pandoc.Attr("", { "ife-box__body" })))
    return pandoc.Div(
        { pandoc.Div(box, pandoc.Attr("", { "ife-box__box" })) },
        pandoc.Attr("", classes)
    )
end

return article
