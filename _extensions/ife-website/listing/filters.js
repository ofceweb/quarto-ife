// Filtres d'une page de listing : listes à cocher, bouton « Filtrer », choix de la vue,
// fenêtre plein écran sur mobile. Listes et fenêtre : `components/panel.js` ; adresse :
// `listing/url.js`.
// Contrat : `components.listing_filters()` (`components/filters.lua`).
//
// « Filtrer » annonce les filtres choisis par un événement sur `document`, que le
// bandeau Explorer écoute (`band/explorer.js`), comme la liste des résultats
// (`listing/list.js`) :
//   ife:filters  detail = { filters: [{ label, category?, params }], values: { champ: [valeurs] },
//                           initial: vrai pour la sélection reprise de l'adresse au chargement }
//   `params` : paires [champ, valeur] de ce seul filtre dans l'adresse (?type=Blog).
//   ife:view     detail = { view: "cards" | "list" }
// Il écoute en retour :
//   ife:filters-reset  (bandeau Explorer) vide tous les filtres, comme « Réinitialiser »
//   ife:results        (listing/list.js) affiche le lien « Voir les autres résultats »
//                      quand la section des autres résultats est affichée
// Les filtres sont aussi écrits dans l'adresse de la page (?type=working&theme=…) :
// une sélection se partage et se retrouve au rechargement. La recherche (q) y reste ;
// les pages (page, page-autres) repartent de 1.
(function () {
  // Libellés dans la langue de la page : t(français, anglais).
  var EN = document.documentElement.lang.slice(0, 2) === "en";
  function t(fr, en) { return EN ? en : fr; }
  // Champ vide : « - » affiché, « tous » lu par les lecteurs d'écran (filters.lua).
  var EMPTY = '<span aria-hidden="true">-</span><span class="visually-hidden">' + t("tous", "all") + "</span>";
  function formatDate(value) {
    var parts = value.split("-");
    return parts.length === 3 ? parts[2] + "/" + parts[1] + "/" + parts[0] : value;
  }

  // Vue carte ou liste.
  function bindViews(root) {
    root.querySelectorAll("[data-view]").forEach(function (button) {
      button.addEventListener("click", function () {
        root.querySelectorAll("[data-view]").forEach(function (other) {
          other.setAttribute("aria-pressed", other === button ? "true" : "false");
        });
        document.dispatchEvent(new CustomEvent("ife:view", { detail: { view: button.dataset.view } }));
      });
    });
  }

  document.addEventListener("DOMContentLoaded", function () {
    var root = document.querySelector(".ife-filters");
    if (!root) return;
    bindViews(root);
    // Sans champ de filtre (Gouvernance) : seul le choix de la vue.
    if (!root.querySelector(".ife-filters__panel")) return;
    var panel = root.querySelector(".ife-filters__panel");
    var dialog = root.querySelector(".ife-filters__dialog");
    var form = root.querySelector(".ife-filters__form");
    var openButton = root.querySelector(".ife-filters__open");
    var closeButton = root.querySelector(".ife-filters__close");
    var selects = Array.prototype.slice.call(root.querySelectorAll(".ife-select"));

    // Listes à cocher : repliées, ouvertes par leur bouton. Une seule ouverte à la fois.
    var lists = [];
    function closeLists() {
      lists.forEach(function (list) { list.set(false); });
    }
    function updateValue(button) {
      var list = document.getElementById(button.getAttribute("aria-controls"));
      var checked = list.querySelectorAll("input:checked");
      var value = button.querySelector(".ife-select__value");
      if (checked.length === 0) value.innerHTML = EMPTY;
      else if (checked.length === 1) value.textContent = checked[0].labels[0].textContent;
      else value.textContent = checked.length + t(" sélectionnés", " selected");
    }
    selects.forEach(function (button) {
      var list = document.getElementById(button.getAttribute("aria-controls"));
      // Échap replie la liste seule, sans fermer la fenêtre des filtres sur mobile ; un
      // clic hors du champ la replie ; quitter le champ au clavier (Tab) aussi : elle ne
      // cache pas le champ suivant, où va le focus.
      window.ifePanel.disclosure(button, list, {
        group: lists,
        focusout: function () { return true; },
      });
      list.addEventListener("change", function () { updateValue(button); });
      // À la souris, un clic sur une ligne coche sa case sans déplacer le focus : sinon le
      // focus quitterait le champ et replierait la liste. Elle se replie par sa flèche ou
      // par un clic hors du champ.
      list.addEventListener("mousedown", function (event) { event.preventDefault(); });
    });

    // Filtres choisis : un filtre par case cochée, plus la période si elle est remplie.
    function collect() {
      var filters = [];
      var values = {};
      root.querySelectorAll(".ife-field--choices input:checked").forEach(function (input) {
        var filter = { label: input.labels[0].textContent, params: [[input.name, input.value]] };
        if (input.dataset.category) filter.category = input.dataset.category;
        filters.push(filter);
        (values[input.name] = values[input.name] || []).push(input.value);
      });
      root.querySelectorAll(".ife-field--period").forEach(function (fieldset) {
        var inputs = fieldset.querySelectorAll("input");
        var from = inputs[0].value;
        var to = inputs[1].value;
        var params = [];
        if (from) params.push([inputs[0].name, from]);
        if (to) params.push([inputs[1].name, to]);
        params.forEach(function (pair) { values[pair[0]] = [pair[1]]; });
        var label = "";
        if (from && to && from === to) label = t("Le ", "On ") + formatDate(from);
        else if (from && to) label = t("Du ", "From ") + formatDate(from) + t(" au ", " to ") + formatDate(to);
        else if (from) label = t("Depuis le ", "Since ") + formatDate(from);
        else if (to) label = t("Jusqu'au ", "Until ") + formatDate(to);
        if (label) filters.push({ label: label, params: params });
      });
      return { filters: filters, values: values };
    }
    // `initial` : sélection reprise de l'adresse au chargement, pas un nouveau choix
    // (la page demandée dans l'adresse reste valable).
    function announce(initial) {
      var detail = collect();
      detail.initial = Boolean(initial);
      // « Réinitialiser » : visible tant qu'un filtre est appliqué.
      if (resetButton) resetButton.hidden = detail.filters.length === 0;
      document.dispatchEvent(new CustomEvent("ife:filters", { detail: detail }));
    }
    // Garde la recherche (q) ; un nouveau filtrage repart de la première page.
    function writeUrl() {
      var names = Array.prototype.map.call(form.querySelectorAll("input"), function (input) {
        return input.name;
      });
      window.ifeUrl.writeFilters(names, collect().values);
    }
    function readUrl() {
      var params = window.ifeUrl.read();
      form.querySelectorAll("input").forEach(function (input) {
        var values = params.getAll(input.name);
        if (input.type === "checkbox") input.checked = values.indexOf(input.value) !== -1;
        else if (values.length) input.value = values[0];
      });
      selects.forEach(updateValue);
      root.querySelectorAll(".ife-field--period").forEach(function (fieldset) {
        if (fieldset.ifeLimit) fieldset.ifeLimit();
      });
    }

    // Période : « Au » ne propose pas de date antérieure à « Du » ; si elle l'était,
    // elle prend la date de « Du ».
    root.querySelectorAll(".ife-field--period").forEach(function (fieldset) {
      var inputs = fieldset.querySelectorAll("input");
      function limit() {
        inputs[1].min = inputs[0].value;
        if (inputs[0].value && inputs[1].value && inputs[1].value < inputs[0].value) {
          inputs[1].value = inputs[0].value;
        }
      }
      inputs[0].addEventListener("change", limit);
      fieldset.ifeLimit = limit;
    });

    // Réinitialiser : vide tous les champs et applique tout de suite (la recherche reste).
    // Partagé par le bouton du panneau et par celui du bandeau Explorer, qui envoie
    // l'événement `ife:filters-reset` et place lui-même le focus.
    function reset() {
      form.querySelectorAll("input").forEach(function (input) {
        if (input.type === "checkbox") input.checked = false;
        else input.value = "";
      });
      closeLists();
      selects.forEach(updateValue);
      root.querySelectorAll(".ife-field--period").forEach(function (fieldset) {
        if (fieldset.ifeLimit) fieldset.ifeLimit();
      });
      writeUrl();
      announce();
    }
    document.addEventListener("ife:filters-reset", reset);

    // Bouton du panneau : il disparaît, le focus va au titre « Filtres ».
    var resetButton = root.querySelector(".ife-filters__reset");
    if (resetButton) {
      resetButton.addEventListener("click", function () {
        reset();
        root.querySelector(".ife-filters__title").focus();
      });
    }

    form.addEventListener("submit", function (event) {
      event.preventDefault();
      closeLists();
      writeUrl();
      announce();
      columnDialog.close();
    });

    // Mobile : la colonne tient dans le bouton « Filtres », qui l'ouvre en fenêtre plein
    // écran. Ordinateur : la colonne est une zone de la page.
    var columnDialog = window.ifePanel.responsiveDialog(panel, dialog, openButton, closeButton);

    // Mobile : la bande « Filtres » reste collée sous le header, et les deux se masquent
    // au défilement. Après la mise en place de la fenêtre : la bande est mesurée colonne repliée.
    window.ifeStickyBar(root.closest(".ife-listing__filters") || root);

    // Lien d'évitement vers les autres résultats : affiché seulement quand la section
    // l'est, c'est-à-dire quand elle a au moins un résultat (listing/list.js). Repéré
    // par sa classe : Quarto réécrit les adresses des liens au chargement.
    // `ife-other-results` est l'identifiant du titre : c'est sa section que list.js masque.
    var otherSkip = root.querySelector(".ife-filters__skip--others");
    var target = document.getElementById("ife-other-results");
    var others = target && target.closest("section");
    if (otherSkip && others) {
      document.addEventListener("ife:results", function () { otherSkip.hidden = others.hidden; });
    }

    // Sélection reprise de l'adresse de la page.
    readUrl();
    if (location.search) announce(true);
  });
})();
