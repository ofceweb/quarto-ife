-- Résumé d'un article : le texte de la clé `abstract` de l'en-tête, dans la boîte
-- commune (`ife-box--abstract`). Le texte s'écrit une seule fois, dans l'en-tête,
-- et s'affiche là où la page écrit le shortcode :
--
--   {{< ife-article-abstract title="Résumé" >}}
--
-- `title` (facultatif) : titre de section de niveau 2, hors du sommaire (classe
--   `unlisted`) et sans l'icône de lien de Quarto (classe `no-anchor`). Sans `title`, la
--   boîte n'a pas de titre.
-- `collapse="false"` : boîte ouverte, sans bouton. Sinon, une boîte plus haute que deux
--   lignes est repliée, avec « Lire la suite » (script `box.js` du format).
-- Sans `abstract`, rien n'est rendu, sans avertissement.
-- Réservé aux articles : sur une page qui affiche le bloc de titre de Quarto, Quarto
-- affiche déjà `abstract`, et le résumé apparaîtrait deux fois.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

--- Texte de `abstract` en blocs Pandoc, ou nil s'il est vide.
local function abstract_blocks(value)
    if value == nil or pandoc.utils.stringify(value) == "" then return nil end
    if pandoc.utils.type(value) == "Blocks" then return value end
    if pandoc.utils.type(value) == "Inlines" then return pandoc.Blocks({ pandoc.Para(value) }) end
    return pandoc.read(pandoc.utils.stringify(value), "markdown").blocks
end

return renames.shortcodes({
    ["ife-article-abstract"] = function(args, kwargs, meta)
        local content = abstract_blocks(meta.abstract)
        if not content then return pandoc.Blocks({}) end
        local title = utils.to_str(kwargs.title)
        local header = nil
        if title ~= "" then
            header = pandoc.Header(2, pandoc.Inlines(title), pandoc.Attr("", { "ife-box__title", "unlisted", "no-anchor" }))
        end
        return components.box("abstract", header, content, utils.to_str(kwargs.collapse) ~= "false")
    end
})
