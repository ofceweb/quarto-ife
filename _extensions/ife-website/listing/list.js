// Sections de résultats d'un listing : filtres, recherche, pagination, vue carte ou liste.
// Contrat : `components.listing_section()` (`components/listing.lua`). Chaque section
// (`.ife-listing__section`) dit si la recherche porte sur elle (`data-search`), si elle
// est paginée (`data-paged`) et si elle reste affichée sans résultat (`data-keep`).
// Toutes les sections suivent les filtres et la vue. Les sections paginées partagent la
// pagination, dans l'ordre de la page (Chercheurs : A, B…). Une section qui porte
// `data-per-page` (Autres résultats) a sa propre pagination.
// Une section qui porte `data-any` (Autres résultats) affiche un résultat dès qu'un seul
// filtre choisi lui correspond ; la langue, la source et la période n'y suffisent pas.
// Sans filtre choisi, elle est vide.
//
// La liste écoute les autres parties du listing :
//   ife:filters  (listing/filters.js)    filtres choisis
//   ife:search   (listing/results.js)  recherche, dans les résultats filtrés
//   ife:page     (listing/results.js)  page demandée, d'une section (`section`) ou de la page
//   ife:view     (listing/filters.js)    vue carte ou liste
// et annonce ce qu'elle affiche, pour les nombres de résultats et la pagination, avec
// les résultats cherchables retenus par les filtres, avant la recherche, pour les
// suggestions :
//   ife:results  detail = { shown, total, page, pages, sections: [{ el, shown, total, page, pages }],
//                           candidates: [{ title, link, authors: [noms] }] }
//   `shown`, `total` : résultats paginés de la page et en tout (sinon : tous les résultats).
//   `link` : le lien du titre de la carte.
// Au chargement, filtres, recherche et page viennent de l'adresse de la page ; un
// paramètre qui ne porte le nom d'aucun champ de filtre (fbclid, utm_source…) est ignoré.
// Les autres résultats datés suivent aussi la période.
(function () {
  var PER_PAGE = 8;
  // Filtres trop larges pour afficher à eux seuls un résultat d'une section `data-any`.
  var BROAD = ["langue", "source"];

  // Recherche sans tenir compte des majuscules ni des accents.
  function normalize(text) {
    return text.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
  }

  function item(el) {
    var title = el.querySelector(".ife-card__title, .ife-result__title");
    var text = Array.prototype.map.call(
      el.querySelectorAll(".ife-card__title, .ife-card__excerpt, .ife-card__authors, .ife-result__title, .ife-result__role, .ife-result__description"),
      function (part) { return part.textContent; }
    ).join(" ");
    return {
      el: el,
      title: title,
      authors: Array.prototype.map.call(el.querySelectorAll(".ife-card__authors .ife-author"), function (a) {
        return a.textContent;
      }),
      date: el.dataset.date || "",
      filters: JSON.parse(el.dataset.filters || "{}"),
      text: normalize(text),
    };
  }

  document.addEventListener("DOMContentLoaded", function () {
    var sections = Array.prototype.map.call(document.querySelectorAll(".ife-listing__section"), function (el) {
      return {
        el: el,
        search: el.dataset.search === "true",
        paged: el.dataset.paged === "true",
        keep: el.hasAttribute("data-keep"),
        any: el.hasAttribute("data-any"),
        perPage: Number(el.dataset.perPage) || 0,
        page: 1,
        items: Array.prototype.map.call(el.querySelectorAll(".ife-results__item"), item),
      };
    });
    if (!sections.length) return;
    var anyPaged = sections.some(function (section) { return section.paged; });

    var params = window.ifeUrl.read();
    var state = { values: {}, words: [], page: Number(params.get("page")) || 1 };
    // Seuls les paramètres qui portent le nom d'un champ de filtre de la page filtrent :
    // ceux qu'ajoutent un réseau social ou une lettre (fbclid, utm_source…) sont ignorés.
    var filterNames = Array.prototype.map.call(
      document.querySelectorAll(".ife-filters__form input[name]"),
      function (input) { return input.name; }
    );
    params.forEach(function (value, name) {
      if (filterNames.indexOf(name) !== -1) (state.values[name] = state.values[name] || []).push(value);
    });
    setQuery(params.get("q") || "");
    sections.forEach(function (section) {
      if (section.perPage) section.page = Number(params.get("page-autres")) || 1;
    });

    function setQuery(query) {
      state.words = normalize(query).split(/\s+/).filter(Boolean);
    }

    // Un filtre retient un résultat qui a l'une des valeurs choisies ; tous les filtres
    // s'appliquent ensemble. La période (champ-du, champ-au) porte sur la date.
    function filtered(item) {
      return Object.keys(state.values).every(function (name) {
        var wanted = state.values[name];
        var bound = name.match(/-(du|au)$/);
        if (bound) {
          if (!item.date) return false;
          return bound[1] === "du" ? item.date >= wanted[0] : item.date <= wanted[0];
        }
        var own = item.filters[name] || [];
        return wanted.some(function (value) { return own.indexOf(value) !== -1; });
      });
    }
    // Section `data-any` : un seul filtre choisi suffit.
    // La période y écarte un résultat daté hors des bornes, mais ne suffit pas à en
    // retenir un ; un résultat sans date (personne) ne la subit pas.
    function matchesAny(item) {
      var inPeriod = Object.keys(state.values).every(function (name) {
        var bound = name.match(/-(du|au)$/);
        if (!bound || !item.date) return true;
        var limit = state.values[name][0];
        return bound[1] === "du" ? item.date >= limit : item.date <= limit;
      });
      if (!inPeriod) return false;
      return Object.keys(state.values).some(function (name) {
        if (BROAD.indexOf(name) !== -1 || /-(du|au)$/.test(name)) return false;
        var own = item.filters[name] || [];
        return state.values[name].some(function (value) { return own.indexOf(value) !== -1; });
      });
    }
    function searched(item) {
      return state.words.every(function (word) { return item.text.indexOf(word) !== -1; });
    }

    function render() {
      var pool = [];   // résultats cherchables retenus par les filtres (suggestions)
      var paged = [];  // résultats paginés retenus par les filtres et la recherche
      var free = [];   // résultats non paginés avec la page, retenus
      sections.forEach(function (section) {
        section.found = section.items.filter(function (item) {
          if (!(section.any ? matchesAny(item) : filtered(item))) return false;
          if (section.search) pool.push(item);
          return !section.search || searched(item);
        });
        Array.prototype.push.apply(section.paged ? paged : free, section.found);
      });
      var pages = Math.max(1, Math.ceil(paged.length / PER_PAGE));
      state.page = Math.min(Math.max(state.page, 1), pages);
      var visible = paged.slice((state.page - 1) * PER_PAGE, state.page * PER_PAGE).concat(free);
      sections.forEach(function (section) {
        if (!section.perPage) return;
        section.pages = Math.max(1, Math.ceil(section.found.length / section.perPage));
        section.page = Math.min(Math.max(section.page, 1), section.pages);
        var end = section.page * section.perPage;
        var inPage = section.found.slice(end - section.perPage, end);
        visible = visible.filter(function (item) {
          return section.found.indexOf(item) === -1 || inPage.indexOf(item) !== -1;
        });
      });
      sections.forEach(function (section) {
        section.shown = 0;
        section.items.forEach(function (item) {
          item.el.hidden = visible.indexOf(item) === -1;
          if (!item.el.hidden) section.shown++;
        });
        section.el.hidden = !section.keep && section.shown === 0;
      });
      // Sans section paginée, le nombre de résultats porte sur tous les résultats.
      var counted = anyPaged ? paged : free;
      var shown = anyPaged ? Math.min(PER_PAGE, paged.length - (state.page - 1) * PER_PAGE) : free.length;
      document.dispatchEvent(new CustomEvent("ife:results", { detail: {
        shown: shown, total: counted.length, page: state.page, pages: pages,
        sections: sections.map(function (section) {
          return {
            el: section.el, shown: section.shown, total: section.found.length,
            page: section.page, pages: section.pages || 1,
          };
        }),
        candidates: pool.map(function (item) {
          return {
            title: item.title ? item.title.textContent.replace(/ \((PDF, )?(nouvelle fenêtre|new window)\)$/, "").trim() : "",
            link: item.title && item.title.querySelector("a"),
            authors: item.authors,
          };
        }),
      } }));
    }

    document.addEventListener("ife:filters", function (event) {
      state.values = event.detail.values || {};
      if (!event.detail.initial) {
        state.page = 1;
        sections.forEach(function (section) { section.page = 1; });
      }
      render();
    });
    document.addEventListener("ife:search", function (event) {
      setQuery(event.detail.query || "");
      state.page = 1;
      render();
    });
    document.addEventListener("ife:page", function (event) {
      var target = sections.find(function (section) { return section.el === event.detail.section; });
      (target || state).page = event.detail.page;
      render();
    });
    document.addEventListener("ife:view", function (event) {
      var view = event.detail.view === "list" ? "list" : "cards";
      document.querySelectorAll(".ife-results, .ife-others").forEach(function (el) {
        var block = el.classList.contains("ife-others") ? "ife-others" : "ife-results";
        el.classList.toggle(block + "--list", view === "list");
        el.classList.toggle(block + "--cards", view === "cards");
      });
    });

    render();
  });
})();
