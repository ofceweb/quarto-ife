// Adresse d'une page de listing : filtres, recherche et pages y sont écrits
// (?type=working&q=douane&page=2), pour qu'une sélection se partage et se retrouve au
// rechargement. Les paramètres que la page ne connaît pas (fbclid, utm_source…) restent.
// Utilisé par listing/filters.js, listing/results.js et listing/list.js
// (dépendance `ife-url`).
(function () {
  if (window.ifeUrl) return;
  // Pages des résultats et des autres résultats : un nouveau filtrage repart de 1.
  var PAGES = ["page", "page-autres"];

  function read() {
    return new URLSearchParams(location.search);
  }

  // Remplace l'adresse sans ajouter d'entrée à l'historique.
  function write(params) {
    var query = params.toString();
    history.replaceState(null, "", location.pathname + (query ? "?" + query : "") + location.hash);
  }

  // Un seul paramètre : écrit, ou retiré quand la valeur est vide.
  function set(name, value) {
    var params = read();
    if (value) params.set(name, value);
    else params.delete(name);
    write(params);
  }

  // Filtres : les champs `names` prennent les valeurs `values` ({ champ: [valeurs] }),
  // et les pages repartent de 1.
  function writeFilters(names, values) {
    var params = read();
    names.forEach(function (name) { params.delete(name); });
    PAGES.forEach(function (name) { params.delete(name); });
    Object.keys(values).forEach(function (name) {
      values[name].forEach(function (value) { params.append(name, value); });
    });
    write(params);
  }

  window.ifeUrl = { read: read, set: set, writeFilters: writeFilters };
})();
