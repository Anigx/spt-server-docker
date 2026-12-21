(() => {
  "use strict";

  // Mobile navigation toggle
  const navToggle = document.getElementById("navToggle");
  const primaryNav = document.getElementById("primaryNav");

  if (navToggle && primaryNav) {
    navToggle.addEventListener("click", () => {
      const open = primaryNav.classList.toggle("open");
      navToggle.setAttribute("aria-expanded", String(open));
      navToggle.setAttribute("aria-label", open ? "Menü schließen" : "Menü öffnen");
    });

    primaryNav.addEventListener("click", (event) => {
      if (event.target.closest("a")) {
        primaryNav.classList.remove("open");
        navToggle.setAttribute("aria-expanded", "false");
      }
    });
  }

  // Copy-to-clipboard buttons
  async function copyText(text) {
    if (navigator.clipboard && window.isSecureContext) {
      await navigator.clipboard.writeText(text);
      return;
    }
    const area = document.createElement("textarea");
    area.value = text;
    area.setAttribute("readonly", "");
    area.style.position = "fixed";
    area.style.opacity = "0";
    document.body.appendChild(area);
    area.select();
    document.execCommand("copy");
    document.body.removeChild(area);
  }

  document.querySelectorAll(".copy-btn").forEach((button) => {
    button.addEventListener("click", async () => {
      let text = button.getAttribute("data-copy");
      const targetSelector = button.getAttribute("data-copy-target");
      if (targetSelector) {
        const target = document.querySelector(targetSelector);
        if (target) text = target.textContent;
      }
      if (!text) return;

      const original = button.textContent;
      try {
        await copyText(text);
        button.textContent = "Kopiert!";
        button.classList.add("copied");
      } catch {
        button.textContent = "Fehler";
      }
      window.setTimeout(() => {
        button.textContent = original;
        button.classList.remove("copied");
      }, 1800);
    });
  });
})();
