# Gemini Local Bridge

## Folder guide

**0.2.4-preview**. Start with **manage.cmd**; its menu covers daily operations. All command paths in this guide are relative to the package root.

| Location | Purpose |
| --- | --- |
| `docs/` | Setup, daily use, AI deployment, publishing and change notes |
| `config/` | Configuration templates; keep active credentials private |
| `scripts/` | Launcher and optional direct-action shortcuts |
| `src/` | MCP proxy and diagnostic code |
| `verification/` | Regression checks and third-party license notices |

For deployment, download the Windows runtime ZIP from Releases. For code, use this repository or GitHub’s **Code → Download ZIP**. Releases only need the runtime ZIP; do not upload the source folder as a second manual asset.

Connect Gemini web to an authorized local project through Codex Bridge. Read project files, create files and edit code or documentation using the current Gemini model. This repository supplies the MCP compatibility relay, Windows launchers and deployment instructions; Bridge supplies file tools, authentication and approvals.

## Daily manager

Run **manage.cmd** to start, inspect status, check local/public MCP, prepare dependencies or stop this folder's proxy/tunnel. **scripts/status.cmd** and **scripts/stop.cmd** are direct shortcuts. Closing the manager does not stop background processes. Shared Bridge and other folders remain running when Stop is used.

Menu, Status and Stop do not create configuration and remain available if local.json is missing or malformed. Status reuses the startup validators and distinguishes missing, empty, invalid, unreadable and format-valid files. A nonempty tunnel token is not proof of issuer authentication. Local RPC/public HTTPS remain marked unchecked until their explicit diagnostics are run; status never contacts the public endpoint or prints credential values.

Use `-LocalOnly` on scripts/start-and-check.ps1 to start just the local relay. External tunnel mode remains supported. If Python is unavailable, Status reports that configuration could not be checked; Stop needs no Python.


## First deployment check

Open **manage.cmd → 8** before setup and again after preparation. The check collects missing/invalid configuration, Python 3.10+, private urllib3 import/version, Bridge executable, Bridge/proxy ports, the chosen tunnel client/token and Gemini URL format. It shows all findings in one pass, without printing credential values, modifying files, installing software, starting services or requesting public URLs.

Choose **6** to prepare private dependencies, fill your own configuration and credentials, then rerun **8**. A running Bridge with a missing executable path is a warning: set bridge_exe for later startup. External ingress is a reminder rather than a request for Cloudflare credentials. Zero blocking issues still requires local/public diagnostics and actual Gemini acceptance; it does not verify account entitlement, Bridge resource completeness or network access.

Preparation validates urllib3 with system/user site packages disabled; the relay requires the package-local dependency and starts with `-S`. A global urllib3 installation cannot conceal a missing private dependency. The runtime ZIP can check existing dependencies offline; source preparation needs pip and a reachable package index or a local wheel.

## Choose one route

| Public HTTPS route | Configuration | What you need |
| --- | --- | --- |
| Managed Cloudflare named tunnel | `"tunnel_mode": "cloudflare"` (default) | Cloudflare account, supported DNS setup, domain/subdomain control, connector token and cloudflared |
| Existing tunnel or reverse proxy | `"tunnel_mode": "external"` | A Google-reachable HTTPS endpoint forwarding to the local proxy; no Cloudflare account/client/token required by this launcher |

The registrar is unrestricted. An external provider may supply a stable hostname, so buying a domain is not universally required. Provider terms, cost and availability vary. Neither route should add a browser challenge or interactive login in front of MCP.

```text
Gemini → public HTTPS → chosen tunnel/reverse proxy
       → 127.0.0.1:proxy_port → compatibility relay
       → 127.0.0.1:bridge_port → authorized Bridge project
```

## Start here

1. Confirm your Gemini account actually has the custom MCP app entry. A paid plan alone does not guarantee it.
2. Install Python 3.10+ and a complete upstream Bridge distribution. Extract this package into a permanent folder.
3. Run `scripts/prepare.cmd`; it creates `config/local.json` and prepares private urllib3 dependencies. Runtime ZIPs already include urllib3 and cloudflared; Python and Bridge remain separate.
4. Open Bridge, register your real project directory and enable Gemini. Select its external HTTPS hosting mode (called **ngrok** in the documented UI).
5. Choose the route above. Forward HTTPS to `http://127.0.0.1:50978` or your configured proxy port. In Bridge save the HTTPS root, then copy the complete Gemini-specific URL into `config/gemini-url.txt`.
6. Cloudflare mode only: save the connector token to `config/tunnel-token.txt`. Run `scripts/start.cmd` → `scripts/check-local.cmd` → `scripts/check-public.cmd`.
7. Associate the complete URL in Gemini, review tools and permissions, then validate read/create/edit operations on a disposable file.

Read [the short deployment guide](docs/getting-started.md), [configuration](config/README.md) and [official download links](docs/accounts-and-links.md). Existing project directories and Bridge installations can be reused. An already-running Bridge needs no copied installation; otherwise set `bridge_exe` to its actual executable.

## Scope and safeguards

- The relay binds only to `127.0.0.1` and forwards only the exact configured Gemini path. Other paths receive 404. Bridge still authenticates and controls project permissions.
- JSON discovery replies are returned without waiting for an open SSE stream to end. Streamed events retain IDs, comments and data while removing the incompatible `retry` field and empty data events.
- The checker accepts JSON/SSE replies, negotiated MCP versions and optional GET streams. Its PASS covers diagnostic read-only calls, not Gemini authorization, writes or reboot recovery.
- No API key is needed for Direct Workspace. Gemini usage limits still apply; deliberate delegation uses the selected agent's account and quota.
- This is an online integration: tool-read file contents go to Gemini. Credentials, configured folders, project data and logs must remain private.
- Windows launchers are provided; no native macOS/Linux installer, automatic startup, crash recovery or high-traffic server is included. JSON requests require Content-Length and are limited to 16 MiB. Upstream idle-read timeout is 330 seconds.

See [security](SECURITY.md), [troubleshooting](docs/troubleshooting.md), [daily use](docs/daily-use.md) and [AI deployment](docs/AI-DEPLOY.md). After changing ports or credentials, stop the old relay and restart; restarting the launcher alone reuses a running relay.

## Files and license

`config/` contains templates, `src/` the relay/checker and their shared settings/SSE helpers, `scripts/` the Windows launcher, `docs/` deployment guidance and `verification/` the acceptance checklist and third-party notices. Source and runtime contain the same first-party code; runtime additionally bundles urllib3 and cloudflared with licenses.

Own code/docs: [MIT](LICENSE). Third parties retain their licenses; see [license notes](verification/LICENSE-NOTES.md). Bridge and Python are not bundled. This community integration is not official Google, OpenAI, Cloudflare or upstream Bridge support; no account-ban immunity or unlimited usage is promised.

Offline developer check after preparing dependencies: `py -3 -B verification/test_transport.py` (fake loopback service; no account or real credentials).

Windows management regression: `py -3 -B "verification/test_management.py"` (isolated temporary copies, no credentials or live service stops).

## Staged connection diagnostics

Local/public checks now show each stage and elapsed time: private configuration format, Bridge listener, relay listener, initialization, notification, optional event stream, tool discovery and two read-only calls. Failed checks identify the last stage and provide one corresponding next action; raw URLs, hostnames, session values and response bodies are omitted.

Public checking is performed from the same computer: local prerequisites are checked first. A public HTTP 403 or gateway response does not prove whether Bridge, the tunnel, provider rules or an HTTP proxy rejected it; follow the evidence-based hint and compare a local check. A listening port alone is not service authentication.

For a bounded diagnostic or machine-readable local result:

```text
py -3 -B src/verify_connection.py --public --timeout 15
py -3 -B src/verify_connection.py --json
```

The timeout applies per network operation, not as a total run deadline; cleanup is bounded separately. Checks do not retry file writes or grant permissions. `--direct` compares a public route without changing system HTTP proxy settings.

The upstream idle-read timeout remains 330 seconds. An idle GET event stream may close while the MCP session remains usable; a client may need to reopen its stream or reconnect after network loss. Logs separate client disconnects, GET idle-stream closure and failed RPC relay requests. No automatic Windows startup or crash-recovery service is installed.

Offline diagnostic regression: `py -3 -B "verification/test_diagnostics.py"`

First-deployment regression after preparing dependencies: `py -3 -B verification/test_setup.py`. It uses disposable package copies and a fresh Python virtual environment, covers missing/malformed configuration, invalid Python/Bridge paths, port conflicts, external/Cloudflare prerequisites, and checks that missing private dependencies cannot fall back to global imports. It does not install or stop live services.
