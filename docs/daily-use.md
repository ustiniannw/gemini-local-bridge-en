# Daily use

Run scripts/start.cmd after signing into Windows. If tunnel_mode is external, also keep your chosen tunnel/reverse proxy running. Select the associated app in Gemini and confirm real bridge_status/list_projects calls before project work.

Bridge's background service, the relay and the chosen public ingress must remain available. The Bridge desktop window can close if its service continues running. Closing the launcher's message window does not stop the background processes. No autostart/crash-recovery task is registered.

Use existing project directories by registering them in Bridge. Reads, writes, commands, subprocess networking and delegation have separate permissions. Direct Workspace uses Gemini and its limits; explicit delegation uses the selected agent's account/quota. Gemini's saved approvals and Bridge's local approvals are separate controls.

Restarting scripts/start.cmd reuses matching processes. After changing ports, the URL/credential path or code, stop the old relay process identified by its full script path, then start again. Never terminate every Python/cloudflared process. The launcher only reuses a Cloudflare process that matches both its executable and this package's token-file path.

To stop public access, disable the Gemini cloud MCP connection in Bridge and stop the dedicated tunnel connector using its own controls. Disabling Bridge does not stop independently managed tunnel processes. For ordinary reboot, preserve credentials privately and restart the components; verify actual edits after reboot.

scripts/check-local.cmd checks the local relay; scripts/check-public.cmd checks public HTTPS. Neither proves that Google-side permissions or file writes work. Logs are private and live under logs/. Proxy logs rotate at approximately 1 MiB with two backups; cloudflared logs are managed separately. See [troubleshooting](troubleshooting.md).

## Daily manager

Run **manage.cmd** to start, inspect status, check local/public MCP, prepare dependencies or stop this folder's proxy/tunnel. **scripts/status.cmd** and **scripts/stop.cmd** are direct shortcuts. Closing the manager does not stop background processes. Shared Bridge and other folders remain running when Stop is used.

Menu, Status and Stop do not create configuration and remain available if local.json is missing or malformed. Status reuses the startup validators and distinguishes missing, empty, invalid, unreadable and format-valid files. A nonempty tunnel token is not proof of issuer authentication. Local RPC/public HTTPS remain marked unchecked until their explicit diagnostics are run; status never contacts the public endpoint or prints credential values.

Use `-LocalOnly` on scripts/start-and-check.ps1 to start just the local relay. External tunnel mode remains supported. If Python is unavailable, Status reports that configuration could not be checked; Stop needs no Python.

