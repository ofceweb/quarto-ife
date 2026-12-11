// Bandeau Explorer : titre, barre de couleur et badges selon les filtres actifs.
// Contrat : `components.explorer_band()` (`components/bands.lua`).
//
// Les filtres de la page (colonne de gauche) annoncent chaque changement par un
// événement sur `document` :
//   document.dispatchEvent(new CustomEvent("ife:filters", { detail: { filters: [
//     { label: "Working paper", category: "working", params: [["type", "Working paper"]] },
//     { label: "USA", params: [["zone", "USA"]] }   // `category` : clé de couleur
//   ] } }));
// Règle : aucun filtre, titre par défaut (« Explorer ») ; un seul filtre, son nom, avec
// la barre de couleur si c'est une catégorie ; plusieurs, titre par défaut et un badge
// par filtre (badge de catégorie avec sa couleur, ou pastille). Au-delà de 20 filtres
// (6 sur mobile), une pastille « +N », qui n'est pas un lien, compte ceux qui ne sont pas affichés.
// Chaque badge ouvre, dans un nouvel onglet, la même page filtrée sur ce seul filtre
// (`params`) : son nom devient le titre. Le titre, lui, n'est pas un lien.
// Avec les badges s'affiche, au focus clavier, le lien « Sauter les filtres
// sélectionnés », qui mène aux filtres de la page, ainsi que le bouton « Réinitialiser »,
// qui vide tous les filtres (la recherche reste) en envoyant `ife:filters-reset` aux
// filtres de la page (`listing/filters.js`) ; le focus va ensuite au titre du bandeau.
(function () {
  var MAX_BADGES = 20;
  var MAX_BADGES_MOBILE = 6;

  function el(tag, className, text) {
    var node = document.createElement(tag);
    if (className) node.className = className;
    if (text) node.textContent = text;
    return node;
  }

  function badge(filter) {
    var link = el("a", filter.category ? "ife-badge ife-badge--" + filter.category : "ife-filter-chip");
    var query = new URLSearchParams();
    (filter.params || []).forEach(function (pair) { query.append(pair[0], pair[1]); });
    link.href = location.pathname + "?" + query.toString();
    link.target = "_blank";
    link.appendChild(el("span", filter.category ? "ife-badge__label" : "", filter.label));
    link.appendChild(el("span", "visually-hidden", " (nouvelle fenêtre)"));
    return link;
  }

  // « +3 », lu « +3 autres filtres ».
  function rest(count) {
    var chip = el("span", "ife-filter-chip", "+" + count);
    chip.appendChild(el("span", "visually-hidden", count > 1 ? " autres filtres" : " autre filtre"));
    return chip;
  }

  document.addEventListener("DOMContentLoaded", function () {
    var band = document.querySelector(".ife-band-explorer");
    if (!band) return;
    var title = band.querySelector(".ife-band-explorer__title");
    var list = band.querySelector(".ife-band-explorer__filters");
    var row = band.querySelector(".ife-band-explorer__row");
    var reset = band.querySelector(".ife-band-explorer__reset");
    var skip = band.querySelector(".ife-skip-inline");
    var defaultTitle = band.dataset.defaultTitle;
    var pageTitle = document.title;
    var mobile = window.matchMedia("(max-width: 899.98px)");
    var filters = [];

    document.addEventListener("ife:filters", function (event) {
      filters = (event.detail && event.detail.filters) || [];
      var single = filters.length === 1 ? filters[0] : null;
      var text = single ? single.label : defaultTitle;

      title.textContent = text;
      // L'onglet du navigateur suit le titre du bandeau.
      document.title = pageTitle.replace(defaultTitle, text);

      // Barre de couleur : seulement pour un filtre unique de catégorie.
      band.className = band.className.replace(/\s*ife-band-category(--\S+)?/g, "");
      if (single && single.category) {
        band.classList.add("ife-band-category", "ife-band-category--" + single.category);
      }

      renderBadges();
    });
    mobile.addEventListener("change", renderBadges);

    if (reset) {
      reset.addEventListener("click", function () {
        document.dispatchEvent(new CustomEvent("ife:filters-reset"));
        title.focus();
      });
    }

    function renderBadges() {
      var max = mobile.matches ? MAX_BADGES_MOBILE : MAX_BADGES;
      list.textContent = "";
      list.hidden = filters.length < 2;
      if (row) row.hidden = filters.length < 2;
      if (reset) reset.hidden = filters.length < 2;
      if (skip) skip.hidden = filters.length < 2;
      if (filters.length >= 2) {
        filters.slice(0, max).map(badge)
          .concat(filters.length > max ? [rest(filters.length - max)] : [])
          .forEach(function (node) {
            var item = el("li");
            item.appendChild(node);
            list.appendChild(item);
          });
      }
    }
  });
})();
