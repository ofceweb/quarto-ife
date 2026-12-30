-- Libellés des composants dans la langue de la page (`lang`).
-- Un composant écrit son libellé en français, dans `labels.get("…")` : une page française
-- l'affiche tel quel, une page anglaise affiche sa traduction ci-dessous. Une traduction
-- absente laisse le français, avec un avertissement au rendu.
-- Les composants de l'accueil, des sous-sites et des personnes, qui n'ont pas de page
-- anglaise, écrivent leurs libellés sans passer par ici.
-- Les scripts choisissent leurs libellés d'après la langue de `<html>`.
-- La langue n'est pas connue quand Quarto charge un module : `labels.get` et `labels.lang`
-- s'appellent dans une fonction, jamais dans une constante de module.

local labels = {}

local EN = {
    -- Commun
    [" : "] = ": ",
    [" (nouvelle fenêtre)"] = " (new window)",
    [" (PDF, nouvelle fenêtre)"] = " (PDF, new window)",
    ["Voir tout"] = "See all",
    ["Télécharger"] = "Download",
    ["%d ko"] = "%d kB",
    -- Étiquettes
    ["Publication externe"] = "External publication",
    ["Publication en anglais"] = "Publication in English",
    ["Publication en français"] = "Publication in French",
    ["%s min de lecture"] = "%s min read",
    ["Publié le %s"] = "Published on %s",
    ['<abbr title="Mise à jour">Màj</abbr> :'] = "Updated:",
    -- Article
    ["Par"] = "By",
    ["Auteur :"] = "Author:",
    ["Auteurs :"] = "Authors:",
    ["Partager"] = "Share",
    ["Partager sur %s (nouvelle fenêtre)"] = "Share on %s (new window)",
    ["Citation"] = "Citation",
    ["Pour citer"] = "How to cite",
    ["Copier"] = "Copy",
    [" la référence BibTeX"] = " the BibTeX reference",
    ["Réutilisation"] = "Reuse",
    ["Licence Creative Commons "] = "Creative Commons licence ",
    ["Fermer la fenêtre"] = "Close the window",
    ["Partage &amp; Citation"] = "Share &amp; Cite",
    [" l'article"] = " the article",
    ["Annexes et évènements"] = "Appendices and events",
    ["Brouillon"] = "Draft",
    ["ne pas citer"] = "do not cite",
    ["ne pas diffuser"] = "do not circulate",
    ["Actions de l'article"] = "Article actions",
    ["Sommaire"] = "Contents",
    ["Fermer le sommaire"] = "Close the contents",
    ["Données"] = "Data",
    [" du graphique %d"] = " for figure %d",
    [" du tableau %d"] = " for table %d",
    ["Du même auteur"] = "By the same author",
    ["Tous les articles de cet auteur"] = "All articles by this author",
    ["Articles similaires"] = "Related articles",
    ["En voir plus"] = "See more",
    -- Liens d'évitement d'un article
    ["Aller au contenu de l'article"] = "Skip to the article",
    ["Aller au sommaire"] = "Skip to the contents",
    ["Aller au partage et au téléchargement"] = "Skip to sharing and download",
    ["Aller à « Du même auteur »"] = "Skip to “By the same author”",
    ["Aller aux articles similaires"] = "Skip to related articles",
    -- Liste
    ["Lire cet article"] = "Read this article",
    ["Publications"] = "Publications",
    ["Filtres"] = "Filters",
    ["Fermer les filtres"] = "Close the filters",
    ["Filtrer"] = "Filter",
    ["Réinitialiser"] = "Reset",
    [" les filtres"] = " the filters",
    ["Du"] = "From",
    ["Au"] = "To",
    ["tous"] = "all",
    ["Affichage des résultats"] = "Results display",
    ["Vision carte"] = "Card view",
    ["Vision liste"] = "List view",
    ["Voir les publications"] = "Skip to the publications",
    ["Voir les autres résultats"] = "Skip to the other results",
    ["Autres résultats"] = "Other results",
    ["Rechercher"] = "Search",
    ["Rechercher dans les publications"] = "Search the publications",
    ["Lancer la recherche"] = "Run the search",
    ["Suggestions"] = "Suggestions",
    ["Page précédente"] = "Previous page",
    ["Page suivante"] = "Next page",
    ["Pagination des résultats"] = "Results pagination",
    ["Toutes nos publications"] = "All our publications",
}

--- Langue de la page : `en` pour toute variante de l'anglais, `fr` sinon.
--- @return string
function labels.lang()
    local lang = pandoc.utils.stringify(quarto.metadata.get("lang") or "fr"):lower()
    return lang:match("^en%f[%A]") and "en" or "fr"
end

--- @param text string Libellé français
--- @return string Libellé dans la langue de la page
function labels.get(text)
    if labels.lang() == "fr" then return text end
    if not EN[text] then
        quarto.log.warning("Libellé sans traduction anglaise : « " .. text .. " » (components/labels.lua)")
        return text
    end
    return EN[text]
end

return labels
