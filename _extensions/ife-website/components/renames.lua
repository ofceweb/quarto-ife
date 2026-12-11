-- Anciens noms du contrat des composants.
--
-- Les shortcodes, leurs arguments, les clés de l'en-tête YAML, les réglages écrits sous
-- `extensions: ife-website:`, les classes et les attributs des blocs ont reçu des noms
-- anglais préfixés par `ife-` (README, « Noms des composants »). Pendant une version,
-- un ancien nom donne encore le même résultat, et le rendu affiche un avertissement qui
-- nomme la page, l'ancien nom et le nouveau. Ce fichier est le seul à connaître les
-- anciens noms.
--
-- Retirer les anciens noms : supprimer ce fichier, le filtre
-- `old-classes.lua` (et sa ligne dans `_extension.yml`), puis les appels
-- (`renames.` dans `ife-website/`).

local renames = {}

-- ------ Tables des anciens noms ---------------------------------------------

--- Shortcodes : ancien nom → nouveau nom.
renames.SHORTCODES = {
    bandeauinformatif = "ife-band-info",
    bandeauspecial = "ife-band-special",
    bandeaupublication = "ife-band-publication",
    bandeaupresentation = "ife-band-presentation",
    ecograph = "ife-band-ecograph",
    bandeauexplorer = "ife-band-explorer",
    bandeaulisting = "ife-band-listing",
    bandeausoussite = "ife-band-subsite",
    bandeaurubrique = "ife-band-section",
    bandeaupersonne = "ife-band-person",
    menusoussite = "ife-subsite-menu",
    indicateurs = "ife-subsite-indicators",
    actionsdonnees = "ife-subsite-data-actions",
    rubriques = "ife-subsite-pager",
    filtreslisting = "ife-listing-filters",
    entetelisting = "ife-listing-header",
    resultatslisting = "ife-listing-results",
    pagination = "ife-listing-pagination",
    autresresultats = "ife-listing-others",
    sectionslisting = "ife-listing-sections",
    sommairelisting = "ife-listing-toc",
    alaune = "ife-home-featured",
    actualite = "ife-home-news",
    publications = "ife-home-publications",
    outils = "ife-home-tools",
    basesdedonnees = "ife-home-databases",
    bandeauarticle = "ife-article-band",
    infosarticle = "ife-article-info",
    auteursarticle = "ife-article-authors",
    partagerarticle = "ife-article-share",
    actionsarticle = "ife-article-actions",
    dumemeauteur = "ife-article-same-author",
    articlessimilaires = "ife-article-related",
    publicationspersonne = "ife-person-publications",
}

--- Arguments des shortcodes : ancien nom → nouveau nom.
renames.ARGS = {
    titre = "title",
    fixe = "fixed",
    bouton = "button",
    categorie = "category",
    masquer = "hide-title",
    toutes = "all-url",
    passer = "skip-label",
    par = "group-by",
    paginer = "paginate",
    donnees = "data",
    sujet = "subject",
}

--- Clés de premier niveau de l'en-tête YAML : ancien nom → nouveau nom.
renames.KEYS = {
    article = "ife-article",
    personne = "ife-person",
    soussite = "ife-subsite",
    rubrique = "ife-section",
    rubriques = "ife-subsite-pager",
    indicateurs = "ife-subsite-indicators",
    menusoussite = "ife-subsite-menu",
}

--- Sous-clés renommées, par bloc (nouveau nom de la clé de premier niveau, ou
--- `config` pour les réglages écrits sous `extensions: ife-website:`).
renames.SUBKEYS = {
    ["ife-subsite"] = {
        titre = "title",
        auteur = "author",
        auteur_url = "author-url",
        categorie = "category",
        titre_carte = "card-title",
        resume = "summary",
    },
    ["ife-section"] = { titre = "title", chapeau = "lead", reading_time = "reading-time" },
    ["ife-subsite-indicators"] = {
        titre = "title",
        valeur = "value",
        icone = "icon",
        couleur = "color",
        texte = "text",
    },
    ["ife-subsite-pager"] = { precedente = "previous", suivante = "next" },
    ["ife-subsite-pager-link"] = { titre = "title" },
    ["ife-article"] = { reading_time = "reading-time" },
    config = {
        more_url = "more-url",
        more_label = "more-label",
        intro_title = "intro-title",
        intro_text = "intro-text",
    },
}

--- Valeurs d'arguments : ancien nom → nouveau nom.
renames.VALUES = {
    ["group-by"] = { lettre = "letter" },
}

--- Classes que les pages écrivent : ancien nom → nouveau nom (filtre old-classes.lua).
renames.CLASSES = {
    ["champ-libre"] = "ife-free-text",
    liens = "ife-links",
    ["personne-body"] = "ife-person-body",
    ["qui-sommes-nous-body"] = "ife-about-body",
}

--- Attributs des figures : ancien nom → nouveau nom. L'ancien bloc `.exergue`, remplacé
--- par le résumé et l'encadré, lit lui-même ses attributs (article/exergue.lua).
renames.ATTRS = {
    donnees = "data",
}

-- ------ Avertissement -------------------------------------------------------

local warned = {}

--- Page en cours, relative au projet quand c'est possible.
local function current_page()
    local file = quarto.doc.input_file or ""
    local dir = quarto.project and quarto.project.directory
    if dir and file:sub(1, #dir + 1) == dir .. "/" then
        return file:sub(#dir + 2)
    end
    return file
end

--- Avertit une fois par page et par ancien nom, en proposant ce qui le remplace.
--- @param old string Ancien nom, tel que la page l'écrit
--- @param replacement string Ce qui le remplace, noms entre guillemets « »
function renames.warn_replaced(old, replacement)
    local page = current_page()
    local key = page .. "\0" .. old
    if warned[key] then return end
    warned[key] = true
    quarto.log.warning(string.format(
        "%s : « %s » est un ancien nom, utilisez %s. "
            .. "Les anciens noms seront retirés dans une prochaine version.",
        page, old, replacement))
end

--- Avertit une fois par page et par ancien nom.
--- @param old string Ancien nom, tel que la page l'écrit
--- @param new string Nouveau nom
function renames.warn(old, new)
    renames.warn_replaced(old, "« " .. new .. " »")
end

local function is_empty(value)
    return value == nil or pandoc.utils.stringify(value) == ""
end

-- ------ Lecture avec les anciens noms ---------------------------------------

--- Ajoute à une table de shortcodes l'ancien nom de chacun, qui avertit puis appelle
--- le même gestionnaire.
--- @param handlers table `{ ["ife-…"] = function(args, kwargs, meta) … end }`
--- @return table La même table, complétée
function renames.shortcodes(handlers)
    local aliases = {}
    for old, new in pairs(renames.SHORTCODES) do
        local handler = handlers[new]
        if handler then
            aliases[old] = function(...)
                renames.warn(old, new)
                return handler(...)
            end
        end
    end
    for old, fn in pairs(aliases) do handlers[old] = fn end
    return handlers
end

--- Valeur d'un argument de shortcode, par son nouveau nom, sinon par son ancien nom.
--- @param kwargs table Arguments nommés du shortcode
--- @param new string Nouveau nom
--- @return any Valeur, ou nil
function renames.arg(kwargs, new)
    local value = kwargs[new]
    if not is_empty(value) then return value end
    for old, name in pairs(renames.ARGS) do
        if name == new and not is_empty(kwargs[old]) then
            renames.warn(old, new)
            return kwargs[old]
        end
    end
    return nil
end

--- Valeur d'un argument, sous son nouveau nom quand la page écrit l'ancien.
--- @param arg string Nouveau nom de l'argument (`group-by`)
--- @param value any Valeur lue
--- @return string Valeur, chaîne vide sans valeur
function renames.value(arg, value)
    local text = pandoc.utils.stringify(value or "")
    local new = (renames.VALUES[arg] or {})[text]
    if new then
        renames.warn(arg .. '="' .. text .. '"', arg .. '="' .. new .. '"')
        return new
    end
    return text
end

--- Recopie sous leur nouveau nom les sous-clés écrites avec l'ancien, dans un bloc ou
--- dans chaque élément d'une liste. La nouvelle forme l'emporte quand les deux sont là.
--- @param block any Bloc lu dans l'en-tête ou la configuration
--- @param context string Clé de `renames.SUBKEYS`
--- @return any Le même bloc
function renames.subkeys(block, context)
    local map = renames.SUBKEYS[context]
    if not map or type(block) ~= "table" then return block end
    if block[1] ~= nil then
        for _, item in ipairs(block) do renames.subkeys(item, context) end
        return block
    end
    for old, new in pairs(map) do
        if block[old] ~= nil then
            renames.warn(old, new)
            if block[new] == nil then block[new] = block[old] end
        end
    end
    return block
end

--- Bloc de l'en-tête YAML, par son nouveau nom, sinon par son ancien nom, avec ses
--- sous-clés sous leur nouveau nom.
--- @param meta table Métadonnées du document
--- @param new string Nouveau nom de la clé (`ife-subsite`…)
--- @return any Bloc, ou nil
function renames.meta(meta, new)
    local block = meta[new]
    for old, name in pairs(renames.KEYS) do
        if name == new and meta[old] ~= nil then
            renames.warn(old, new)
            if block == nil then block = meta[old] end
        end
    end
    return renames.subkeys(block, new)
end

--- Réglages d'un shortcode sous `extensions: ife-website:`, par le nouveau nom du
--- shortcode, sinon par son ancien nom.
--- @param meta table Métadonnées du document
--- @param new string Nouveau nom du shortcode
--- @return any Réglages, ou nil
function renames.config(meta, new)
    local data = meta["extensions.ife-website." .. new]
    for old, name in pairs(renames.SHORTCODES) do
        if name == new and meta["extensions.ife-website." .. old] ~= nil then
            renames.warn("extensions: ife-website: " .. old, "extensions: ife-website: " .. new)
            if data == nil then data = meta["extensions.ife-website." .. old] end
        end
    end
    return renames.subkeys(data, "config")
end

--- Valeur d'un attribut de bloc ou de figure, par son nouveau nom, sinon par l'ancien.
--- @param attributes table Attributs Pandoc
--- @param new string Nouveau nom
--- @return any Valeur, ou nil
function renames.attr(attributes, new)
    local value = attributes[new]
    if not is_empty(value) then return value end
    for old, name in pairs(renames.ATTRS) do
        if name == new and not is_empty(attributes[old]) then
            renames.warn(old, new)
            return attributes[old]
        end
    end
    return nil
end

return renames
