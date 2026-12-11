-- Liste de liens : titre, puis liens précédés d'une icône, le long d'un filet.
-- Filtre : transforme un bloc Markdown `.ife-links` en composant.
--
--   ::: {.ife-links}
--   ## Base de données
--
--   - [BibTeX (avec résumé)](https://…)
--   - [RIS (avec résumé)](https://…)
--   :::
--
-- Le titre reste un vrai titre (`##`), la liste une vraie liste.
-- La bibliographie générée par Quarto (`::: {#refs}` dans le bloc) prend le même style.
-- Les liens vers un autre site ou un fichier s'ouvrent dans un nouvel onglet,
-- comme partout sur le site (ife/html/nouvel-onglet.html).

return {
    Div = function(div)
        if not div.classes:includes("ife-links") then return nil end
        div.classes = pandoc.List({ "ife-links" })
        return div
    end
}
