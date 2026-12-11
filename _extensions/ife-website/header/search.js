// Champ de recherche du header : suggestions pendant la saisie, dans tout le site.
// Contrat : gabarit `html/ife-search.html` (extension ife), script commun
// `components/suggestions.js`.
//
// Les contenus proposés viennent de l'index du site, un fichier JSON à déclarer dans
// `menu.yml` de l'extension ife (`ife-search-index`), chargé au premier focus dans le champ :
//   { "items": [ { "type": "publication", "title": "…", "url": "…" }, … ] }
// `type` : publication, auteur, personne, page, evenement, actualite. Les thèmes ne
// sont pas proposés. Une suggestion choisie ouvre son adresse : dans l'onglet pour une
// page du site, dans un nouvel onglet pour un autre site ou un fichier (`ifeNewTab`).
(function () {
  // Groupes, dans l'ordre d'affichage, et nombre de suggestions par groupe.
  var GROUPS = [
    { type: "publication", label: "Publications", max: 5 },
    { type: "auteur", label: "Auteurs et autrices", max: 3 },
    { type: "personne", label: "Personnes", max: 3 },
    { type: "page", label: "Pages", max: 3 },
    { type: "evenement", label: "Événements", max: 3 },
    { type: "actualite", label: "Actualités", max: 3 },
  ];

  document.addEventListener("DOMContentLoaded", function () {
    var form = document.querySelector("header .ife-search");
    var input = form && form.querySelector("[role='combobox']");
    var index = form && form.dataset.index;
    if (!input || !index || !window.ifeSuggest) return;
    var normalize = window.ifeSuggest.normalize;
    var items = [];

    // Index chargé une seule fois, au premier focus : les pages ne le paient pas
    // tant que personne ne cherche.
    var loading = null;
    function load() {
      if (!loading) {
        loading = fetch(index)
          .then(function (response) { return response.json(); })
          .then(function (data) {
            items = (data.items || []).map(function (item) {
              item.text = normalize(item.title || "");
              return item;
            });
            // Une saisie faite pendant le chargement reçoit ses suggestions.
            if (document.activeElement === input && input.value.trim()) {
              input.dispatchEvent(new Event("input"));
            }
          })
          .catch(function () { items = []; });
      }
    }
    input.addEventListener("focus", load);

    function open(url) {
      if (window.ifeNewTab && window.ifeNewTab(url)) window.open(url, "_blank", "noopener");
      else window.location.href = url;
    }

    window.ifeSuggest(input, function (query) {
      var words = normalize(query).split(/\s+/).filter(Boolean);
      var found = items.filter(function (item) {
        return words.every(function (word) { return item.text.indexOf(word) !== -1; });
      });
      return GROUPS.map(function (group) {
        return {
          label: group.label,
          options: found.filter(function (item) { return item.type === group.type; })
            .slice(0, group.max)
            .map(function (item) {
              return {
                text: item.title,
                hint: window.ifeNewTab && window.ifeNewTab(item.url) ? " (nouvelle fenêtre)" : "",
                choose: function () { open(item.url); },
              };
            }),
        };
      });
    });
  });
})();
