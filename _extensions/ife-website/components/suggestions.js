// Suggestions sous un champ de recherche, pendant la saisie : motif « combobox » d'ARIA 1.2.
// Le focus reste dans le champ ; les flèches parcourent les suggestions
// (`aria-activedescendant`), Entrée choisit, Échap ferme. Le nombre de suggestions
// est annoncé aux lecteurs d'écran.
// Styles : `formulaires/_suggestions.scss`.
//
// Usage : window.ifeSuggest(champ, source)
//   Le champ porte `role="combobox"` et `aria-controls` vers le panneau
//   (`.ife-suggest`, `role="listbox"`), suivi de sa zone d'annonce
//   (`.ife-suggest__status`).
//   source(texte) renvoie des groupes : [{ label, options: [{ text, hint?, choose() }] }].
//   `hint` : texte lu seulement par les lecteurs d'écran, après le libellé.
(function () {
  // Libellés dans la langue de la page : t(français, anglais).
  var EN = document.documentElement.lang.slice(0, 2) === "en";
  function t(fr, en) { return EN ? en : fr; }
  var MIN_LENGTH = 2;

  // Recherche sans tenir compte des majuscules ni des accents.
  function normalize(text) {
    return text.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
  }

  function el(tag, className, text) {
    var node = document.createElement(tag);
    if (className) node.className = className;
    if (text) node.textContent = text;
    return node;
  }

  window.ifeSuggest = function (input, source) {
    var panel = document.getElementById(input.getAttribute("aria-controls"));
    var status = panel.nextElementSibling;
    var options = [];
    var active = -1;
    var timer;

    function close() {
      panel.hidden = true;
      input.setAttribute("aria-expanded", "false");
      input.removeAttribute("aria-activedescendant");
      active = -1;
    }
    function setActive(index) {
      if (active >= 0) options[active].el.setAttribute("aria-selected", "false");
      active = index;
      var option = options[active].el;
      option.setAttribute("aria-selected", "true");
      input.setAttribute("aria-activedescendant", option.id);
      option.scrollIntoView({ block: "nearest" });
    }
    function choose(option) {
      close();
      option.choose();
    }
    function update() {
      var query = input.value.trim();
      var groups = query.length >= MIN_LENGTH ? source(query) : [];
      panel.textContent = "";
      options = [];
      active = -1;
      input.removeAttribute("aria-activedescendant");
      groups.forEach(function (group) {
        if (!group.options.length) return;
        var labelId = panel.id + "-g" + panel.children.length;
        var box = el("div", "ife-suggest__group");
        box.setAttribute("role", "group");
        box.setAttribute("aria-labelledby", labelId);
        var label = el("div", "ife-suggest__label", group.label);
        label.id = labelId;
        label.setAttribute("role", "presentation");
        box.appendChild(label);
        group.options.forEach(function (data) {
          var option = el("div", "ife-suggest__option", data.text);
          option.id = panel.id + "-" + options.length;
          option.setAttribute("role", "option");
          option.setAttribute("aria-selected", "false");
          if (data.hint) option.appendChild(el("span", "visually-hidden", data.hint));
          // Le clic ne retire pas le focus du champ.
          option.addEventListener("mousedown", function (event) { event.preventDefault(); });
          option.addEventListener("click", function () { choose(data); });
          options.push({ el: option, data: data });
          box.appendChild(option);
        });
        panel.appendChild(box);
      });
      panel.hidden = options.length === 0;
      input.setAttribute("aria-expanded", options.length ? "true" : "false");
      // Annonce après une pause dans la frappe, pour ne pas interrompre à chaque lettre.
      clearTimeout(timer);
      timer = setTimeout(function () {
        if (query.length < MIN_LENGTH) status.textContent = "";
        else if (!options.length) status.textContent = t("Aucune suggestion", "No suggestions");
        else status.textContent = options.length + (options.length > 1 ? " suggestions" : " suggestion");
      }, 600);
    }

    input.addEventListener("input", update);
    input.addEventListener("keydown", function (event) {
      if (event.key === "ArrowDown") {
        if (panel.hidden) update();
        if (!options.length) return;
        event.preventDefault();
        setActive((active + 1) % options.length);
      } else if (event.key === "ArrowUp" && !panel.hidden) {
        event.preventDefault();
        setActive(active <= 0 ? options.length - 1 : active - 1);
      } else if (event.key === "Enter" && !panel.hidden && active >= 0) {
        event.preventDefault();
        choose(options[active].data);
      } else if (event.key === "Escape" && !panel.hidden) {
        // Ferme les suggestions sans effacer le champ, ni fermer le menu du header qui
        // contient la recherche (ife/html/nav-toggle.js écoute Échap sur document).
        event.preventDefault();
        event.stopPropagation();
        close();
      }
    });
    input.addEventListener("blur", close);
    close();
    return { close: close };
  };
  window.ifeSuggest.normalize = normalize;
})();
