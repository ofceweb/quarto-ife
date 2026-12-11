-- Icônes des composants : Bootstrap Icons et SVG du projet.
-- Planche « C3 · Icônes » du design system.

-- Chargé par un shortcode ou un filtre, qui a déjà ajouté `ife-website/` aux chemins
-- de `require` : les modules partagés y portent le nom `components.<module>`.
local utils = require("components.utils")

local icones = {}

local ICONS = {
    arrow = "bi-arrow-right",
}

local SVG_ICONS = {
    envelope = utils.IMG .. "/mail_icon.svg",
}

--- Classe Bootstrap Icons (`bi bi-…`), chaîne vide si name est vide
--- @param name string|nil Clé courte (`arrow`) ou classe (`bi-arrow-right`)
--- @return string
function icones.bi_icon(name)
    local key = utils.to_str(name)
    if key == "" then return "" end
    local class_name = ICONS[key] or key
    if not class_name:match("^bi%-") then
        class_name = "bi-" .. class_name
    end
    return string.format('<i class="bi %s" aria-hidden="true"></i>', class_name)
end

--- Icône CTA : SVG du projet, sinon Bootstrap Icons. Chaîne vide si name est vide.
--- @param name string|nil Clé courte (`arrow`, `envelope`) ou classe (`bi-arrow-right`)
--- @return string
function icones.cta_icon(name)
    local key = utils.to_str(name)
    if key == "" then return "" end
    local src = SVG_ICONS[key]
    if src then
        return string.format(
            '<img src="%s" alt="" aria-hidden="true" />',
            src
        )
    end
    return icones.bi_icon(key)
end

return icones
