// Colonne d'actions d'un article : fenêtres « Partage & Citation » et « Annexes et
// évènements », liste dépliante des formats de « Télécharger », focus jamais caché
// sous la barre fixe du bas sur mobile.
// Contrat : `components.article_actions()` (`components/article.lua`).
(function () {
  // Fenêtres : ouvertes par un bouton `data-modal`, fermées par la croix, Échap
  // (natif) ou un clic hors de la fenêtre. Le focus revient au bouton d'ouverture.
  document.addEventListener("click", function (event) {
    var opener = event.target.closest("[data-modal]");
    if (opener) {
      var dialog = document.getElementById(opener.dataset.modal);
      if (!dialog) return;
      dialog.ifeOpener = opener;
      dialog.showModal();
      return;
    }
    var close = event.target.closest(".ife-modal__close");
    if (close) {
      close.closest("dialog").close();
      return;
    }
    // Clic sur le voile : la cible est la fenêtre, mais hors de son cadre.
    var dialog = event.target;
    if (dialog.matches("dialog.ife-modal")) {
      var box = dialog.getBoundingClientRect();
      var inside = event.clientX >= box.left && event.clientX <= box.right &&
        event.clientY >= box.top && event.clientY <= box.bottom;
      if (!inside) dialog.close();
    }
  });

  document.addEventListener("DOMContentLoaded", function () {
    document.querySelectorAll("dialog.ife-modal").forEach(function (dialog) {
      dialog.addEventListener("close", function () {
        if (dialog.ifeOpener) dialog.ifeOpener.focus();
      });
    });

    // Télécharger : le bouton déplie et replie la liste des formats. Échap la replie et
    // rend le focus au bouton ; un clic ou un toucher ailleurs la replie
    // (`components/panel.js`).
    document.querySelectorAll(".ife-actions [aria-controls]").forEach(function (button) {
      var list = document.getElementById(button.getAttribute("aria-controls"));
      if (list) window.ifePanel.disclosure(button, list);
    });
  });

  // Mobile : la colonne d'actions devient une barre fixée en bas de l'écran
  // (`composants/article/_actions.scss`). Un élément qui reçoit le focus sous elle (Tab :
  // la page descend juste assez pour le montrer, au bord de l'écran) remonte au-dessus
  // d'elle (RGAA 10.7). Une fenêtre ouverte passe au-dessus de tout : rien à faire.
  document.addEventListener("focusin", function (event) {
    var el = event.target;
    var bar = document.querySelector(".ife-actions");
    if (!bar || bar.contains(el) || el.closest("dialog")) return;
    requestAnimationFrame(function () {
      if (getComputedStyle(bar).position !== "fixed") return;
      var limit = bar.getBoundingClientRect().top;
      var bottom = el.getBoundingClientRect().bottom;
      var margin = 8;
      if (bottom > limit - margin) window.scrollBy(0, bottom - limit + margin);
    });
  });
})();
