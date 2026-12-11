-- Anciens noms des classes que les pages écrivent : `::: {.champ-libre}`
-- devient `::: {.ife-free-text}`, avec un avertissement, avant les autres filtres.
-- La table des anciens noms est dans components/renames.lua. À supprimer avec elle.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path(".") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local renames = require("components.renames")

return {
    Div = function(div)
        local changed = false
        for i, class in ipairs(div.classes) do
            local new = renames.CLASSES[class]
            if new then
                renames.warn("." .. class, "." .. new)
                div.classes[i] = new
                changed = true
            end
        end
        if changed then return div end
    end
}
