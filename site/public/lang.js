(function () {
  if (window.location.pathname !== "/") return;
  var stored = null;
  try {
    stored = window.localStorage.getItem("paramo_lang");
  } catch (e) {}
  var targets = { es: "/es/", pt: "/pt/" };
  if (stored) {
    if (targets[stored]) window.location.replace(targets[stored]);
    return;
  }
  var ua = navigator.userAgent || "";
  if (navigator.webdriver || /bot|crawl|spider|slurp|mediapartners|lighthouse/i.test(ua)) return;
  var prefs = navigator.languages && navigator.languages.length ? navigator.languages : [navigator.language || ""];
  for (var i = 0; i < prefs.length; i += 1) {
    var code = String(prefs[i] || "").toLowerCase().slice(0, 2);
    if (code === "en") return;
    if (targets[code]) {
      window.location.replace(targets[code]);
      return;
    }
  }
})();
