// Carte de publication, carte personne : un clic sur l'image ouvre le même lien que le
// titre (article, fiche de la personne). Carte page : un clic sur le titre ouvre le lien
// du bouton. L'image ou le titre reste hors du parcours clavier : pas de second lien,
// le titre ou le bouton reste le seul accès clavier (RGAA 6.1, 7.3).
(function () {
  // Zone cliquable, carte, lien qu'elle ouvre.
  var CARDS = [
    [".ife-card__media", ".ife-card", ".ife-card__title a"],
    [".ife-result__photo", ".ife-result", ".ife-result__title a"],
    [".ife-result--page .ife-result__title", ".ife-result--page", "a.ife-btn"],
  ];

  function titleLink(event) {
    for (var i = 0; i < CARDS.length; i++) {
      var image = event.target.closest(CARDS[i][0]);
      if (image) return image.closest(CARDS[i][1]).querySelector(CARDS[i][2]);
    }
    return null;
  }

  document.addEventListener("click", function (event) {
    var link = titleLink(event);
    if (!link) return;
    // Ctrl / Cmd / Maj + clic : nouvel onglet, comme sur un vrai lien.
    if (event.ctrlKey || event.metaKey || event.shiftKey) {
      window.open(link.href, "_blank", "noopener");
      return;
    }
    // click() reprend le target du titre (nouvelle fenêtre pour un lien externe).
    link.click();
  });

  // Clic molette : nouvel onglet.
  document.addEventListener("auxclick", function (event) {
    if (event.button !== 1) return;
    var link = titleLink(event);
    if (link) window.open(link.href, "_blank", "noopener");
  });
})();
