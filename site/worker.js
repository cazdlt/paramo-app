const STYLES = `
  :root {
    --canvas: #EFF2EE;
    --surface: #F8FAF7;
    --surface-muted: #E4E9E2;
    --ink: #161F1B;
    --ink-secondary: #485650;
    --ink-tertiary: #6C7B74;
    --accent: #2C463B;
    --border: rgba(22, 31, 27, 0.08);
  }
  @media (prefers-color-scheme: dark) {
    :root {
      --canvas: #101613;
      --surface: #18211D;
      --surface-muted: #202B26;
      --ink: #E8EEEA;
      --ink-secondary: #B1BEB7;
      --ink-tertiary: #819289;
      --accent: #9CC2B0;
      --border: rgba(232, 238, 234, 0.09);
    }
  }
  * { box-sizing: border-box; }
  html, body {
    margin: 0;
    padding: 0;
    background: var(--canvas);
    color: var(--ink);
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
    line-height: 1.6;
    -webkit-font-smoothing: antialiased;
  }
  .wrap {
    max-width: 720px;
    margin: 0 auto;
    padding: 40px 20px 64px;
  }
  header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 16px;
    margin-bottom: 28px;
  }
  .brand {
    display: inline-flex;
    align-items: center;
    gap: 10px;
    text-decoration: none;
    color: var(--ink);
    font-weight: 600;
    font-size: 16px;
    letter-spacing: -0.01em;
  }
  .dot {
    width: 12px;
    height: 12px;
    border-radius: 999px;
    background: var(--accent);
    display: inline-block;
  }
  nav {
    display: inline-flex;
    gap: 8px;
  }
  nav a {
    font-size: 13px;
    font-weight: 500;
    color: var(--ink-secondary);
    text-decoration: none;
    padding: 5px 11px;
    border-radius: 999px;
    border: 1px solid var(--border);
    background: var(--surface);
  }
  nav a.active {
    color: var(--canvas);
    background: var(--accent);
    border-color: transparent;
  }
  main {
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: 20px;
    padding: 32px 28px;
  }
  h1 {
    font-size: 28px;
    line-height: 1.25;
    letter-spacing: -0.02em;
    margin: 0 0 8px;
  }
  .meta {
    font-size: 13px;
    color: var(--ink-tertiary);
    margin: 0 0 24px;
  }
  h2 {
    font-size: 17px;
    letter-spacing: -0.01em;
    margin: 28px 0 10px;
    color: var(--ink);
  }
  p, li {
    font-size: 15px;
    color: var(--ink-secondary);
  }
  ul {
    padding-left: 20px;
    margin: 8px 0 0;
  }
  li { margin-bottom: 8px; }
  code {
    font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    font-size: 13px;
    background: var(--surface-muted);
    color: var(--ink);
    padding: 2px 6px;
    border-radius: 6px;
  }
  a.link {
    color: var(--accent);
    text-decoration: underline;
    text-underline-offset: 2px;
  }
  .pill-row {
    display: flex;
    flex-wrap: wrap;
    gap: 10px;
    margin-top: 20px;
  }
  .btn {
    display: inline-block;
    text-decoration: none;
    font-size: 14px;
    font-weight: 600;
    padding: 10px 18px;
    border-radius: 999px;
    background: var(--accent);
    color: var(--canvas);
  }
  .btn.secondary {
    background: var(--surface-muted);
    color: var(--ink);
  }
  footer {
    margin-top: 24px;
    font-size: 13px;
    color: var(--ink-tertiary);
    text-align: center;
  }
  @media (max-width: 520px) {
    main { padding: 24px 18px; }
    h1 { font-size: 24px; }
  }
`;

function page(lang, title, activeNav, bodyHtml) {
  return `<!doctype html>
<html lang="${lang}">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${title}</title>
  <style>${STYLES}</style>
</head>
<body>
  <div class="wrap">
    <header>
      <a class="brand" href="/"><span class="dot" aria-hidden="true"></span><span>Páramo</span></a>
      <nav aria-label="Language">
        <a href="/privacy"${activeNav === "es" ? ' class="active"' : ""}>ES</a>
        <a href="/privacy/en"${activeNav === "en" ? ' class="active"' : ""}>EN</a>
      </nav>
    </header>
    <main>${bodyHtml}</main>
    <footer>ZDLT Labs &middot; <code>com.kolibrika.paramo</code></footer>
  </div>
</body>
</html>`;
}

const HOME_HTML = page(
  "es",
  "Páramo — Bienestar digital local",
  "",
  `<h1>Páramo</h1>
  <p class="meta">Por ZDLT Labs &middot; Android &middot; 100 % local y sin anuncios</p>
  <p>Páramo te invita a tomar una pausa breve y respirar antes de abrir las aplicaciones que eliges monitorear, con límites de tiempo opcionales por sesión.</p>
  <p>Toda la configuración y las estadísticas se procesan exclusivamente en tu dispositivo. La versión de producción ni siquiera solicita el permiso <code>INTERNET</code>.</p>
  <div class="pill-row">
    <a class="btn" href="/privacy">Política de Privacidad (ES)</a>
    <a class="btn secondary" href="/privacy/en">Privacy Policy (EN)</a>
  </div>`
);

const PRIVACY_ES_HTML = page(
  "es",
  "Política de Privacidad — Páramo",
  "es",
  `<h1>Política de Privacidad</h1>
  <p class="meta">Páramo (<code>com.kolibrika.paramo</code>) &middot; Desarrollada por ZDLT Labs &middot; Última actualización: 21 de diciembre de 2026</p>
  <p>Páramo es una aplicación de bienestar digital desarrollada por ZDLT Labs. Funciona de manera 100 % local en tu dispositivo y ni siquiera solicita el permiso <code>INTERNET</code> en su versión de producción.</p>

  <h2>Datos que no recopilamos</h2>
  <ul>
    <li>No recopilamos, transmitimos, almacenamos en servidores externos ni compartimos información personal, identificadores de dispositivo, historial de navegación, contraseñas ni contenido de pantalla.</li>
    <li>No utilizamos SDKs de analítica de terceros, rastreadores ni publicidad.</li>
  </ul>

  <h2>Permisos del sistema y su uso local</h2>
  <ul>
    <li><strong>Acceso de uso (<code>PACKAGE_USAGE_STATS</code>):</strong> se utiliza únicamente en el dispositivo para detectar qué aplicación está en primer plano (<code>UsageStatsManager.queryEvents()</code>) y mostrar la pantalla de pausa consciente cuando abres una app que tú seleccionaste.</li>
    <li><strong>Mostrar sobre otras apps (<code>SYSTEM_ALERT_WINDOW</code>):</strong> permite mostrar las pantallas de pausa o tiempo agotado y el recordatorio flotante discreto al cambiar de app durante una sesión activa.</li>
    <li><strong>Lista de aplicaciones lanzables (<code>&lt;queries&gt;</code>, sin <code>QUERY_ALL_PACKAGES</code>):</strong> se consulta localmente mediante <code>ACTION_MAIN</code> + <code>CATEGORY_LAUNCHER</code> únicamente para poblar el selector de apps que decides monitorear.</li>
    <li><strong>Servicio en primer plano (<code>FOREGROUND_SERVICE_SPECIAL_USE</code>), Notificaciones opcionales (<code>POST_NOTIFICATIONS</code>), Alarmas exactas opcionales (<code>SCHEDULE_EXACT_ALARM</code>) y Arranque (<code>RECEIVE_BOOT_COMPLETED</code>):</strong> mantienen el servicio ligero de monitoreo iniciado por ti, muestran el temporizador de la sesión activa si activas las notificaciones, disparan el recordatorio al finalizar el tiempo y reanudan el monitoreo tras reiniciar el dispositivo.</li>
  </ul>

  <h2>Almacenamiento local</h2>
  <p>Tu lista de aplicaciones seleccionadas, configuración de pausas (<code>monitor_config.json</code> y preferencias locales) y estadísticas de sesiones (base SQLite local <code>mindful_stats.db</code>) se guardan exclusivamente en tu dispositivo, con el respaldo automático en la nube desactivado (<code>android:allowBackup="false"</code>). Puedes borrar las estadísticas desde Ajustes o eliminar todos los datos desinstalando la aplicación.</p>

  <h2>Cambios a esta política</h2>
  <p>Si en una versión futura cambia la forma en que la aplicación maneja información o permisos, actualizaremos esta página y su fecha de modificación.</p>

  <h2>Contacto</h2>
  <p>Si tienes dudas sobre esta política de privacidad, escribe a <a class="link" href="mailto:zdlt.kolibrika@gmail.com">zdlt.kolibrika@gmail.com</a>.</p>`
);

const PRIVACY_EN_HTML = page(
  "en",
  "Privacy Policy — Páramo",
  "en",
  `<h1>Privacy Policy</h1>
  <p class="meta">Páramo (<code>com.kolibrika.paramo</code>) &middot; Developed by ZDLT Labs &middot; Last updated: December 21, 2026</p>
  <p>Páramo is a digital wellbeing app developed by ZDLT Labs. It operates 100% locally on your device and does not even request the <code>INTERNET</code> permission in its release build.</p>

  <h2>Data we do not collect</h2>
  <ul>
    <li>We do not collect, transmit, store on external servers, or share personal information, device identifiers, browsing history, passwords, or screen content.</li>
    <li>We do not use third-party analytics SDKs, trackers, or advertising.</li>
  </ul>

  <h2>System permissions and local use</h2>
  <ul>
    <li><strong>Usage access (<code>PACKAGE_USAGE_STATS</code>):</strong> used solely on-device to detect which app is in the foreground (<code>UsageStatsManager.queryEvents()</code>) so the mindful pause screen can appear when you open an app you selected.</li>
    <li><strong>Display over other apps (<code>SYSTEM_ALERT_WINDOW</code>):</strong> used to display the pause and time-expired overlays, plus the brief non-interactive floating pill reminder when switching apps during an active session.</li>
    <li><strong>Launchable apps list (<code>&lt;queries&gt;</code>, no <code>QUERY_ALL_PACKAGES</code>):</strong> queried locally via <code>ACTION_MAIN</code> + <code>CATEGORY_LAUNCHER</code> solely to populate the selector of apps you choose to monitor.</li>
    <li><strong>Foreground service (<code>FOREGROUND_SERVICE_SPECIAL_USE</code>), optional Notifications (<code>POST_NOTIFICATIONS</code>), optional Exact alarms (<code>SCHEDULE_EXACT_ALARM</code>), and Boot completed (<code>RECEIVE_BOOT_COMPLETED</code>):</strong> keep the lightweight user-initiated monitoring service running, display the remaining session countdown notification if enabled, trigger the reminder when your selected time limit ends, and resume monitoring after a device reboot.</li>
  </ul>

  <h2>Local storage</h2>
  <p>Your selected apps list, pause settings (<code>monitor_config.json</code> and local preferences), and session statistics (local SQLite database <code>mindful_stats.db</code>) stay exclusively on your device, with automatic cloud backup disabled (<code>android:allowBackup="false"</code>). You can clear statistics anytime from Settings or delete all data by uninstalling the app.</p>

  <h2>Changes to this policy</h2>
  <p>If a future version changes how the app handles data or permissions, we will update this page and its effective date.</p>

  <h2>Contact</h2>
  <p>If you have questions about this privacy policy, email <a class="link" href="mailto:zdlt.kolibrika@gmail.com">zdlt.kolibrika@gmail.com</a>.</p>`
);

const NOT_FOUND_HTML = page(
  "es",
  "No encontrado — Páramo",
  "",
  `<h1>404</h1>
  <p>Esta página no existe.</p>
  <div class="pill-row">
    <a class="btn" href="/privacy">Ir a Política de Privacidad</a>
  </div>`
);

const SECURITY_HEADERS = {
  "content-type": "text/html; charset=utf-8",
  "cache-control": "public, max-age=3600",
  "x-content-type-options": "nosniff",
  "referrer-policy": "no-referrer",
  "content-security-policy": "default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'",
};

export default {
  async fetch(request) {
    if (request.method !== "GET" && request.method !== "HEAD") {
      return new Response("Method Not Allowed", {
        status: 405,
        headers: { allow: "GET, HEAD" },
      });
    }

    const url = new URL(request.url);
    const path = url.pathname.replace(/\/+$/, "") || "/";

    let body;
    let status = 200;

    if (path === "/") {
      body = HOME_HTML;
    } else if (path === "/privacy") {
      body = PRIVACY_ES_HTML;
    } else if (path === "/privacy/en" || path === "/en/privacy") {
      body = PRIVACY_EN_HTML;
    } else {
      body = NOT_FOUND_HTML;
      status = 404;
    }

    return new Response(request.method === "HEAD" ? null : body, {
      status,
      headers: SECURITY_HEADERS,
    });
  },
};
