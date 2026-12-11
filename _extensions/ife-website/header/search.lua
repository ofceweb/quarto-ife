-- Champ de recherche du header (gabarit `html/ife-search.html`, extension ife) :
-- charge, sur chaque page, le script des suggestions pendant la saisie.
-- L'index des contenus proposés se déclare dans `menu.yml` de l'extension ife (`ife-search-index`),
-- quand le champ revient dans l'en-tête.

return {
    {
        Pandoc = function(doc)
            if quarto.doc.is_format("html") then
                quarto.doc.add_html_dependency({
                    name = "ife-recherche",
                    version = "0.1.0",
                    scripts = { "../components/suggestions.js", "search.js" },
                })
            end
            return doc
        end
    }
}
