// Theme and date helpers for the CV. Each language has its own page.
(function () {
  "use strict";

  var root = document.documentElement;

  var today = new Date();
  document.querySelectorAll("[data-years-since]").forEach(function (el) {
    var parts = el.dataset.yearsSince.split("-");
    var months = (today.getFullYear() - Number(parts[0])) * 12 + today.getMonth() - (Number(parts[1]) - 1);
    el.textContent = Math.floor(months / 12);
  });

  var yearEl = document.getElementById("current-year");
  if (yearEl) yearEl.textContent = today.getFullYear();

  var themeToggle = document.getElementById("theme-toggle");
  if (!themeToggle) return;

  themeToggle.addEventListener("click", function () {
    var dark = root.dataset.theme === "dark" ||
      (!root.dataset.theme && window.matchMedia("(prefers-color-scheme: dark)").matches);
    var next = dark ? "light" : "dark";
    root.dataset.theme = next;
    try {
      localStorage.setItem("cv-theme", next);
    } catch (e) {
      /* Private windows may refuse; the choice then lasts for this visit only. */
    }
  });
})();
