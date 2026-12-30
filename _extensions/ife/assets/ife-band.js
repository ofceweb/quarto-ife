// Bande commune de l'IFE : remplace, au chargement de la page, l'en-tête et le
// pied de page écrits au rendu par ceux de ce fichier, servi par le site en
// /assets/ife-band.js. Une modification atteint ainsi toutes les pages sans
// nouveau rendu. Si ce fichier ne répond pas, la page garde sa bande écrite au
// rendu, qui sert de repli. Voir docs/injection-bande.md.
//
// Source de /assets/ife-band.js : scripts/build-assets.sh y place le fragment
// tiré de html/header.html et html/footer.html.
(function () {
  "use strict";

  var FRAGMENT = String.raw`
<header class="ife-chrome ife-header" lang="fr">
  <div class="ife-chrome__inner">
    <a class="ife-lockup" href="/" aria-label="IFE, Institut Français d’Économie — Accueil">
      <img class="ife-lockup__logo" src="/assets/img/IFE_Institut_logo_anthrancite.svg" alt=""/>
    </a>
    <button type="button" class="ife-nav-toggle" aria-controls="ife-header-menu" aria-expanded="false" aria-label="Ouvrir le menu">
      <i class="bi bi-list" aria-hidden="true"></i>
    </button>
    <div class="ife-header__end" id="ife-header-menu">
    <div class="ife-header__top">
<!-- Champ de recherche (partial ife-search.html) retiré tant que le moteur de recherche
     du site n'existe pas : il revient avec lui, avec le filtre header/search.lua
     d'ife-website. -->
      <div class="ife-brand-btns">
        <a class="ife-brand-btn ife-brand-btn--ofce" href="https://www.ofce.fr/" target="_blank" rel="noopener noreferrer">
<!--          <i class="bi bi-box-arrow-up-right" aria-hidden="true"></i> -->
          <span class="ife-brand-btn__logo" aria-hidden="true"></span>
          <span class="visually-hidden">Site de l’OFCE (nouvelle fenêtre)</span>
        </a>
        <a class="ife-brand-btn ife-brand-btn--cepii" href="https://www.cepii.fr/" target="_blank" rel="noopener noreferrer">
<!--          <i class="bi bi-box-arrow-up-right" aria-hidden="true"></i> -->
          <span class="ife-brand-btn__logo" aria-hidden="true"></span>
          <span class="visually-hidden">Site du CEPII (nouvelle fenêtre)</span>
        </a>
      </div>
      <div class="ife-header__meta">
      <ul class="ife-social" aria-label="Contact et réseaux sociaux">
        <li><a href="https://bsky.app/profile/ife-eco.bsky.social" target="_blank" rel="noopener noreferrer">
          <img src="/assets/img/bluesky_icon.svg" alt="Bluesky" />
          <span class="visually-hidden"> (nouvelle fenêtre)</span>
        </a></li>
        <li><a href="https://www.linkedin.com/company/ife-eco/" target="_blank" rel="noopener noreferrer">
          <img src="/assets/img/linkedin_icon.svg" alt="LinkedIn" />
          <span class="visually-hidden"> (nouvelle fenêtre)</span>
        </a></li>
<!-- Facebook : icône de la maquette. Renseigner href, puis retirer ce commentaire.
        <li><a href="URL_DE_LA_PAGE_FACEBOOK" target="_blank" rel="noopener noreferrer">
          <img src="/assets/img/facebook_icon.svg" alt="Facebook" />
          <span class="visually-hidden"> (nouvelle fenêtre)</span>
        </a></li>
-->
        <li><a href="https://www.youtube.com/@IFE-eco" target="_blank" rel="noopener noreferrer">
          <img src="/assets/img/youtube_icon.svg" alt="YouTube" />
          <span class="visually-hidden"> (nouvelle fenêtre)</span>
        </a></li>
<!-- Flux RSS : icône de la maquette. Renseigner href, puis retirer ce commentaire.
        <li><a href="URL_DU_FLUX_RSS">
          <img src="/assets/img/rss_icon.svg" alt="Flux RSS" />
        </a></li>
-->
        <li><a href="mailto:contact@ife.eco">
          <img src="/assets/img/envelope_icon.svg" alt="Écrire à contact@ife.eco" />
        </a></li>
      </ul>
      <nav class="ife-lang" aria-label="Choix de la langue">
        <a class="ife-lang__current" href="/" lang="fr" hreflang="fr">FR</a>
        <span class="ife-lang__sep" aria-hidden="true"> / </span>
        <span class="ife-lang__other" lang="en">EN <span class="visually-hidden">(Coming soon)</span></span>
      </nav>
      </div>
    </div>
    <nav class="ife-nav" aria-label="Menu principal">
      <ul class="ife-nav__list">
        <li class="ife-nav__item">
          <button type="button" class="ife-btn ife-btn--menu-principal" aria-expanded="false" aria-controls="ife-subnav-publications"><i class="bi bi-chevron-down" aria-hidden="true"></i>Publications</button>
          <div class="ife-subnav ife-subnav--publications" id="ife-subnav-publications" hidden>
            <div class="ife-subnav__inner">
              <div class="ife-subnav__cols">
                <ul class="ife-subnav__col">
                  <li><a class="ife-subnav__cat" href="/blog/fr/"><span class="ife-badge ife-badge--blog"><span class="ife-badge__label">Blog</span></span><span class="ife-subnav__desc">Analyse
accessible d’une question</span></a></li>
                  <li><a class="ife-subnav__cat" href="/blog/fr/?type=Ecograph"><span class="ife-badge ife-badge--ecograph"><span class="ife-badge__label">Ecograph</span></span><span class="ife-subnav__desc">Un
graphique qui vaut mille mots</span></a></li>
                </ul>
                <ul class="ife-subnav__col">
                  <li><a class="ife-subnav__cat" href="/ofce/publications/policy.html"><span class="ife-badge ife-badge--policy"><span class="ife-badge__label">Policy
brief</span></span><span class="ife-subnav__desc">Analyse et évaluation
de politiques publiques</span></a></li>
                  <li><a class="ife-subnav__cat" href="https://www.cepii.fr/CEPII/fr/publications/lettreIFE.asp" target="_blank" rel="noopener noreferrer"><span class="ife-badge ife-badge--lettre"><span class="ife-badge__label">Lettre
de l’IFE</span></span><span class="ife-subnav__desc">Analyse et
évaluation de politiques
publiques</span><span class="visually-hidden"> (nouvelle fenêtre)</span></a></li>
                </ul>
                <ul class="ife-subnav__col">
                  <li><a class="ife-subnav__cat" href="/ofce/publications/working_papers.html"><span class="ife-badge ife-badge--working"><span class="ife-badge__label">Working
paper</span></span><span class="ife-subnav__desc">Travail scientifique
approfondi</span></a></li>
                  <li><a class="ife-subnav__cat" href="/ofce/publications/revue.html"><span class="ife-badge ife-badge--revue"><span class="ife-badge__label">Revue
de l’IFE</span></span><span class="ife-subnav__desc">Collection
d’articles, revus par les pairs</span></a></li>
                  <li><a class="ife-subnav__cat" href="/ofce/publications/rapports.html"><span class="ife-badge ife-badge--rapport"><span class="ife-badge__label">Études
et rapports</span></span><span class="ife-subnav__desc">Étude
approfondie sur un sujet ciblé</span></a></li>
                </ul>
              </div>
            </div>
          </div>
        </li>
        <li class="ife-nav__item">
          <button type="button" class="ife-btn ife-btn--menu-principal" aria-expanded="false" aria-controls="ife-subnav-previsions"><i class="bi bi-chevron-down" aria-hidden="true"></i>Prévisions</button>
          <div class="ife-subnav ife-subnav--previsions" id="ife-subnav-previsions" hidden>
            <div class="ife-subnav__inner">
              <p class="ife-subnav__intro">Analyse et évaluation de
politiques publiques :</p>
              <div class="ife-subnav__cols">
                <ul class="ife-subnav__col">
                  <li><a class="ife-subnav__cat" href="/ofce/prev/derniere/"><span class="ife-badge ife-badge--prevision"><span class="ife-badge__label">Prévision
internationale</span></span></a></li>
                  <li><a class="ife-subnav__link" href="/ofce/indic_prev/prevision.html">Anciennes
prévisions</a></li>
                </ul>
                <ul class="ife-subnav__col">
                  <li><a class="ife-subnav__cat" href="/ofce/nowcast/"><span class="ife-badge ife-badge--prevision"><span class="ife-badge__label">Nowcast</span></span><span class="ife-subnav__desc">Prévisions
de la croissance trimestrielle du PIB français</span></a></li>
                </ul>
              </div>
            </div>
          </div>
        </li>
        <li class="ife-nav__item">
          <button type="button" class="ife-btn ife-btn--menu-principal" aria-expanded="false" aria-controls="ife-subnav-ressources"><i class="bi bi-chevron-down" aria-hidden="true"></i>Ressources</button>
          <div class="ife-subnav ife-subnav--ressources" id="ife-subnav-ressources" hidden>
            <div class="ife-subnav__inner">
              <ul class="ife-subnav__links">
                <li><a class="ife-btn ife-btn--sous-menu" href="/#nos-outils">Outils</a></li>
                <li><a class="ife-btn ife-btn--sous-menu" href="/#nos-bases-de-donnees">Bases
de données</a></li>
              </ul>
            </div>
          </div>
        </li>
        <li class="ife-nav__item">
          <button type="button" class="ife-btn ife-btn--menu-principal" aria-expanded="false" aria-controls="ife-subnav-ife"><i class="bi bi-chevron-down" aria-hidden="true"></i>L’IFE</button>
          <div class="ife-subnav ife-subnav--ife" id="ife-subnav-ife" hidden>
            <div class="ife-subnav__inner">
              <ul class="ife-subnav__links">
                <li><a class="ife-btn ife-btn--sous-menu" href="/ife/qui_sommes_nous.html">Qui
sommes-nous ?</a></li>
                <li><a class="ife-btn ife-btn--sous-menu" href="/ife/qui_sommes_nous.html">Contact
et adresse</a></li>
              </ul>
            </div>
          </div>
        </li>
        <li class="ife-nav__item">
          <button type="button" class="ife-btn ife-btn--menu-principal" aria-expanded="false" aria-controls="ife-subnav-evenements"><i class="bi bi-chevron-down" aria-hidden="true"></i>Évènements</button>
          <div class="ife-subnav ife-subnav--evenements" id="ife-subnav-evenements" hidden>
            <div class="ife-subnav__inner">
              <ul class="ife-subnav__links">
                <li><a class="ife-btn ife-btn--sous-menu" href="/#notre-actualite">Agenda</a></li>
              </ul>
            </div>
          </div>
        </li>
      </ul>
    </nav>    </div>
  </div>
</header><footer class="ife-chrome ife-footer" lang="fr">
  <div class="ife-chrome__inner">
    <a class="ife-lockup" href="/" aria-label="IFE, Institut Français d’Économie — Accueil">
      <img class="ife-lockup__logo" src="/assets/img/IFE_Institut_logo_anthrancite.svg" alt="" />
    </a>
    <div class="ife-footer__end">
      <div class="ife-brand-btns">
        <a class="ife-brand-btn ife-brand-btn--ofce" href="https://www.ofce.fr/" target="_blank" rel="noopener noreferrer">
<!--          <i class="bi bi-box-arrow-up-right" aria-hidden="true"></i> -->
          <span class="ife-brand-btn__logo" aria-hidden="true"></span>
          <span class="visually-hidden">Site de l’OFCE (nouvelle fenêtre)</span>
        </a>
        <a class="ife-brand-btn ife-brand-btn--cepii" href="https://www.cepii.fr/" target="_blank" rel="noopener noreferrer">
<!--          <i class="bi bi-box-arrow-up-right" aria-hidden="true"></i> -->
          <span class="ife-brand-btn__logo" aria-hidden="true"></span>
          <span class="visually-hidden">Site du CEPII (nouvelle fenêtre)</span>
        </a>
      </div>
      <nav class="ife-footer__legal" aria-label="Liens légaux">
        <ul>
          <li><a href="/legal/cookies.html">Cookies</a></li>
          <li><a href="/legal/mentions_legales.html">Mentions légales</a></li>
          <li><a href="/legal/conditions_generales.html">Conditions générales</a></li>
          <li><a href="/legal/plan_du_site.html">Plan du site</a></li>
          <li><a href="https://www.sciencespo.fr/fr/accessibilite/" target="_blank" rel="noopener noreferrer">Accessibilité : en cours d’audit<span class="visually-hidden"> (nouvelle fenêtre)</span></a></li>
          <li><a href="/ife/qui_sommes_nous.html">Contact</a></li>
        </ul>
      </nav>
    </div>
  </div>
</footer>`;

  // Logo de la marque, lu sur <body> (classe posée par brand.lua). La bande
  // commune porte le logo de l'IFE ; une page IFE|OFCE ou IFE|CEPII garde le sien.
  var LOGOS = {
    ofce: "/assets/img/IFE-OFCE_logo_anthracite.svg",
    cepii: "/assets/img/IFE-CEPII_logo_anthracite.svg"
  };

  function brandLogo() {
    for (var brand in LOGOS) {
      if (document.body.classList.contains("ife-brand--" + brand)) return LOGOS[brand];
    }
    return null;
  }

  // Bande écrite au rendu, ou accroche posée sur une page figée.
  function target(part) {
    return document.querySelector(part + ".ife-" + part) ||
      document.querySelector('[data-ife-band="' + part + '"]');
  }

  function inject() {
    var fragment = new DOMParser().parseFromString(FRAGMENT, "text/html");
    var header = fragment.querySelector("header.ife-header");
    var footer = fragment.querySelector("footer.ife-footer");
    if (!header || !footer) return;

    var logo = brandLogo();
    if (logo) {
      [header, footer].forEach(function (part) {
        var img = part.querySelector(".ife-lockup__logo");
        if (img) img.setAttribute("src", logo);
      });
    }

    var oldHeader = target("header");
    var oldFooter = target("footer");
    // Liens de langue propres à la page (métadonnée ife-lang-links) : ils restent.
    var pageLang = oldHeader && oldHeader.querySelector("nav.ife-lang[data-page-links]");
    var bandLang = header.querySelector("nav.ife-lang");
    if (pageLang && bandLang) bandLang.replaceWith(document.adoptNode(pageLang));
    if (oldHeader) oldHeader.replaceWith(document.adoptNode(header));
    if (oldFooter) oldFooter.replaceWith(document.adoptNode(footer));
  }

  // Bouton du menu mobile, tiré de html/nav-toggle.js par build-assets.sh.
  // Appelé après DOMContentLoaded, donc après le script de la page rendue, dont
  // il remplace le branchement ; il branche aussi le bouton d'une page figée.
  function bindMenu() {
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
  }

  function run() {
    try {
      inject();
      bindMenu();
    } catch (e) {
      // Repli silencieux : la bande écrite au rendu reste en place.
    }
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", run);
  } else {
    run();
  }
})();
