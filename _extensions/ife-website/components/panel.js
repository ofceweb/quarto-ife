// Panneaux dépliants : un seul comportement pour les listes des filtres, le menu d'un
// sous-site et la liste « Télécharger » d'un article.
// Chargé par les composants qui en ont besoin (dépendance `ife-panel`).
//
//   ifePanel.disclosure(button, panel, options)
//     Le bouton déplie et replie le panneau (`aria-expanded`, `hidden`). Échap referme le
//     panneau ouvert le plus proche, rend le focus à son bouton, et ne ferme rien
//     d'autre : ni la fenêtre qui le contient, ni le menu du header. Un clic ou un
//     toucher hors du panneau le referme.
//     options.root    élément qui contient bouton et panneau (parent du bouton par défaut)
//     options.group   tableau partagé : ouvrir un panneau referme les autres du groupe
//     options.focusout  fonction : vraie quand quitter le panneau au clavier le referme
//   ifePanel.responsiveDialog(content, dialog, openButton, closeButton)
//     Sur ordinateur, le contenu reste une zone de la page. Sur mobile, il tient dans un
//     bouton : « Filtres » ou « Menu » le déplace dans la fenêtre modale, et la
//     fermeture le remet à sa place et rend le focus au bouton.
(function () {
  if (window.ifePanel) return;
  // Même seuil que $ife-bp-nav (default.scss).
  var mobile = window.matchMedia("(max-width: 899.98px)");

  function disclosure(button, panel, options) {
    options = options || {};
    var root = options.root || button.parentElement;
    var group = options.group;
    var api = {
      button: button,
      isOpen: function () { return button.getAttribute("aria-expanded") === "true"; },
      set: function (open) {
        if (open && group) group.forEach(function (other) { if (other !== api) other.set(false); });
        button.setAttribute("aria-expanded", open ? "true" : "false");
        panel.hidden = !open;
      },
    };
    if (group) group.push(api);
    api.set(false);
    button.addEventListener("click", function () { api.set(!api.isOpen()); });
    root.addEventListener("keydown", function (event) {
      if (event.key !== "Escape" || !api.isOpen()) return;
      // Le panneau le plus proche seulement : ni la fenêtre parente (`cancel`), ni le header.
      event.preventDefault();
      event.stopPropagation();
      api.set(false);
      button.focus();
    });
    document.addEventListener("click", function (event) {
      if (api.isOpen() && !root.contains(event.target)) api.set(false);
    });
    if (options.focusout) {
      root.addEventListener("focusout", function (event) {
        if (event.relatedTarget && !root.contains(event.relatedTarget) && options.focusout()) {
          api.set(false);
        }
      });
    }
    return api;
  }

  function responsiveDialog(content, dialog, openButton, closeButton) {
    // Place du contenu dans la page, pour l'y remettre.
    var home = document.createComment("ife-panel");
    content.parentNode.insertBefore(home, content);
    var opened = false;

    function layout() {
      openButton.hidden = !mobile.matches;
      closeButton.hidden = !mobile.matches;
      if (!mobile.matches && dialog.open) dialog.close();
      content.hidden = mobile.matches && !dialog.open;
    }
    openButton.addEventListener("click", function () {
      dialog.appendChild(content);
      content.hidden = false;
      opened = true;
      dialog.showModal();
    });
    closeButton.addEventListener("click", function () { dialog.close(); });
    dialog.addEventListener("close", function () {
      home.parentNode.insertBefore(content, home.nextSibling);
      layout();
      if (opened) openButton.focus();
      opened = false;
    });
    mobile.addEventListener("change", layout);
    layout();
    return { close: function () { if (dialog.open) dialog.close(); } };
  }

  window.ifePanel = { disclosure: disclosure, responsiveDialog: responsiveDialog, mobile: mobile };
})();
