// Menu de la bande : bouton du menu mobile et sous-menus du menu principal,
// branchés par délégation sur document : ils fonctionnent sur la bande écrite
// au rendu comme sur la bande injectée.
// Source unique : template.html l'inclut comme partial Pandoc, et
// scripts/build-assets.sh le place dans /assets/ife-band.js. Chaque
// branchement retire le précédent : le script de /assets/, exécuté après celui
// de la page, impose donc le comportement de la dernière version publiée.
// Partial Pandoc : ce fichier ne doit contenir aucun signe dollar.
(function () {
  function currentHeader() {
    return document.querySelector("header.ife-header");
  }
  // Menu mobile en plein écran : le reste de la page est inerte et ne défile plus.
  // Le bandeau cookies reste utilisable : il s'affiche au-dessus du menu.
  function setOpen(header, toggle, open) {
    header.classList.toggle("is-open", open);
    document.documentElement.classList.toggle("ife-menu-open", open);
    Array.prototype.forEach.call(document.body.children, function (el) {
      if (el !== header && el.tagName !== "SCRIPT" && el.id !== "termsfeed-com---nb") el.inert = open;
    });
    toggle.setAttribute("aria-expanded", open ? "true" : "false");
    toggle.setAttribute("aria-label", open ? "Fermer le menu" : "Ouvrir le menu");
    var icon = toggle.querySelector("i");
    if (icon) {
      icon.classList.toggle("bi-list", !open);
      icon.classList.toggle("bi-x-lg", open);
    }
  }
  // Sous-menus : un seul ouvert à la fois.
  function setSubnav(button, open) {
    button.setAttribute("aria-expanded", open ? "true" : "false");
    var panel = document.getElementById(button.getAttribute("aria-controls"));
    if (panel) panel.hidden = !open;
  }
  function openSubnavButton(header) {
    return header && header.querySelector('.ife-nav__item > button[aria-expanded="true"]');
  }
  function onClick(e) {
    var target = e.target.closest ? e.target : null;
    var header = currentHeader();
    var toggle = target && target.closest(".ife-nav-toggle");
    if (toggle && toggle.closest("header.ife-header")) {
      setOpen(header, toggle, !header.classList.contains("is-open"));
      return;
    }
    var button = target && target.closest(".ife-nav__item > button[aria-controls]");
    var current = openSubnavButton(header);
    if (button && header && header.contains(button)) {
      var open = button.getAttribute("aria-expanded") !== "true";
      if (current && current !== button) setSubnav(current, false);
      setSubnav(button, open);
      return;
    }
    // Un lien de l'en-tête referme le sous-menu et le menu mobile, sans empêcher
    // la navigation : un lien vers un bloc de la page courante ne la recharge pas.
    var link = target && target.closest("a[href]");
    if (link && header && header.contains(link)) {
      if (current) setSubnav(current, false);
      var headerToggle = header.querySelector(".ife-nav-toggle");
      if (headerToggle && header.classList.contains("is-open")) setOpen(header, headerToggle, false);
      return;
    }
    // Un clic hors de l'en-tête referme le sous-menu ouvert.
    if (current && !header.contains(e.target)) setSubnav(current, false);
  }
  // Échap ferme le sous-menu ouvert, sinon le menu mobile, et rend le focus au bouton.
  function onKeydown(e) {
    if (e.key !== "Escape") return;
    var header = currentHeader();
    if (!header) return;
    var current = openSubnavButton(header);
    if (current) {
      setSubnav(current, false);
      current.focus();
      return;
    }
    var toggle = header.querySelector(".ife-nav-toggle");
    if (!toggle || !header.classList.contains("is-open")) return;
    setOpen(header, toggle, false);
    toggle.focus();
  }
  // Le focus qui quitte le sous-menu ouvert (bouton et panneau) le referme, pour
  // qu'il ne cache pas l'élément suivant (RGAA 10.13). Sans nouvelle cible
  // (fenêtre quittée, clic dans la page), le clic s'en charge ou rien ne change.
  function onFocusout(e) {
    var current = openSubnavButton(currentHeader());
    if (!current || !e.relatedTarget) return;
    var item = current.closest(".ife-nav__item");
    if (item.contains(e.target) && !item.contains(e.relatedTarget)) setSubnav(current, false);
  }
  // Le bouton du menu n'est affiché que sous le point de rupture du menu : s'il
  // disparaît, on referme le menu mobile.
  function onResize() {
    var header = currentHeader();
    var toggle = header && header.querySelector(".ife-nav-toggle");
    if (toggle && header.classList.contains("is-open") && getComputedStyle(toggle).display === "none") {
      setOpen(header, toggle, false);
    }
  }
  var previous = window.ifeNav;
  if (previous) {
    document.removeEventListener("click", previous.onClick);
    document.removeEventListener("keydown", previous.onKeydown);
    if (previous.onFocusout) document.removeEventListener("focusout", previous.onFocusout);
    if (previous.onResize) window.removeEventListener("resize", previous.onResize);
  }
  window.ifeNav = { onClick: onClick, onKeydown: onKeydown, onResize: onResize, onFocusout: onFocusout };
  document.addEventListener("click", onClick);
  document.addEventListener("keydown", onKeydown);
  document.addEventListener("focusout", onFocusout);
  window.addEventListener("resize", onResize);
})();
