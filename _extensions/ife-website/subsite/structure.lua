-- Repères d'une page de sous-site (Prévision, Nowcast), pour savoir où l'on est,
-- à l'écran comme au lecteur d'écran. La rubrique en cours et sa partie viennent du menu
-- secondaire (`ife-subsite-menu`, `components.current_section`).
--   Titre de l'onglet : « Construction – Données – Nowcast » (RGAA 8.6). La partie y est
--     omise quand elle porte le nom du sous-site ou de la rubrique.
--   Fil d'Ariane (« Données › Construction ») au-dessus du titre du contenu
--     (`components.breadcrumb`). Quand la rubrique porte le nom de ce titre, il est
--     remplacé par la seule partie, en étiquette, sur mobile seulement. Dans le bandeau de rubrique, il est posé par
--     `ife-band-section` ; sinon, avant le premier titre de `.ife-subsite__main`.
--   Titres du texte d'une page article de sous-site : un niveau plus bas que dans un
--     article (h3 pour une partie), sous le titre du contenu (h2) (RGAA 9.1). Chacun
--     garde l'apparence de son rôle dans un article : partie, sous-partie,
--     sous-sous-partie (`composants/soussite/_headings.scss`). Au-delà de h6 : h6 avec
--     `aria-level`.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

-- Rôle d'un titre du texte selon son niveau d'écriture (`##` partie, `###` sous-partie…).
local ROLES = { [2] = "part", [3] = "subpart", [4] = "subsubpart" }

return {
    {
        Pandoc = function(doc)
            local meta = doc.meta
            local info = renames.meta(meta, "ife-subsite")
            if type(info) ~= "table" then return nil end
            local menu = renames.meta(meta, "ife-subsite-menu")
            local subsite = utils.to_str(info.title)
            local entry, link = components.current_section(menu)

            if link then
                local parts = { link.label }
                if entry.label ~= "" and entry.label ~= subsite and entry.label ~= link.label then
                    table.insert(parts, entry.label)
                end
                table.insert(parts, subsite)
                doc.meta.pagetitle = pandoc.MetaString(table.concat(parts, " – "))
            end

            local placed = false
            doc.blocks = doc.blocks:walk({
                Div = function(div)
                    if div.classes:includes("ife-article__main") then
                        div.content = div.content:walk({
                            Header = function(h)
                                local role = ROLES[h.level]
                                if role then h.classes:insert("ife-heading--" .. role) end
                                local level = h.level + 1
                                if level > 6 then h.attributes["aria-level"] = tostring(level) end
                                h.level = math.min(level, 6)
                                return h
                            end
                        })
                        return div
                    end
                    if not placed and div.classes:includes("ife-subsite__main") then
                        placed = true
                        -- Titre du contenu : le premier titre du bloc.
                        local title = ""
                        div.content:walk({
                            Header = function(h)
                                if title == "" then title = pandoc.utils.stringify(h.content) end
                            end
                        })
                        local crumb = components.breadcrumb(menu, title)
                        if crumb ~= "" then div.content:insert(1, pandoc.RawBlock("html", crumb)) end
                        return div
                    end
                end
            })
            return doc
        end
    }
}
