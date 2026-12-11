-- Écrit sur la sortie standard le partiel SCSS des catégories, à partir de
-- _extensions/ife/categories.yml. Appelé par scripts/build-assets.sh :
--   quarto pandoc lua scripts/categories-scss.lua _extensions/ife/categories.yml
local file = assert(io.open(arg[1], "r"))
local text = file:read("a")
file:close()
local meta = pandoc.read("---\n" .. text .. "\n---\n", "markdown").meta
local str = pandoc.utils.stringify

local lines = {
    "// Généré par scripts/build-assets.sh à partir de ife/categories.yml : ne pas modifier",
    "// à la main. Couleur de chaque catégorie de contenu (`--ife-category-<clé>`,",
    "// base/_tokens.scss) et liste des clés (`ife-category-modifiers`, default.scss).",
    "$ife-category-colors: (",
}
local keys = {}
for _, category in ipairs(meta.categories) do
    table.insert(keys, str(category.key))
    table.insert(lines, string.format("    %s: %s,", str(category.key), str(category.color)))
end
table.insert(lines, ");")
table.insert(lines, "$ife-categories: " .. table.concat(keys, ", ") .. ";")
io.write(table.concat(lines, "\n"), "\n")
