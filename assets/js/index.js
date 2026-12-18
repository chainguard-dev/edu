import "./snippets.js";
import "./titles.js";
import "./copypage.js";
import "./feedback-widget.js";
import "./righthand.js";

// Matches $MobileLayoutWidth in assets/scss/common/_breakpoints.scss.
const PHONE_QUERY = "(max-width: 672px)";

(() => {
  const hideKapaButtonOnMobile = () => {
    const host = document.getElementById("kapa-widget-container");
    if (!host || !host.shadowRoot) return false;
    const style = document.createElement("style");
    style.textContent = `@media ${PHONE_QUERY} { #kapa-button { display: none !important; } }`;
    host.shadowRoot.appendChild(style);
    return true;
  };
  if (hideKapaButtonOnMobile()) return;
  const observer = new MutationObserver(() => {
    if (hideKapaButtonOnMobile()) observer.disconnect();
  });
  observer.observe(document.documentElement, {
    childList: true,
    subtree: true,
  });
})();

(() => {
  const drawer = document.getElementById("offcanvasDoks");
  const sidebar = drawer.querySelector("#sidebar-default");
  const menu = drawer.querySelector(".offcanvas-body");
  const phone = window.matchMedia(PHONE_QUERY);

  // Bootstrap can only close the menu cleanly once it has finished opening.
  drawer.addEventListener("shown.bs.offcanvas", () => {
    if (!phone.matches) drawer.querySelector(".offcanvas-close").click();
  });

  const current = [...sidebar.querySelectorAll(".sidebar-item-active")].at(-1);
  if (!current) return;

  const scrollToCurrent = () => {
    if (phone.matches) menu.scrollTop = current.offsetTop - 200;
    else sidebar.scrollTop = current.offsetTop - 300;
  };
  scrollToCurrent();
  phone.addEventListener("change", scrollToCurrent);
})();
