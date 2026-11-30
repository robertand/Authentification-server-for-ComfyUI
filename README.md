# Server de autentificare ComfyUI - pachet Windows

## Cum se ruleaza

1. Dezarhiveaza arhiva intr-un folder, de exemplu `C:\auth-server`.
2. Instaleaza Python 3.10 sau mai nou (cu optiunea "Add Python to PATH").
3. Ruleaza `install.bat` (o singura data) - instaleaza dependintele.
4. Ruleaza `run_auth_server.bat` pentru serverul principal de autentificare.
   - Interfata useri: http://localhost:7861/login
   - Interfata admin: http://localhost:8199/admin/login
5. Optionale: `run_plugin_server.bat` (agregator, porturile 8200/8201) si `run_proxy.bat` (portul 8711).

Pentru a opri serverul, inchide fereastra de comanda sau apasa Ctrl+C.

## Parole si configurare

- `comfyui_auth_config.json` este configurarea copiata de pe serverul Linux (contine
  utilizatorii, URL-urile catre instantele ComfyUI si parolele hash-uite).
- Pentru un test local cu date cunoscute, copiaza
  `comfyui_auth_config.default.json` peste `comfyui_auth_config.json` inainte
  de pornire. Utilizatori: `user1` / `user2`, parola `comfy.123`;
  admin: parola `admin123`. Ambele useri trimit catre `http://127.0.0.1:8188`.
- Optiunea `auto_enroll` din configurarea initiala foloseste calea Linux
  `/data/comfy-python/comfy_instances`; pe Windows o poti dezactiva sau schimba
  cu un folder local.
- Folderul `workflows` si fisierul `comfyui_usage_stats.json` contin datele
  copiate de pe server. `chat_files` este gol si se completeaza la upload.

## Observatii

- `requirements-windows.txt` este acelasi cu `requirements.txt`, dar fara
  `uvloop`, care nu este disponibil pe Windows.
- Serverul porneste pe toate interfetele (0.0.0.0); porturile se pot schimba
  in `comfyui_auth_config.json` (`auth_port`, `admin_port`).
- Daca porturile sunt ocupate deja, modifica valorile din configurare.
