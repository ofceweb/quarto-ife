-- Page d'article : pose la clé interne `ife-article-page` quand la page a un bloc
-- `ife-article` ou appelle le bandeau d'article, qui porte alors le titre et le `<h1>`.
-- Le modèle de page (ife/template.html) n'affiche pas le titre de Quarto, et
-- `utils.band_heading_level` ne le compte pas comme le h1 de la page.
-- Filtre lancé avant les raccourcis : ils lisent la clé dans l'en-tête.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local renames = require("components.renames")

local has_band = false

return {
    {
        Shortcode = function(sc)
            local name = renames.SHORTCODES[sc.name] or sc.name
            if name == "ife-article-band" then has_band = true end
        end
    },
    {
        Meta = function(meta)
            if has_band or meta["ife-article"] ~= nil then
                meta["ife-article-page"] = true
                return meta
            end
        end
    },
}
