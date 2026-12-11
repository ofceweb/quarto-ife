-- Bandeau publication : la variante suit le nombre d'items.
--   1 item    => bandeau complet (thème, date, titre, extrait, auteurs, boutons).
--   2-3 items => cartes côte à côte (thème, bouton), une par item.
-- 0 item => section omise. Au-delà de 3, seuls les trois premiers sont rendus.
--
-- YAML (index.qmd):
--   extensions:
--     ife-website:
--       ife-band-publication:
--         items: "_index_jsons/bandeaupublication.json"
--
-- JSON: { "items": [ { "title", "date", "subtitle", "excerpt", "author",
--                     "cta_label", "cta_url", "more_label", "more_url",
--                     "image", "updated" } ] }
-- `updated` (facultatif) : date de mise à jour, affichée après la date (« - Màj : … ») si renseignée.
-- `title` est le thème, `subtitle` le titre de la publication.
-- Bandeau complet : boutons de `components.publication_actions`.
-- Les cartes ne lisent que `title`, `more_label`, `more_url` et `image` :
-- leur seul bouton, « Nos publications », est celui du bandeau complet.
-- `image` est décorative (`alt=""`) : pas de champ `image_alt`.
-- Sans `more_url`, le bouton d'une carte est omis.
--
-- Les cartes ont toutes un h2 : sans titre commun, aucune ne peut être le h1.
-- La page qui les accueille porte donc son propre h1 (`title`).
--
-- Option `logo="ofce"` ou `logo="cepii"` (accueils IFE-OFCE et IFE-CEPII) : le logo
-- blanc IFE-OFCE ou IFE-CEPII remplace le thème du bandeau complet. Il est le titre de
-- la page : la page n'a pas de `title` (seulement `pagetitle`), et le logo devient le
-- h1, le titre de la publication le h2. Texte de remplacement : le nom du logo.

-- Modules partagés chargés sous un nom unique (`components.<module>`) : un seul
-- exemplaire par page, quel que soit le dossier du shortcode qui les appelle.
local ife_modules = quarto.utils.resolve_path("..") .. "/?.lua"
if not package.path:find(ife_modules, 1, true) then package.path = ife_modules .. ";" .. package.path end

local utils = require("components.utils")
local components = require("components.components")
local renames = require("components.renames")

local MAX_CARDS = 3

local LOGOS = {
    ofce = { src = utils.IMG .. "/IFE-OFCE_logo_blanc.svg", alt = "IFE-OFCE" },
    cepii = { src = utils.IMG .. "/IFE-CEPII_logo_blanc.svg", alt = "IFE-CEPII" },
}

-- Les boutons des cartes ont souvent le même libellé : le thème, lu en texte
-- masqué, distingue leurs destinations (RGAA 6.1).
local function create_card(item)
    local theme = utils.pick(item, "title")
    local url = utils.pick(item, "more_url")
    local cta = ""
    if url ~= "" then
        local label = utils.pick(item, "more_label")
        if label == "" then label = "Nos publications" end
        cta = utils.el("div", "bandeaupublication__actions", components.cta_button(
            label,
            url,
            "outline-light",
            "arrow",
            nil,
            theme ~= "" and (" sur " .. theme) or nil
        ))
    end

    return string.format([[
            <li class="bandeaupublication__card">
                %s
                <div class="bandeaupublication__card-content">
                    %s
                    %s
                </div>
            </li>
    ]],
        utils.image_html(
            utils.pick(item, "image", "img", "cover"),
            "",
            "ife-band__media",
            true
        ),
        utils.el("h2", "bandeaupublication__title", utils.html_escape(theme)),
        cta
    )
end

local function create_cards(items)
    local cards = {}
    for i = 1, math.min(#items, MAX_CARDS) do
        table.insert(cards, create_card(items[i]))
    end
    return string.format([[
        <section class="ife-band ife-band--cover bandeaupublication bandeaupublication--cards bandeaupublication--cards-%d">
            <div class="ife-band__inner">
                <ul class="bandeaupublication__cards" role="list">
                    %s
                </ul>
            </div>
        </section>
    ]], #cards, table.concat(cards))
end

return renames.shortcodes({
    ["ife-band-publication"] = function(args, kwargs, meta)
        local cfg = utils.block_config(meta, "ife-band-publication")
        if not cfg then
            return pandoc.Str("")
        end
        if #cfg.items == 0 then
            return pandoc.Str("")
        end
        if #cfg.items > 1 then
            return pandoc.RawBlock("html", create_cards(cfg.items))
        end
        local item = cfg.items[1]
        local logo = LOGOS[utils.to_str(kwargs.logo)]
        return pandoc.RawBlock(
            "html",
            components.publication_band(
                "bandeaupublication",
                item,
                utils.band_heading_level(meta),
                utils.pick(item, "title"),
                nil,
                logo and string.format(
                    '<img class="bandeaupublication__logo" src="%s" alt="%s">',
                    logo.src, logo.alt
                )
            )
        )
    end
})
