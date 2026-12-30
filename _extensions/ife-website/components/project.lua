-- Réglages `website` du projet, lus dans `_quarto.yml` : Quarto ne les met pas dans les
-- métadonnées du document. Le fichier que nomme `QUARTO_EXECUTE_INFO` les donne aussi, mais
-- il manque quand Quarto reprend les résultats de `_freeze` au lieu d'exécuter le code.

local project = {}

local website = nil

--- @return table Réglages `website` de `_quarto.yml` (vide sans projet ou sans cette clé)
function project.website()
    if website then return website end
    website = {}
    local file = io.open((quarto.project.directory or ".") .. "/_quarto.yml", "r")
    if file then
        -- Un bloc YAML qui commence par une ligne vide ou par `---` serait lu comme du texte.
        local text = file:read("a"):gsub("^[%s-]+", "")
        file:close()
        website = pandoc.read("---\n" .. text .. "\n---\n", "markdown").meta.website or {}
    end
    return website
end

return project
