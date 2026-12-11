-- Notes d'un article : charge note.js quand la page contient au moins une note.
-- Les notes s'écrivent avec la syntaxe Markdown de Quarto :
--   Le texte de l'article[^1].
--   [^1]: Le contenu de la note.
-- Quarto les liste en fin de document. note.js remplace chaque appel par un bouton
-- qui ouvre la note dans une fenêtre modale. Sans script, la liste en fin de document reste.
-- La page doit régler `reference-location: document` et `footnotes-hover: false`.

local has_note = false

return {
    Note = function()
        has_note = true
    end,
    Pandoc = function()
        if has_note then
            quarto.doc.add_html_dependency({
                name = "ife-note",
                version = "0.1.0",
                scripts = { "note.js" },
            })
        end
    end
}
