ComfyUI Auth Server

A multi-user authentication server for ComfyUI with full proxy support, admin interface, and a file-sharing chat system.
🌟 Features
🔐 Authentication & Security

    Multi-user – Simultaneous management of multiple users

    Rate Limiting – Protection against brute-force attacks

    bcrypt Hashing – Securely stored passwords

    Session Management – Configurable timeouts per user

    IP Monitoring – Temporary blocking after failed login attempts

🖥️ Full Proxy Support

    URL Rewriting – All URLs are automatically rewritten to pass through the proxy

    WebSocket Proxy – Full support for ComfyUI WebSockets

    Streaming – Support for large files (up to 1GB)

    Nginx Auth – Support for Nginx Basic Authentication (global or per user)

💬 Chat System

    Real-time Communication – Chat between users and administrators

    File Sharing – Send and receive files (images, documents, etc.)

    Notifications – Alerts for new messages

    Typing Indicators – Shows when someone is typing

    Message History – Persistent message history

👨‍💼 Admin Interface

    Dashboard – Real‑time system status

    User Management – Add, edit, delete users

    Session Control – View and terminate active sessions

    Chat Management – Monitor and participate in user conversations

    Nginx Auth Configuration – Manage Nginx authentication settings

📋 Prerequisites

    Python 3.8 or higher

    One or more running ComfyUI instances

🚀 Installation

    Clone the repository
    bash

git clone https://github.com/yourusername/comfyui-auth-server.git
cd comfyui-auth-server

Install dependencies
bash

pip install tornado requests bcrypt

Create required directories
bash

mkdir -p chat_files static/css static/js templates

    Place the files

        auth_server.py in the root directory

        HTML templates in the templates/ folder

        main.js in static/js/

        styles.css in static/css/

⚙️ Configuration

The server uses a JSON configuration file (comfyui_auth_config.json) that is automatically created on first run.
Default users:

    user1 – Password: comfy.123 – URL: http://127.0.0.1:8188

    user2 – Password: comfy.123 – URL: http://10.129.131.12:8188

    Admin – Password: admin123

You can modify the configuration file directly or use the admin interface.
🏃 Running the Server
bash

python3 auth_server.py

The server will start two services:

    Auth Server – http://0.0.0.0:7861

    Admin Interface – http://0.0.0.0:8199/admin

🖱️ Usage
For Users

    Navigate to the auth server URL (e.g., http://your-server:7861)

    Log in with your username and password

    You will be automatically redirected to your assigned ComfyUI instance

    Use the chat button (bottom right) to communicate with administrators

    Attach files using the 📎 button

For Administrators

    Navigate to http://your-server:8199/admin

    Log in with the admin password (default: admin123)

    Use the dashboard to monitor system status

    Manage users, sessions, and Nginx authentication

    Use the chat tab to communicate with users and share files

📁 Project Structure
text

comfyui-auth-server/
├── auth_server.py              # Main server file
├── comfyui_auth_config.json    # Configuration file (auto-generated)
├── chat_files/                  # Uploaded chat files (auto-created)
├── static/
│   ├── css/
│   │   └── styles.css          # Styling
│   └── js/
│       └── main.js              # Client-side JavaScript
└── templates/
    ├── admin.html
    ├── admin_login.html
    ├── forced_logout.html
    ├── login.html
    ├── logout.html
    ├── session_expired.html
    ├── user_full.html
    └── waiting.html

🔧 Advanced Configuration
Nginx Authentication

You can enable Nginx Basic Authentication in two ways:

    Globally – Applies to all users

    Per user – Overrides global settings for specific users

Configure these settings in the admin interface under the Nginx Auth tab.
Auto-Enroll (direct IP routing)

When the auth server runs on the same host as the ComfyUI slots, it can attach
the shared `comfy-python` volume (read-only) and auto-discover every running
slot. Each slot writes `/data/python/comfy_instances/<id>.json` announcing its
live container IP every 30s (see the ComfyUI2 deploy repo, "Instance
self-registration"). The auth server:

    Scans that directory on an interval and keeps a registry of live instances.

    Routes each user straight to the slot's container IP (http://ip:port),
    skipping nginx, when the user's configured comfy_url hostname matches the
    announced slot id (or its ingress hostname).

    Falls back to the configured comfy_url whenever no matching live instance
    is found, so routing is never worse than before.

    Expires stale entries via a TTL (default 90s) so killed containers drop out
    automatically.

Discovery runs continuously: the `auto_enroll.enabled` flag records a
preference but does not gate it, so hostname-configured users keep their
container-IP routing (and Ready state, and WebSocket disconnect detection) even
when the toggle is off. The instance directory, scan interval and TTL remain
configurable in the admin panel, which also shows the discovered instances and
the effective per-user routing.
Session Timeouts

Each user can have a custom session timeout (in minutes).

    0 = infinite session

    Default: 60 minutes

Rate Limiting

    Max attempts: 5 failed logins

    Block time: 15 minutes

🛡️ Security Notes

    All passwords are hashed using bcrypt

    Rate limiting protects against brute‑force attacks

    Sessions are stored server‑side with secure cookies

    File uploads are automatically deleted after 24 hours

    Nginx Basic Authentication credentials are stored in plain text in the config file – use strong passwords

🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

    Fork the repository

    Create your feature branch (git checkout -b feature/AmazingFeature)

    Commit your changes (git commit -m 'Add some AmazingFeature')

    Push to the branch (git push origin feature/AmazingFeature)

    Open a Pull Request

📄 License

This project is licensed under the MIT License – see the LICENSE file for details.
📧 Contact

For questions or support, please open an issue on GitHub or contact the repository owner.

Made with ❤️ for the ComfyUI community

📜 Changelog

    2026-11-18 — WebDAV: streaming complet pentru upload/download, fără limita de 1GB
      - Cerere: WebDAV-ul „merge foarte greu si este foarte limitat" —
        dorea viteză cât permite rețeaua și transfer de fișiere fără
        limită de mărime.
      - Cauză: `WebDAVProxyHandler` punea `body=self.request.body`
        (tot uploadul era în RAM înainte de handler), aștepta
        `response.body` întreg înainte de a trimite clientului, avea
        `request_timeout=600` și se lovea de `MAX_BUFFER_SIZE=1GB`
        (client și server).
      - Fix: handlerul folosește `@tornado.web.stream_request_body`;
        `data_received()` trimite chunkurile printr-o coadă mărginită
        către un `body_producer` (backpressure, fără tamponare în
        memorie). Răspunsul folosește         `header_callback` + `streaming_callback`: statusul/header-tele
        upstream se aplică
        înainte de primul chunk, apoi chunkurile se scriu/flush-uiesc
        imediat. Limită de corp suprascrisă per-request
        (`set_max_body_size`), client HTTP dedicat cu limite de 8TiB,
        `request_timeout=0` (fără timeout total), păstrate auth-ul
        Basic, rewrite-ul Destination/Location și toate metodele
        WebDAV. Corpurile mici (PROPFIND/LOCK/PROPPATCH) rămân
        tamponate, dar nelimitate practic.
      - Config ingress: labelul Foundry din Dockerfile ridică
        `max_body_size_bytes` la 8796093022208 (8TiB) și
        `proxy_timeout_seconds` la 86400 pentru ambele porturi;
        efectul apare doar după rebuild/redeploy al imaginii.
        Timeoutul de proxy crește pentru toate rutele, nu doar WebDAV.
      - Verificare: `py_compile` OK; mock WebDAV pe 19080 + auth pe
        7862: OPTIONS 200/DAV, fără auth 401, PROPFIND 207 cu XML și
        header păstrat, PUT 3MB → 201 cu lungimea corectă, PUT 3MB
        către backend cu întârziere de 1s → client 1.26s
        (backpressure la upload), GET în două chunkuri la 1s →
        primul la 0.24s / al doilea la 1.24s (streaming real), PUT
        cu `Content-Length=1500000000` fără 413. Detalii în
        instructions.txt §13.
      - Activare: sync în /opt + restart din panoul admin pentru cod;
        rebuild/redeploy pentru labelul Dockerfile. Cum anulez:
        git revert + push + sync + restart/redeploy.

    2026-11-12 — Rută separată /llm/ pentru interfata llama.cpp (llama-server), cu setare llm_UI în panoul admin
      - Cerere: utilizatorul voia să acceseze interfata serverului LLM
        (llama.cpp, Qwen3.8-27B pe DGX Spark) prin serverul de
        autentificare, dar conturile test (user11/user12) aveau
        `comfy_url` aruncat către serverul LLM și vedeau doar pagina
        „ComfyUI is loading…/Disconnected" — proxy-ul ComfyUI așteaptă
        `/system_stats` care la llama-server nu există.
      - Soluție: rută complet separată `/llm/` (HTTP) + `/llm-ws` (WS),
        proxy către `llm_ui.url` din config, independent de instanțele
        ComfyUI: nu citește `comfy_url`, nu atinge
        `comfy_instances_ready` și nu injectează UI-ul ComfyUI. Proxy-ul
        `/comfy/` rămâne neschimbat.
      - Backend: `auth_server.py` — handler nou `LlmUiProxyHandler`
        (toate metodele HTTP; streaming pe chunk-uri cu
        `streaming_callback`, deci SSE-ul de la `/v1/chat/completions`
        trece live; HTML-ul se buferează până la 8 MB pentru re-scriere),
        `LlmUiWebSocketProxy` (retry 3× la backend, închide browserul cu
        4000 dacă backendul dispare), `AdminLlmUiHandler`
        (GET/POST `/admin/api/llm-ui`, validează scheme http/https).
        Config nou: `llm_ui: {enabled, url}` (load_config + save_config +
        DEFAULT_CONFIG).
      - Re-scriere URL-uri: UI-ul llama.cpp (vechea webui sau noua UI
        SvelteKit) folosește mix de căi relative (`./v1/...`,
        `./_app/...`) și absolute (`/v1/models`, `/models/sse`, `/sw.js`).
        Căile relative se rezolvă singure sub `/llm/` (de aceea `/llm`
        fără slash face redirect la `/llm/`); pentru cele absolute se
        injectează un shim JS (înainte de scripturile UI-ului) care
        re-scrie la runtime fetch/XHR/WebSocket/EventSource/
        serviceWorker.register către prefixul `/llm/` (WS către
        `/llm-ws/`), indiferent de versiunea UI-ului. În plus, atributele
        src/href/action absolute din HTML se re-scriu static. Host/Origin/
        Referer sunt rescrise către backend, iar cookie-urile de sesiune
        ale auth serverului nu ies din container.
      - Frontend: panoul admin primește secțiunea „LLM UI (llama.cpp)" în
        tab-ul Settings (checkbox enable + URL + Save), cu
        `loadLlmUiSettings()`/`saveLlmUiSettings()` pe
        `/admin/api/llm-ui`. În UI-ul utilizator injectat în pagina
        ComfyUI apare butonul „LLM" (deschide `/llm/` în tab nou) doar
        când ruta e activată.
      - Auth: aceeași autentificare pe sesiune ca restul aplicației
        (cookie `session_id`); neautentificat → redirect `/login`;
        dezactivată/fără URL → 503 cu pagină explicativă. Contorul de
        instanțe ComfyUI nu se atinge la /llm/ (nu „consumă" slot).
      - Verificare: instanță izolată 7862/8200 + mock llama-server
        (HTML cu URL-uri absolute și relative, SSE, WS, health) + mock
        ComfyUI: login → /llm 302→/llm/ → 200 cu shim + rewrite;
        /llm/mock-app.js, /llm/v1/models, /llm/health passthrough; SSE
        stream live (prima chunk la 0.01 s, total 1.6 s); WS
        /llm-ws/mock-ws echo OK, fără auth → close 4001 fără conexiune
        la backend; disable din admin → 503; /comfy/ neschimbat +
        butonul LLM prezent; header-ele văzute de backend:
        Host/Origin/Referer = backend, cookie absent. Shim-ul și JS-ul
        din admin parșate cu esprima (OK).
      - Cum anulez: git revert al commitului + push + sync în /opt +
        re-exec; din config se poate dezactiva instant din panoul admin
        (fără restart).

    2026-10-23 — Sesiunea ComfyUI (taburi/drafturi) persistă per alias
      - Problema: aliasul doar dirija workflow-urile salvate în
        `/data/workflows/<alias>/`; taburile deschise, drafturile și
        workflow-ul activ trăiau exclusiv în `localStorage`/`sessionStorage`.
        La logout `templates/logout.html` le ștergea intenționat, deci o
        reconectare cu același alias începea de la zero.
      - Backend: `auth_server.py` face snapshot per alias în
        `alias_sessions/` lângă `WORKFLOW_ROOT_DIR` (implicit
        `/data/alias_sessions/<alias>-<hash>.json`), cu scriere atomică,
        director `0700` și fișier `0600`. Endpoint-uri noi:
        `POST /api/alias-session/save`, `GET /api/alias-session/load`.
      - Allowlist strict: `Comfy.Workflow.Draft*`, `ActivePath`,
        `OpenPaths`, `LastActivePath`, `LastOpenPaths` plus cheile exacte
        `workflow`, `Comfy.PreviousWorkflow`, `Comfy.OpenWorkflowsPaths`,
        `Comfy.ActiveWorkflowIndex`. Preferințele ComfyUI (ex.
        `Comfy.Workflow.Persist`, `AutoSave`) rămân globale.
      - Limite: 500 chei, 2 MB/valoare, 4 MB total; JSON escap-at în
        pagina injectată, ca o valoare să nu poată închide `<script>`.
      - Frontend: `static/js/main.js` primește `window.__COMFY_ALIAS_SESSION`
        injectat înainte de bundle-ul ComfyUI, restaurează snapshot-ul la
        boot, autosalvează la 20s / `visibilitychange` / `pagehide` cu
        `sendBeacon`, iar click-ul pe `/logout` (plus `redirectToLogin` și
        `logoutNow`) salvează înainte de navigare, cu timeout 1.5s.
      - Pagina HTML injectată primește `Cache-Control: no-store`, ca un
        snapshot vechi să nu fie servit din cache la re-login. Toate
        referințele `main.js` au fost cache-bust-uite la `?v=20261023`.
      - Verificat pe instanță izolată (7862/8200 + backend fake pe 59998):
        login alias1 → save → logout → re-login alias1 restaurează 11+1
        chei; alias2 nu vede snapshot-ul; chei străine/501 entry-uri/2 MB+
        sunt respinse cu 400; fișier `600`, director `700`.
      - Limite cunoscute: starea e per alias, nu per utilizator (doi useri
        cu același alias o împart); `localStorage` e per origine, deci un
        singur alias activ per profil de browser; mai multe taburi pe
        același alias fac last-write-wins. Restore-ul JS nu a putut fi
        rulat într-un browser real în container (nu există runtime JS).

    2026-09-28 — Nu se mai bucla pagina de logout (interfața era inaccesibilă)
      - Problema: ramura `not_authenticated → redirect la /logout` adăugată
        de reaper (2026-09-26) se aplica și pe pagina de logout. Cum
        `logout.html` și `login.html` încarcă tot main.js, la fiecare
        încărcare pornea `initSessionMonitoring()` → `/check-session` →
        `not_authenticated` (LogoutHandler golisește cookie-ul) → redirect
        la `/logout` → reîncărcare. Buclă de navigare: ~20 de refresh-uri pe
        secundă, utilizatorul prins pe pagina de logout și neputând nici să
        ajungă la formularul de login.
      - static/js/main.js: `redirectToLogin()` verifică `location.pathname`
        și nu mai navighează dacă e deja pe `/login` sau `/logout` (forme cu
        și fără slash final, deci și când vine cu query string, ex.
        `/logout?redirect=…` de la plugin aggregator).
      - Ramura `not_authenticated` rămâne neatinsă: era corectă ca
        intenție (o pagină să nu rămână moartă dacă sesiunea dispare între
        două interogări sau la restart); doar bucla era greșită. La fel,
        ramura `session_expired` și countdown-ul de expirare redireționează
        normal, fiindcă vin de pe pagini de aplicație.
      - Cache: `main.js` e servit de `StaticFileHandler`, iar Tornado îi
        calculează ETag-ul din cale, nu din conținut (`compute_etag` →
        `_get_cached_version`), deci ETag-ul nu se schimbă când editezi
        fișierul — un client cu copie veche în cache primește 304 Not
        Modified și continuă cu codul vechi. De aceea toate cele 11
        referințe la `main.js` (9 template-uri + `waiting.html` +
        injecția din `auth_server.py`) sunt cache-bust-uite la
        `?v=20260928`: URL nou = cache invalidat, iar `get_cache_time` din
        Tornado dă 10 ani de cache doar când `v` e prezent.
      - Activare, în trei etape: fișierul (`static/js/main.js`, servit la
        fiecare request) → template-ul cu `?v=20260928` (**nu** se vede
        fără re-exec: Tornado ține template-urile compilate în memorie, în
        `RequestHandler._template_loaders`) → re-exec. Re-exec-ul a fost
        făcut din panoul admin („Restart Server" → POST
        /admin/api/restart) la 07:50; a deconectat sesiunile active, deci
        utilizatorii s-au logat din nou. De acum înainte `?v=20260928`
        ajunge la orice browser, iar un hard refresh nu mai e necesar.
      - Efect secundar: schimbarea „alias în Active Sessions" (mai jos)
        aștepta același re-exec, deci e acum activă.
      - Verificat pe serverul live: /login și /logout servesc
        `?v=20260928`, garda e prezentă în `main.js` servit, health 7861
        = 200, /admin/login pe 8199 = 200, config rescris la startup
        (mtime 07:50). Confirmat de utilizator și în browser real. Ce n-a
        putut executa agentul: main.js în sine (nu există display și
        niciun runtime JS în imagine).

    2026-09-26 — Aliasul apare în Active Sessions în panoul admin
      - `GET /admin/api/sessions` întoarce acum și câmpul `alias`, luat
        din sesiune (aliasul e setat la login și e validat contra listei
        `aliases` din config).
      - `templates/admin.html`: fiecare sesiune din Active Sessions
        arată un badge cu aliasul (`alias: tester`), iar sesiunile deschise
        fără alias arată `no alias`, ca adminul să distingă lipsa de
        alias de o valoare lipsă.
      - Aliasul e text ales de utilizator și ajunge în `innerHTML`, deci
        e escapat cu `escapeSessionText()` înainte de randare.
      - Activare: `templates/admin.html` și `auth_server.py` cer ambele
        re-exec (POST /admin/api/restart). Corecția anterioară din această
        intrare — „template-ul se citește la fiecare request" — era greșită:
        Tornado ține template-urile compilate în memorie, în
        `RequestHandler._template_loaders`, deci un template nou de pe disc
        nu e servit până la re-exec.

    2026-09-26 — Sesiunile expirate se închid singure (reaper), fără restart
      - Problema: `cleanup_sessions()` exista în auth_server.py dar nu era
        apelat de nicăieri. O sesiune expirată își ținea contorul
        `instances` ocupat până când venea o cerere pe o rută care verifica
        expirarea (/check-session, proxy) sau până la restart. Cum WS-ul
        proxy ține requestul viu, slotul rămânea ocupat și utilizatorul nu
        putea să se logheze din nou până la un restart manual.
      - auth_server.py: thread reaper pornit din `__main__` (după capturarea
        IOLoop-ului), la fiecare 15s verifică sesiunile și le expiră singur.
      - `expire_session()` e acum singura cale de expirare, folosită de
        reaper, de /check-session și de proxy: eliberează contorul de
        instanțe, încheie usage-ul, renumerotează indicii, marchează
        sesiunea ca expirată și deconectează WebSocket-urile clientului
        (chat + proxy ComfyUI) cu cod 4003 `session_expired`.
      - WebSocket-urile proxy-ului sunt ținute într-un registry
        (`PROXY_WEBSOCKETS`) ca să poată fi închise la expirare; până acum
        nu erau urmărite deloc.
      - /check-session răspunde acum JSON `{"status": "session_expired"}`
        în loc de HTML. Clientul face `response.json()`, deci un HTML îl
        arunca la parse și browserul rămâne agățat pe o sesiune moartă.
        Doar navigarea directă (Accept: text/html) primește pagina de
        expirare.
      - static/js/main.js: `not_authenticated` e tratat ca `session_expired`
        (redirect la /logout), ca o pagină să nu rămână moartă nici când
        sesiunea a fost ștearsă între două interogări sau la restart.
      - Timeout-ul rămâne cel configurat pe utilizator, măsurat de la
        `created`; `session_timeout: 0` înseamnă „nu expiră" și nu e atins.
        /refresh-session mută expirarea cum o făcea înainte.
      - Testat pe instanță separată (7862/8200, config temporar, backend
        ComfyUI fake): expirare fără nicio cerere din browser, contor
        `instances` înapoi la 0 și relogin imediat; WebSocket de chat și
        proxy ComfyUI închise cu 4003; două sesiuni ale aceluiași
        utilizator expiră împreună; refresh mută deadline-ul; utilizator
        cu timeout 0 nu e atins.
      - Necesar un re-exec (POST /admin/api/restart) ca să devină activ:
        containerul nu autoreloadează.

    2026-09-26 — git și mc în imagine, ca să supraviețuiască redeploy-ului
      - git și mc erau instalate doar de agent în containerul curent, deci
        efemere: dispăreau la recreate, iar un agent nou venea fără git
        (nu putea commit/push) și fără mc.
      - Dockerfile: git și mc în lista apt-get install, alături de
        ca-certificates, curl și util-linux.
      - .gitlab-ci.yml: după verificarea opencode, o buclă rulează
        `git --version` și `mc --version` pe imaginea construită. Un
        pachet care ar lipsi din imagine doboară pipeline-ul, în loc să
        fie descoperit abia la următorul redeploy.
      - Efect secundar acceptat: apt înregistrează mcedit ca alternativă
        pentru `editor` și mcview pentru `view`.
      - Nu s-a adăugat procps (ps); nu a fost cerut.
      - Se vede live doar după redeploy-ul manual din Foundry — commitul
        construiește și publică imaginea, containerul curent are pachetele
        doar prin apt-ul din sesiune.

    2026-09-26 — Scope: acest container lucrează doar la auth server
      -instructions.txt are acum §0 explicit: singurul obiect de lucru
        e aplicația din /opt/auth-server și repo-ul
        ro/authentification-server-for-comfyui. Latura ComfyUI
        (ro/comfyui2, sloturi, imagini, guardian) e out of scope: nu se
        clonează, nu se modifică, nu se sincronizează nimic acolo.
      - Clona /data/repos/comfyui2 a fost ștearsă.
      - S-au eliminat din fișier itemii deschiși despre tokenul PAT
        expus în ro/comfyui2/instructions.txt și despre secțiunile
        lipsă din instructions.txt-ul ComfyUI. Tokenul rămâne disponibil
        doar din /data/git-credentials (600).
      - Contextul despre sloturi rămâne în fișier doar unde e necesar
        funcțional: volumul read-only /data/comfy-python (registrul de
        auto-enroll) și rutele de proxy. Dependency, nu sarcină.

    2026-09-26 — Fișier de memorie pentru agenți (instructions.txt) + acces GitLab din container
      - A existat un singur document de mediu, pe latura ComfyUI
        (/data/python/instructions.txt, repo ro/comfyui2). Latura de auth
        server nu avea unul, iar notițele unui agent stăteau în
        /data/agent-notes/, unde un agent nou nu ajunge singur.
      - Noul instructions.txt (repo + copie runtime pe volumul auth-data
        la /data/instructions.txt) documentează: platforma, imaginea
        Docker și labels-urile Foundry, layout-ul persistent vs. efimer,
        procesele și semantica restartului, forma config-ului fără
        secrete, auto-enroll, arhitectura, invariantele, accesul GitLab,
        testarea și comenzile utile.
      - Regula #1 din fișier: orice modificare (cod, config, pachete,
        fișiere din /data) se documentează în jurnalul §13 cu dată, ce,
        de ce, unde, cum verific, cum anulez — plus intrare în README
        📜 Changelog pentru cod. O modifică nedocumentată e o modificare
        neterminată.
      - Workflow documentat: editare direct în container
        (/data/repos → push pe main → sync în /opt/auth-server → re-exec
        prin POST /admin/api/restart), cu avertismentul că redeploy-ul
        Foundry e manual și că /opt/auth-server e efimer.
      - git 2.39.5 a fost instalat în container (nu vine în imagine) și
        credential store-ul e la /data/git-credentials (600). Tokenul
        rămâne în afara arborelui.
      - Drift verificat: /opt/auth-server era byte-identic cu origin/main
        înainte de acest commit.

    2026-09-26 — opencode CLI inclus în imagine
      - Containerul de auth server nu are aceleași volume ca un slot ComfyUI
        (doar /data/comfy-python, read-only), deci opencode-ul instalat în
        containerul ComfyUI nu este accesibil aici. Acum se instalează la build.
      - Dockerfile: binariul opencode în /usr/local/bin, versiune și sha256
        pinuite prin ARG (opencode-linux-x64 / -arm64).
      - Config și state pe volumul auth-data: .config/opencode,
        .local/share/opencode și .local/state/opencode sunt symlink-uri către
        /data/opencode/{config,data,state}, create de docker/entrypoint.sh.
      - CI rulează `opencode --version` pe imaginea buildată.
      - Credentialele de model NU sunt în imagine: se pun cu `opencode auth
        login` sau cu env var de provider, iar auth.json scris în
        /data/opencode/data supraviețuiește redeploy-urilor.

    2026-09-09 — Queue-ul nu mai dispare din UI după restart (ready-gate fix)
      - Ready-gate-ul din MultiInstanceProxyHandler bloca TOATE rutele cu
        waiting.html cât timp instanța nu era marcată "ready". În urma unui
        restart, guardian-ul restaurează joburi direct în /queue; frontend-ul
        ComfyUI face la reconnect GET /queue prin proxy, primea HTML în loc de
        JSON și afișa coada goală (la acces direct pe ComfyUI apărea).
      - Fix: waiting.html se servește DOAR pentru pagina HTML de intrare;
        toate API/asset/WS calls trec prin proxy indiferent de starea de ready.
      - Health check: GET /system_stats (timeout 3s) la fiecare 5s în loc de
        GET / + 60s; ready-ul revine în câteva secunde după un restart.
      - Adăugat resync_active_jobs(): la revenirea instanței online, citește
        /queue și re-înregistrează în USAGE_STATS job-urile restaurate de
        guardian (și închide pe cele finalizate).

    2026-09-10 — WS proxy: oprirea deconectărilor false în timpul joburilor grele
      - CAUZA REALĂ (confirmată din log-ul ComfyUI): websocket_connect către
        backend avea ping_interval=5 / ping_timeout=8. Când ComfyUI rulează un
        job greu (ex. panorama 8192x4096) își saturează event-loop-ul și
        întârzie răspunsul la pong-uri >8s → tornado închidea WS-ul → ComfyUI
        expedia pong pe transport închis ('Cannot write to closing transport'),
        iar frontend-ul intra în buclă continuă de Reconnecting. Direct pe
        ComfyUI nu exista acest watchdog → mergea.
      - Fix: ping_interval=60 / ping_timeout=120 pe conexiunea spre backend;
        eliminat ping-ul manual redundant spre backend (redunda ping-urile).
      - În plus: _keep_alive nu mai închide browser-ul decât dacă backend-ul e
        silențios pe WS de 45s+ ȘI 2 probe HTTP eșuate consecutiv; probele
        folosesc /system_stats (timeout 3s), nu GET /.
