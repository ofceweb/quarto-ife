-- Boutons et en-têtes de section.
-- Planche « C1 · Boutons et liens » du design system.

-- Chargé par un shortcode ou un filtre, qui a déjà ajouté `ife-website/` aux chemins
-- de `require` : les modules partagés y portent le nom `components.<module>`.
local utils = require("components.utils")
local labels = require("components.labels")
local icones = require("components.icons")

local boutons = {}

local VARIANTS = {
    ["solid-light"] = "solid-light",
    ["solid-dark"] = "solid-dark",
    ["outline-light"] = "outline-light",
    ["outline-dark"] = "outline-dark",
}

--- Bouton d'action. Variantes : `solid-light`, `solid-dark`, `outline-light`, `outline-dark`.
--- `icon` : `arrow` (Bootstrap), `envelope` (`mail_icon.svg`), ou une classe Bootstrap Icons.
--- Omis si le libellé est vide. Sans URL, rend un `span`.
--- `hidden_prefix` : texte masqué lu avant le libellé (ex. « Écrire à »).
--- `hidden_suffix` : texte masqué lu après le libellé (ex. « sur Macroéconomie »).
--- `extra_class` : classe ajoutée au bouton, pour un script ou un bloc (ex. `ife-band__cta`).
--- @param label string|nil
--- @param url string|nil
--- @param variant string|nil
--- @param icon string|nil
--- @param hidden_prefix string|nil
--- @param hidden_suffix string|nil
--- @param extra_class string|nil
--- @return string
function boutons.cta_button(label, url, variant, icon, hidden_prefix, hidden_suffix, extra_class)
    local text = utils.html_escape(utils.to_str(label))
    if text == "" then return "" end

    local prefix = utils.to_str(hidden_prefix)
    if prefix ~= "" then
        text = string.format(
            '<span class="visually-hidden">%s</span>%s',
            utils.html_escape(prefix),
            text
        )
    end
    local suffix = utils.to_str(hidden_suffix)
    if suffix ~= "" then
        text = string.format(
            '%s<span class="visually-hidden">%s</span>',
            text,
            utils.html_escape(suffix)
        )
    end

    local variant_key = VARIANTS[utils.to_str(variant):lower()] or "solid-light"
    local icon_html = icones.cta_icon(icon)
    local inner = text
    if icon_html ~= "" then
        inner = icon_html .. "<span>" .. text .. "</span>"
    end

    local class_name = "ife-btn ife-btn--" .. variant_key
    local extra = utils.to_str(extra_class)
    if extra ~= "" then class_name = class_name .. " " .. extra end
    local href = utils.to_str(url)
    if href == "" then
        return string.format('<span class="%s">%s</span>', class_name, inner)
    end
    return string.format(
        '<a class="%s" href="%s"%s>%s%s</a>',
        class_name,
        utils.html_escape(href),
        utils.link_attrs(href),
        inner,
        utils.new_window_hint(href)
    )
end

--- Bouton contour d'en-tête de section, vers la liste complète du bloc.
--- Omis sans `more_url`. Libellé par défaut : « Voir tout ».
--- Le titre du bloc complète le libellé en texte masqué : deux blocs peuvent
--- afficher le même libellé vers des pages différentes (RGAA 6.1). Un bloc dont le
--- titre n'apporte rien au libellé passe un autre complément (le nom d'une personne).
--- @param cfg table Config du bloc (`utils.block_config`)
--- @param title string Titre du bloc, ou complément du libellé
--- @return string
function boutons.section_more_button(cfg, title)
    if utils.to_str(cfg.more_url) == "" then return "" end
    local label = utils.to_str(cfg.more_label)
    if label == "" then label = labels.get("Voir tout") end
    return boutons.cta_button(label, cfg.more_url, "outline-dark", "arrow", nil, labels.get(" : ") .. utils.to_str(title))
end

return boutons
