// Mobile : header et bandes collées dessous, les unes sous les autres (menu d'un
// sous-site, sommaire d'un article, filtres d'un listing). Tous disparaissent quand on
// descend, et reviennent dès qu'on remonte. Ils restent visibles si le menu du header
// ou une fenêtre d'une bande est ouvert, ou si le focus y est.
// Styles : `layout/_sticky-bar.scss`.
//
// Usage, au chargement de la page : window.ifeStickyBar(bande), une fois par bande.
// Le script peut être chargé par plusieurs composants : il ne s'installe qu'une fois.
(function () {
  if (window.ifeStickyBar) return;
  // Même seuil que $ife-bp-nav (default.scss).
  var mobile = window.matchMedia("(max-width: 899.98px)");
  var root = document.documentElement;
  var bars = [];
  var observed = null;  // header suivi par l'observateur de hauteur
  var lastY = 0;
  // Hauteurs suivies en continu : une bande change de hauteur quand la page passe en
  // largeur mobile (menu replié), après coup, ou au chargement des polices.
  var observer = window.ResizeObserver ? new ResizeObserver(function () { setHeights(); }) : null;

  // Header relu à chaque fois : sur le site, la bande commune (`ife-band.js`) remplace
  // au chargement le header écrit au rendu par sa version en ligne.
  function header() {
    return document.querySelector("header.ife-header");
  }
  function headerHeight() {
    var el = header();
    return el ? el.offsetHeight : 0;
  }

  // Chaque bande se colle sous le header et sous les bandes qui la précèdent.
  function setHeights() {
    var el = header();
    if (observer && el !== observed) {
      if (observed) observer.unobserve(observed);
      if (el) observer.observe(el);
      observed = el;
    }
    var top = el ? el.offsetHeight : 0;
    root.style.setProperty("--ife-header-h", top + "px");
    bars.forEach(function (bar) {
      bar.style.setProperty("--ife-sticky-top", top + "px");
      bar.style.setProperty("--ife-bar-h", bar.offsetHeight + "px");
      top += bar.offsetHeight;
    });
  }
  function open() {
    var el = header();
    return Boolean(el && el.querySelector("[aria-expanded='true']")) ||
      bars.some(function (bar) { return bar.querySelector("dialog:modal"); });
  }
  function onScroll() {
    var y = window.scrollY;
    if (!mobile.matches || open()) {
      root.classList.remove("ife-bars-hidden");
    } else if (y > lastY + 4 && y > headerHeight()) {
      root.classList.add("ife-bars-hidden");
    } else if (y < lastY - 4) {
      root.classList.remove("ife-bars-hidden");
    }
    lastY = y;
  }
  function install() {
    lastY = window.scrollY;
    root.classList.add("ife-has-sticky-bar");
    window.addEventListener("scroll", onScroll, { passive: true });
    window.addEventListener("resize", setHeights);
    mobile.addEventListener("change", setHeights);
    // Le header remplacé après l'installation : l'observateur voit l'ancien sortir de la
    // page ; `load` rattrape un navigateur sans observateur.
    window.addEventListener("load", setHeights);
    document.addEventListener("focusin", function (event) {
      var el = header();
      var inside = (el && el.contains(event.target)) ||
        bars.some(function (bar) { return bar.contains(event.target); });
      if (inside) root.classList.remove("ife-bars-hidden");
      else requestAnimationFrame(function () { reveal(event.target); });
    });
  }
  // Élément qui reçoit le focus sous le header et les bandes (Maj+Tab : la page remonte
  // et les barres reviennent) : la page défile pour le montrer sous elles (RGAA 10.7).
  // Les barres couvrent un élément placé après elles dans la page ; leur hauteur
  // finale est celle du header et des bandes qui le précèdent, transition comprise.
  function reveal(el) {
    if (!mobile.matches || root.classList.contains("ife-bars-hidden")) return;
    var bottom = headerHeight();
    bars.forEach(function (bar) {
      if (bar.compareDocumentPosition(el) & Node.DOCUMENT_POSITION_FOLLOWING) bottom += bar.offsetHeight;
    });
    var top = el.getBoundingClientRect().top;
    var margin = 8;
    if (top < bottom + margin) window.scrollBy(0, top - bottom - margin);
  }

  window.ifeStickyBar = function (bar) {
    if (!bars.length) install();
    bar.classList.add("ife-sticky-bar");
    bars.push(bar);
    if (observer) observer.observe(bar);
    // Ordre de la page, quel que soit l'ordre des appels.
    bars.sort(function (a, b) {
      return a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING ? -1 : 1;
    });
    setHeights();
  };
})();
