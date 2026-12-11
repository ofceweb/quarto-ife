-- Liens d'évitement d'une page article : ils sautent un bloc au clavier (WCAG 2.4.1,
-- RGAA 12.7). Masqués hors focus, style et comportement communs (`layout/_skip-link.scss`,
-- `html/liens-evitement.html`). Un lien n'existe que si sa destination existe.
--   Bandeau, avant les auteurs : « Aller au sommaire », ou sans sommaire « Aller au
--     contenu de l'article » (lien posé par `bandeaux.article_band`).
--   Colonne de gauche, avant le sommaire : « Aller au contenu de l'article ».
--   Début du contenu : « Aller au partage et au téléchargement », vers la colonne
--     d'actions (id `ife-article-end`).
--   Colonne de droite, avant les actions : « Aller à « Du même auteur » », ou sans cette
--     section « Aller aux articles similaires ».
--   Avant « Du même auteur » : « Aller aux articles similaires ».
--   Avant le menu d'un sous-site (sur ordinateur) : « Aller au sommaire », ou sans
--     sommaire « Aller au contenu de l'article ».
-- Le contenu de l'article est la colonne `.ife-article__main` (id `ife-article-content`) ;
-- sur une page de contenu de sous-site (Nowcast), le bloc `.ife-subsite__main`.
-- « Aller au sommaire » mène à la colonne de gauche (id `ife-article-start`) : le Tab
-- suivant arrive sur « Aller au contenu de l'article », puis sur le sommaire.
-- Filtre placé après les raccourcis et `article/toc.lua` (sommaire, id `ife-toc`).

local CONTENT_ID = "ife-article-content"
local BAND_LINK = '<a class="ife-skip-inline" href="#' .. CONTENT_ID .. '">Aller au contenu de l\'article</a>'

local function skip_link(id, label)
    return pandoc.RawBlock("html", '<a class="ife-skip-inline" href="#' .. id .. '">' .. label .. "</a>")
end

-- Vrai si un bloc HTML de la page contient ce texte.
local function has_raw(blocks, text)
    local found = false
    blocks:walk({
        RawBlock = function(raw)
            if raw.text:find(text, 1, true) then found = true end
        end
    })
    return found
end

return {
    Pandoc = function(doc)
        local main_found, is_article = false, false
        doc.blocks:walk({
            Div = function(div)
                if div.classes:includes("ife-article__main") then is_article = true end
                if is_article or div.classes:includes("ife-subsite__main") then main_found = true end
            end
        })
        if not main_found then return nil end

        local has_toc = has_raw(doc.blocks, 'id="ife-toc"')
        local has_author = has_raw(doc.blocks, 'id="du-meme-auteur"')
        local has_similar = has_raw(doc.blocks, 'id="articles-similaires"')
        local has_actions = has_raw(doc.blocks, 'class="ife-actions"')

        doc.blocks = doc.blocks:walk({
            RawBlock = function(raw)
                -- Bandeau : vers le sommaire quand il existe.
                if has_toc and raw.text:find(BAND_LINK, 1, true) then
                    raw.text = raw.text:gsub(
                        BAND_LINK:gsub("%p", "%%%0"),
                        '<a class="ife-skip-inline" href="#ife-article-start">Aller au sommaire</a>'
                    )
                    return raw
                end
                -- Avant le menu du sous-site : il le saute. Sur mobile, le menu tient en un
                -- bouton : le lien est masqué (`_subsite-nav.scss`).
                if raw.text:find('<nav class="ife-subsite-nav"', 1, true) then
                    local skip = has_toc
                        and '<a class="ife-skip-inline ife-subsite-nav__skip" href="#ife-article-start">Aller au sommaire</a>'
                        or '<a class="ife-skip-inline ife-subsite-nav__skip" href="#' .. CONTENT_ID .. '">'
                            .. (is_article and "Aller au contenu de l'article" or "Aller au contenu de la page") .. "</a>"
                    return pandoc.Blocks({ pandoc.RawBlock("html", skip), raw })
                end
                -- Avant « Du même auteur » : vers les articles similaires.
                if has_similar and raw.text:find('id="du-meme-auteur"', 1, true) then
                    return pandoc.Blocks({ skip_link("articles-similaires", "Aller aux articles similaires"), raw })
                end
            end,
            Div = function(div)
                if div.classes:includes("ife-subsite__main") then
                    if div.identifier == "" then div.identifier = CONTENT_ID end
                    return div
                end
                if div.classes:includes("ife-article__main") then
                    if div.identifier == "" then div.identifier = CONTENT_ID end
                    if has_actions then
                        div.content:insert(1, skip_link("ife-article-end", "Aller au partage et au téléchargement"))
                    end
                    return div
                end
                if div.classes:includes("ife-article__start") and has_toc then
                    if div.identifier == "" then div.identifier = "ife-article-start" end
                    div.content:insert(1, skip_link(CONTENT_ID, "Aller au contenu de l'article"))
                    return div
                end
                if div.classes:includes("ife-article__end") then
                    if has_actions and div.identifier == "" then div.identifier = "ife-article-end" end
                    if has_author then
                        div.content:insert(1, skip_link("du-meme-auteur", "Aller à « Du même auteur »"))
                    elseif has_similar then
                        div.content:insert(1, skip_link("articles-similaires", "Aller aux articles similaires"))
                    end
                    return div
                end
            end
        })
        return doc
    end
}
