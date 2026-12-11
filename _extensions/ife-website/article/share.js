// Bloc Partager : bouton Mastodon et bouton « Copier » de la référence BibTeX.
// Contrat : `components.article_share()` (`components/article.lua`).
(function () {
  document.addEventListener("click", function (event) {
    // Mastodon : chaque utilisateur a son serveur. On le lui demande, puis on ouvre
    // la page de partage de ce serveur dans un nouvel onglet.
    var mastodon = event.target.closest("[data-mastodon]");
    if (mastodon) {
      var server = window.prompt("Votre serveur Mastodon (par exemple mastodon.social) :");
      if (!server) return;
      server = server.trim().replace(/^https?:\/\//, "").replace(/\/.*$/, "");
      if (!server) return;
      window.open(
        "https://" + server + "/share?text=" + encodeURIComponent(mastodon.dataset.mastodon),
        "_blank",
        "noopener"
      );
      return;
    }

    // Copier : met la référence dans le presse-papiers et le dit à voix haute.
    var copy = event.target.closest("[data-copy]");
    if (copy && navigator.clipboard) {
      var status = copy.closest(".ife-share__part").querySelector(".ife-share__status");
      navigator.clipboard.writeText(copy.dataset.copy).then(
        function () { status.textContent = "Référence BibTeX copiée."; },
        function () { status.textContent = "La copie a échoué."; }
      );
    }
  });
})();
