// Menu secondaire d'un sous-site : chaque entrée déplie la liste de ses rubriques
// (motif « disclosure »), une seule à la fois. Échap replie et rend le focus au bouton ;
// un clic hors d'une liste la replie, et sur ordinateur le focus qui la quitte aussi.
// Mobile : « Menu <sous-site> » ouvre le menu en fenêtre plein écran, comme le sommaire
// d'un article (croix, Échap) ; la bande reste collée sous le header au défilement
// (`components/sticky-bar.js`). Listes et fenêtre : `components/panel.js`.
// Contrat : `components.subsite_menu()` (`components/bands.lua`).
(function () {
  document.addEventListener("DOMContentLoaded", function () {
    var nav = document.querySelector(".ife-subsite-nav");
    if (!nav) return;
    var panel = window.ifePanel;
    var lists = [];
    nav.querySelectorAll(".ife-subsite-nav__item > button").forEach(function (button) {
      panel.disclosure(button, document.getElementById(button.getAttribute("aria-controls")), {
        group: lists,
        // Sur ordinateur, la liste flotte : quitter l'entrée au clavier la replie.
        focusout: function () { return !panel.mobile.matches; },
      });
    });
    var dialog = nav.querySelector(".ife-subsite-nav__dialog");
    dialog.addEventListener("close", function () {
      lists.forEach(function (list) { list.set(false); });
    });
    panel.responsiveDialog(
      nav.querySelector(".ife-subsite-nav__content"),
      dialog,
      nav.querySelector(".ife-subsite-nav__open"),
      nav.querySelector(".ife-subsite-nav__close")
    );

    // Mobile : bande collée sous le header, avant le sommaire. Après la mise en place de
    // la fenêtre : la bande est mesurée menu replié.
    if (window.ifeStickyBar) window.ifeStickyBar(nav);
  });
})();
