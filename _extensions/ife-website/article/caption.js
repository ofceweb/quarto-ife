// Graphiques et tableaux numérotés : Quarto affiche leur titre (« Graphique 1. … »)
// dans un figcaption, sans le relier pour les lecteurs d'écran.
// - La figure prend le rôle « figure » et le titre comme nom (RGAA 1.9).
// - Un tableau prend le titre comme nom, sauf s'il a déjà le sien (RGAA 5.4).
// Contrat : filtre `article/figure.lua`.
document.addEventListener("DOMContentLoaded", function () {
  document.querySelectorAll(".quarto-float > figure").forEach(function (figure) {
    var caption = figure.querySelector(":scope > figcaption[id]");
    if (!caption) return;
    figure.setAttribute("role", "figure");
    figure.setAttribute("aria-label", caption.textContent.replace(/\s+/g, " ").trim());
    figure.querySelectorAll("table").forEach(function (table) {
      if (table.querySelector("caption") || table.hasAttribute("aria-label") ||
          table.hasAttribute("aria-labelledby")) return;
      table.setAttribute("aria-labelledby", caption.id);
    });
  });
});
