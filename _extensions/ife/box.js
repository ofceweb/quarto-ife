// Boîte repliable (résumé, encadré, note, ancien exergue) : montre les premières lignes,
// puis un bouton « Lire la suite ». Le texte replié reste dans la page et lisible par
// les lecteurs d'écran : seul l'affichage est tronqué. Le bouton annonce son état
// (aria-expanded, RGAA 7.1). Sans ce script, la boîte reste ouverte.
// Ajouté à la page par le filtre callouts.lua dès qu'elle a une boîte repliable.
(function () {
  // Libellés dans la langue de la page : t(français, anglais).
  var EN = document.documentElement.lang.slice(0, 2) === "en";
  function t(fr, en) { return EN ? en : fr; }
  function setup(box) {
    var body = box.querySelector(".ife-box__body");
    if (!body) return;

    box.classList.add("is-collapsed");
    // Texte assez court pour tenir replié : pas de bouton.
    if (body.scrollHeight <= body.clientHeight + 1) {
      box.classList.remove("is-collapsed");
      return;
    }

    // Par sa balise : avec section-divs, Pandoc donne aussi la classe à la section qui
    // englobe toute la boîte.
    var title = box.querySelector(":is(h2, h3, h4, h5, h6, p).ife-box__title");
    var icon = document.createElement("i");
    icon.setAttribute("aria-hidden", "true");
    var label = document.createElement("span");
    var button = document.createElement("button");
    button.type = "button";
    button.className = "ife-btn ife-btn--solid-dark ife-btn--sm ife-box__toggle";
    button.setAttribute("aria-controls", body.id);
    button.appendChild(icon);
    button.appendChild(label);
    // Plusieurs boîtes par page : le titre complète le libellé en texte masqué (RGAA 11.9).
    if (title) {
      var hidden = document.createElement("span");
      hidden.className = "visually-hidden";
      hidden.textContent = t(" : ", ": ") + title.textContent;
      button.appendChild(hidden);
    }

    // Replié, le texte caché ne reçoit pas le focus clavier : un Tab par boîte, sur
    // « Lire la suite », et jamais de focus sur un lien invisible (RGAA 10.7). Les lecteurs
    // d'écran lisent toujours tout le texte.
    var focusables = body.querySelectorAll("a[href], button, input, select, textarea, [tabindex]");
    function render(open) {
      box.classList.toggle("is-collapsed", !open);
      focusables.forEach(function (el) {
        if (open) {
          if (el.dataset.ifeTabindex) el.setAttribute("tabindex", el.dataset.ifeTabindex);
          else el.removeAttribute("tabindex");
        } else {
          if (el.hasAttribute("tabindex")) el.dataset.ifeTabindex = el.getAttribute("tabindex");
          el.setAttribute("tabindex", "-1");
        }
      });
      button.setAttribute("aria-expanded", String(open));
      icon.className = open ? "bi bi-arrow-up" : "bi bi-arrow-down";
      label.textContent = open ? t("Replier", "Collapse") : t("Lire la suite", "Read more");
    }

    button.addEventListener("click", function () {
      render(box.classList.contains("is-collapsed"));
    });
    // Un lien atteint autrement qu'au Tab (lecteur d'écran) déplie la boîte : le focus
    // reste visible (RGAA 10.7).
    body.addEventListener("focusin", function () {
      if (box.classList.contains("is-collapsed")) render(true);
    });

    render(false);
    box.appendChild(button);
  }

  function init() {
    document.querySelectorAll(".ife-box--collapsible").forEach(setup);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
