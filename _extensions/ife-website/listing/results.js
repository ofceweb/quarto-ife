// Résultats d'un listing : nombre de résultats, recherche, pagination.
// Contrat : `components.listing_head()` et `components.listing_pagination()`
// (`components/listing.lua`).
//
// La liste des résultats (`listing/list.js`) annonce ce qu'elle affiche :
//   ife:results  detail = { shown: 8, total: 150, page: 1, pages: 17, sections: [{ el, shown, total, page, pages }] }
// Ce script met alors à jour le nombre de résultats, celui de chaque section titrée qui
// affiche le sien (Autres résultats), et les paginations. En retour, il
// annonce la recherche et la page demandées :
//   ife:search   detail = { query: "douane" }
//   ife:page     detail = { page: 2, section: élément de la section qui a sa pagination }
// La recherche et les pages sont écrites dans l'adresse (?q=…&page=…&page-autres=…), avec
// les filtres (`listing/url.js`).
//
// Suggestions pendant la saisie (`components/suggestions.js`), parmi les publications
// filtrées (`candidates` de ife:results) : jusqu'à 6 titres, qui ouvrent la publication,
// puis jusqu'à 3 auteurs, qui lancent la recherche sur leur nom.
(function () {
  // Libellés dans la langue de la page : t(français, anglais).
  var EN = document.documentElement.lang.slice(0, 2) === "en";
  function t(fr, en) { return EN ? en : fr; }

  function countText(shown, total) {
    if (!total) return t("Aucun résultat", "No results");
    var label = total > 1 ? t(" résultats", " results") : t(" résultat", " result");
    return shown < total ? shown + t(" sur ", " of ") + total + label : total + label;
  }

  function updateNav(nav, d, text) {
    nav.hidden = d.pages <= 1;
    nav.querySelector(".ife-pagination__count").textContent = text;
    nav.querySelector(".ife-pagination__current").innerHTML =
      '<span class="visually-hidden">Page </span>' + d.page +
      '<span class="visually-hidden">' + t(" sur ", " of ") + d.pages + "</span>";
    nav.querySelector(".ife-pagination__pages").textContent =
      d.pages + (d.pages > 1 ? " pages" : " page");
    nav.querySelector('[data-page="prev"]').disabled = d.page <= 1;
    nav.querySelector('[data-page="next"]').disabled = d.page >= d.pages;
  }

  document.addEventListener("DOMContentLoaded", function () {
    // En-tête des résultats (`listing_head`), pas celui d'une section.
    var head = document.querySelector(".ife-listing__head:not(.ife-listing__section-head)");
    var title = head && head.querySelector(".ife-listing__title");
    var count = head && head.querySelector(".ife-listing__count");
    var search = head && head.querySelector(".ife-listing__search");
    var nav = document.querySelector(".ife-pagination:not(.ife-pagination--section)");
    var state = { page: 1, pages: 1 };
    // Pagination propre à une section (Autres résultats).
    var sectionNavs = Array.prototype.map.call(document.querySelectorAll(".ife-pagination--section"), function (el) {
      return { nav: el, el: el.closest(".ife-listing__section"), state: { page: 1, pages: 1 } };
    });
    var candidates = [];

    // Les nombres de résultats deviennent des zones annoncées une fois la page chargée :
    // leur premier contenu n'est pas lu, les changements suivants le sont (RGAA 7.5).
    window.addEventListener("load", function () {
      document.querySelectorAll(".ife-listing__count").forEach(function (el) {
        el.setAttribute("role", "status");
      });
    });

    // Nombre de résultats et pagination, d'après la liste des résultats.
    document.addEventListener("ife:results", function (event) {
      var d = event.detail || {};
      state.page = d.page || 1;
      state.pages = d.pages || 1;
      candidates = d.candidates || [];
      var text = countText(d.shown || 0, d.total || 0);
      if (count) count.textContent = text;
      // Nombre propre à une section titrée (Autres résultats).
      (d.sections || []).forEach(function (section) {
        var sectionCount = section.el.querySelector(".ife-listing__section-head .ife-listing__count");
        if (sectionCount) sectionCount.textContent = countText(section.shown, section.total);
        sectionNavs.forEach(function (entry) {
          if (entry.el !== section.el) return;
          entry.state.page = section.page;
          entry.state.pages = section.pages;
          updateNav(entry.nav, entry.state, countText(section.shown, section.total));
        });
      });
      if (nav) updateNav(nav, state, text);
    });

    // Recherche : annoncée, écrite dans l'adresse ; la pagination repart de la page 1.
    if (search) {
      var input = search.querySelector("input");
      input.value = window.ifeUrl.read().get("q") || "";
      var normalize = window.ifeSuggest.normalize;
      var suggest = window.ifeSuggest(input, function (query) {
        var words = normalize(query).split(/\s+/).filter(Boolean);
        function has(text) {
          var t = normalize(text);
          return words.every(function (word) { return t.indexOf(word) !== -1; });
        }
        // Un titre n'est proposé qu'une fois, même porté par plusieurs publications.
        var seen = [];
        var titles = candidates.filter(function (c) {
          if (!c.link || seen.indexOf(c.title) !== -1 || !has(c.title)) return false;
          seen.push(c.title);
          return true;
        }).slice(0, 6);
        var authors = [];
        candidates.forEach(function (c) {
          c.authors.forEach(function (name) {
            if (authors.indexOf(name) === -1 && has(name)) authors.push(name);
          });
        });
        return [
          { label: "Publications", options: titles.map(function (c) {
            return {
              text: c.title,
              hint: /\.pdf$/i.test(c.link.pathname) ? t(" (PDF, nouvelle fenêtre)", " (PDF, new window)")
                : c.link.target === "_blank" ? t(" (nouvelle fenêtre)", " (new window)") : "",
              // Même lien que le titre de la carte : même onglet ou nouvel onglet.
              choose: function () { c.link.click(); },
            };
          }) },
          { label: t("Auteurs", "Authors"), options: authors.slice(0, 3).map(function (name) {
            return {
              text: name,
              choose: function () { input.value = name; search.requestSubmit(); },
            };
          }) },
        ];
      });
      search.addEventListener("submit", function (event) {
        event.preventDefault();
        suggest.close();
        var query = input.value.trim();
        window.ifeUrl.set("q", query);
        window.ifeUrl.set("page", "");
        document.dispatchEvent(new CustomEvent("ife:search", { detail: { query: query } }));
      });
    }

    // Pagination : page demandée, annoncée et écrite dans l'adresse. Le focus va au
    // titre des résultats, ou à défaut au titre de la première section affichée
    // (Chercheurs : « A »), pour reprendre la lecture en haut de la nouvelle page.
    function bindNav(nav, pageState, param, section, focusTarget) {
      nav.addEventListener("click", function (event) {
        var button = event.target.closest("[data-page]");
        if (!button || button.disabled) return;
        var page = pageState.page + (button.dataset.page === "next" ? 1 : -1);
        window.ifeUrl.set(param, page > 1 ? String(page) : "");
        document.dispatchEvent(new CustomEvent("ife:page", { detail: { page: page, section: section } }));
        var target = focusTarget();
        if (target) target.focus();
      });
    }
    if (nav) {
      bindNav(nav, state, "page", null, function () {
        return title || document.querySelector(".ife-listing__section:not([hidden]) .ife-listing__title");
      });
    }
    sectionNavs.forEach(function (entry) {
      bindNav(entry.nav, entry.state, "page-autres", entry.el, function () {
        return entry.el.querySelector(".ife-listing__title");
      });
    });
  });
})();
