(function () {
  var langs = { "/": "en", "/es/": "es", "/pt/": "pt" };
  document.querySelectorAll(".lang-switch a").forEach(function (link) {
    link.addEventListener("click", function () {
      var lang = langs[link.getAttribute("href")];
      if (!lang) return;
      try {
        window.localStorage.setItem("paramo_lang", lang);
      } catch (e) {}
    });
  });
})();

(function () {
  var root = document.querySelector("[data-breath-demo]");
  if (!root) return;

  var trigger = root.querySelector("[data-breath-trigger]");
  var counter = root.querySelector("[data-breath-count]");
  var promptEl = root.querySelector("[data-breath-prompt]");
  var statusEl = root.querySelector("[data-breath-status]");
  var choices = root.querySelector("[data-breath-choices]");
  var ring = root.querySelector("[data-breath-ring]");
  var pillButtons = root.querySelectorAll("[data-session-min]");

  var txtStart = root.getAttribute("data-label-start") || "Probar pausa";
  var txtReset = root.getAttribute("data-label-reset") || "Repetir pausa";
  var txtStay = root.getAttribute("data-label-stay") || "Seguir presente";
  var txtInhale = root.getAttribute("data-prompt-inhale") || "Inhala despacio…";
  var txtExhale = root.getAttribute("data-prompt-exhale") || "Exhala con calma…";
  var txtDone = root.getAttribute("data-prompt-done") || "Elige cómo quieres continuar";
  var txtIdle = root.getAttribute("data-prompt-idle") || "Tómate un momento para respirar.";
  var txtClosed = root.getAttribute("data-status-closed") || "Elegiste seguir presente.";
  var txtSession = root.getAttribute("data-status-session") || "Sesión iniciada: {min} min";

  var duration = 5;
  var circumference = 2 * Math.PI * 66;
  var timerId = null;
  var state = "idle";

  if (ring) {
    ring.style.strokeDasharray = String(circumference);
    ring.style.strokeDashoffset = String(circumference);
  }

  function clearTimer() {
    if (timerId !== null) {
      window.clearInterval(timerId);
      timerId = null;
    }
  }

  function setProgress(fraction) {
    if (!ring) return;
    ring.style.strokeDashoffset = String(circumference * (1 - fraction));
  }

  function finishPause() {
    clearTimer();
    state = "done";
    root.setAttribute("data-state", "done");
    counter.textContent = "0";
    setProgress(1);
    promptEl.textContent = txtDone;
    trigger.textContent = txtStay;
    statusEl.textContent = "";
    choices.hidden = false;
  }

  function startPause() {
    clearTimer();
    state = "running";
    root.setAttribute("data-state", "running");
    choices.hidden = true;
    statusEl.textContent = "";
    var remaining = duration;
    counter.textContent = String(remaining);
    promptEl.textContent = txtInhale;
    trigger.textContent = txtStay;
    setProgress(0);

    var elapsed = 0;
    timerId = window.setInterval(function () {
      elapsed += 1;
      remaining = Math.max(0, duration - elapsed);
      counter.textContent = String(remaining);
      setProgress(elapsed / duration);
      if (remaining > 2) {
        promptEl.textContent = txtInhale;
      } else if (remaining > 0) {
        promptEl.textContent = txtExhale;
      }
      if (remaining <= 0) {
        finishPause();
      }
    }, 1000);
  }

  function resetToChoice(message) {
    clearTimer();
    state = "resolved";
    root.setAttribute("data-state", "resolved");
    choices.hidden = true;
    counter.textContent = "5";
    setProgress(0);
    promptEl.textContent = txtIdle;
    trigger.textContent = txtReset;
    statusEl.textContent = message;
  }

  trigger.addEventListener("click", function () {
    if (state === "idle" || state === "resolved") {
      startPause();
    } else {
      resetToChoice(txtClosed);
    }
  });

  pillButtons.forEach(function (btn) {
    btn.addEventListener("click", function () {
      var mins = btn.getAttribute("data-session-min") || "5";
      resetToChoice(txtSession.replace("{min}", mins));
    });
  });
})();
