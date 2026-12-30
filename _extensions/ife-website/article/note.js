// Notes d'un article : chaque appel de note devient un bouton qui ouvre la note
// dans une fenêtre modale (<dialog>). Le contenu vient de la liste des notes que
// Quarto écrit en fin de document ; cette liste est masquée à l'écran, gardée à l'impression.
// À l'ouverture, le focus va sur la croix. Fermeture : croix, touche Échap, clic en dehors
// de la fenêtre. Le focus revient alors à l'appel de note.
// Sans ce script, les appels restent des liens vers la liste en fin de document.
(function () {
  // Libellés dans la langue de la page : t(français, anglais).
  var EN = document.documentElement.lang.slice(0, 2) === "en";
  function t(fr, en) { return EN ? en : fr; }
  function init() {
    var refs = document.querySelectorAll("a.footnote-ref");
    if (!refs.length) return;

    var dialog = document.createElement("dialog");
    dialog.className = "ife-note";
    // Nom de la fenêtre : « Note 2 ». Description : le texte de la note, lu dès l'ouverture,
    // alors que le focus est sur la croix.
    dialog.setAttribute("aria-labelledby", "ife-note-title");
    dialog.setAttribute("aria-describedby", "ife-note-text");
    dialog.innerHTML =
      '<p class="ife-note__number" id="ife-note-title"></p>' +
      '<div class="ife-note__text" id="ife-note-text"></div>' +
      '<button type="button" class="ife-note__close" aria-label="' + t("Fermer la note", "Close the note") + '" autofocus>' +
      '<i class="bi bi-x-lg" aria-hidden="true"></i></button>';
    document.body.appendChild(dialog);

    var title = dialog.querySelector(".ife-note__number");
    var text = dialog.querySelector(".ife-note__text");
    var opener = null;

    function open(button, note) {
      opener = button;
      title.innerHTML = '<span class="visually-hidden">Note </span>' + button.dataset.number;
      text.innerHTML = "";
      Array.prototype.forEach.call(note.children, function (child) {
        var copy = child.cloneNode(true);
        copy.querySelectorAll(".footnote-back").forEach(function (back) { back.remove(); });
        copy.removeAttribute("id");
        text.appendChild(copy);
      });
      dialog.showModal();
    }

    dialog.querySelector(".ife-note__close").addEventListener("click", function () {
      dialog.close();
    });
    // Clic sur le fond, en dehors de la fenêtre.
    dialog.addEventListener("click", function (event) {
      if (event.target === dialog) dialog.close();
    });
    dialog.addEventListener("close", function () {
      if (opener) opener.focus();
    });

    refs.forEach(function (ref) {
      var note = document.getElementById(decodeURIComponent(ref.hash.slice(1)));
      if (!note) return;
      var number = ref.textContent.trim();
      var button = document.createElement("button");
      button.type = "button";
      button.className = "ife-note-ref";
      button.dataset.number = number;
      button.setAttribute("aria-haspopup", "dialog");
      button.innerHTML = '<span class="visually-hidden">Note </span>' + number;
      button.addEventListener("click", function () { open(button, note); });
      ref.replaceWith(button);
    });
    document.documentElement.classList.add("ife-notes-modal");
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
