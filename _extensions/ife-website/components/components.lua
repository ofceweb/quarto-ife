-- Point d'entrée des composants partagés (ife-website).
--
-- Les shortcodes de blocs chargent ce fichier et appellent `components.<fonction>`.
-- Les fonctions sont rangées par catégorie, comme les planches du design system :
--   icons.lua       C3 · Icônes
--   buttons.lua     C1 · Boutons et liens
--   badges.lua      C2 · Étiquettes et métadonnées
--   bands.lua       C5 · Bandeaux
--   cards.lua       C6 · Blocs et cartes
--   article.lua     C7 · Composants d'article
--   filters.lua     Formulaires : filtres des listings
--   listing.lua     Résultats des listings : en-tête et pagination
--   subsite.lua     Sous-sites (Prévision, Nowcast) : indicateurs
-- L'échappement, les dates et la lecture des JSON passent par `utils.lua`.

-- Chargé par un shortcode ou un filtre, qui a déjà ajouté `ife-website/` aux chemins
-- de `require` : les modules partagés y portent le nom `components.<module>`.
local components = {}

for _, name in ipairs({ "icons", "buttons", "badges", "bands", "cards", "article", "filters", "listing", "subsite" }) do
    local category = require("components." .. name)
    for key, fn in pairs(category) do
        components[key] = fn
    end
end

return components
