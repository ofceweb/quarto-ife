-- Numéros et renvois des graphiques, tableaux, encadrés… d'une page anglaise.
--
-- Le format les nomme en français (`crossref` de _extension.yml), et Quarto n'a pas de
-- réglage par langue pour ces mots. Sur une page anglaise, le filtre remplace les mots du
-- format par les suivants. Un mot écrit par la page ou le projet reste.
-- `at: pre-ast` : Quarto lit ces réglages avant de numéroter.

local EN = {
    ["fig-prefix"] = { "graphique", "figure" },
    ["tbl-prefix"] = { "tableau", "table" },
    ["eq-prefix"] = { "équation", "equation" },
    ["tip-prefix"] = { "encadré", "box" },
    ["fig-title"] = { "Graphique", "Figure" },
    ["tbl-title"] = { "Tableau", "Table" },
    ["tip-title"] = { "Encadré", "Box" },
    ["lof-title"] = { "Graphiques", "Figures" },
    ["lot-title"] = { "Tableaux", "Tables" },
}

function Meta(meta)
    if not meta.lang or not pandoc.utils.stringify(meta.lang):lower():match("^en%f[%A]") then return nil end
    if type(meta.crossref) ~= "table" then return nil end
    for key, words in pairs(EN) do
        local value = meta.crossref[key]
        if value and pandoc.utils.stringify(value) == words[1] then
            meta.crossref[key] = value:walk({ Str = function(s) s.text = words[2]; return s end })
        end
    end
    -- Un `crossref` écrit dans la page efface celui du format. Quarto nomme alors seul les
    -- graphiques et les tableaux en anglais, mais pas les encadrés.
    for _, key in ipairs({ "tip-prefix", "tip-title" }) do
        if not meta.crossref[key] then meta.crossref[key] = pandoc.Inlines(EN[key][2]) end
    end
    return meta
end
