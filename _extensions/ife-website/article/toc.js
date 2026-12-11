// Sommaire d'un article : entrée active, fenêtre sur mobile, masquage au défilement.
// Contrat : filtre `article/toc.lua` et styles `composants/article/_toc.scss`.
(function () {
  document.addEventListener("DOMContentLoaded", function () {
    var toc = document.querySelector(".ife-toc");
    if (!toc) return;
    var button = toc.querySelector(".ife-toc__toggle");
    var dialog = toc.querySelector(".ife-toc__dialog");
    // Liens des deux listes : colonne (ordinateur) et fenêtre (mobile).
    var links = Array.prototype.slice.call(toc.querySelectorAll(".ife-toc__list a"));
    // Intertitres, une fois chacun, dans l'ordre de la colonne.
    var targets = Array.prototype.map.call(toc.querySelectorAll(":scope > .ife-toc__list a"), function (a) {
      return document.getElementById(decodeURIComponent(a.hash.slice(1)));
    });
    // Même seuil que $ife-bp-nav (default.scss).
    var mobile = window.matchMedia("(max-width: 899.98px)");

    // Mobile : la bande « Sommaire » ouvre une fenêtre plein écran, comme le menu du
    // header. La croix, Échap (natif) ou le choix d'un intertitre la ferment.
    toc.classList.add("is-enhanced");
    button.addEventListener("click", function () {
      dialog.showModal();
    });
    dialog.querySelector(".ife-toc__close").addEventListener("click", function () {
      dialog.close();
    });
    // Fermée par un intertitre, le focus va à cet intertitre ; sinon, il revient à la bande.
    var target = null;
    dialog.querySelectorAll("a").forEach(function (a) {
      a.addEventListener("click", function () {
        target = document.getElementById(decodeURIComponent(a.hash.slice(1)));
        dialog.close();
      });
    });
    dialog.addEventListener("close", function () {
      if (target) {
        target.setAttribute("tabindex", "-1");
        target.focus({ preventScroll: true });
        target = null;
      } else {
        button.focus();
      }
    });
    // Revenu sur ordinateur : la fenêtre n'a plus lieu d'être.
    mobile.addEventListener("change", function () {
      if (!mobile.matches && dialog.open) dialog.close();
    });

    // Entrée active : le dernier intertitre passé sous le haut de l'écran.
    // `aria-current` la signale aussi aux lecteurs d'écran.
    // Les deux listes sont marquées ensemble.
    function updateActive() {
      var current = null;
      targets.forEach(function (target) {
        if (target && target.getBoundingClientRect().top <= 120) current = target;
      });
      links.forEach(function (a) {
        var target = document.getElementById(decodeURIComponent(a.hash.slice(1)));
        if (current && target === current) a.setAttribute("aria-current", "true");
        else a.removeAttribute("aria-current");
      });
    }

    // Mobile : la bande reste collée sous le header, et les deux se masquent au défilement.
    window.ifeStickyBar(toc.closest(".ife-article__start") || toc);
    window.addEventListener("scroll", updateActive, { passive: true });
    updateActive();
  });
})();
