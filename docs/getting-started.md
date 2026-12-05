# Beginner guide: connect Gemini web to a local Windows project

Use the model in your Gemini web session to query, read, create, and edit authorized local files through Codex Bridge. Complete the connection and disposable-file acceptance steps on your installation.

## 1. Understand the two network connections

Your browser must reach Gemini. Separately, Google's servers must reach a public HTTPS endpoint that routes through a tunnel to your local proxy and then Bridge:

```text
Google MCP client -> https://mcp.your-domain.example/gemini-mcp/YOUR_SECRET
                 -> Cloudflare named tunnel
                 -> 127.0.0.1:50978 (compatibility proxy)
                 -> 127.0.0.1:50977 (Bridge MCP)
                 -> registered local workspace
```

The hostname above uses a reserved example domain and cannot be used as a real endpoint. A system/browser proxy and a public tunnel solve different connections. You do not need an extra system proxy if Gemini is already reachable on your network. The local compatibility proxy handles MCP transport, not model API traffic.

## 2. Prepare accounts and software

| Item | Required capability |
| --- | --- |
| Google/Gemini | Sign in and check that Connected Apps / Add a custom app / custom MCP is actually available. Region, account type, rollout, and organization policy can affect availability. A subscription label is insufficient. |
| Cloudflare | Manage the DNS/tunnel configuration for the chosen domain. Account verification, billing prompts, and plan limits depend on the service. |
| Domain/subdomain | You must control the required DNS records. You may buy the domain from any registrar. Follow Cloudflare's supported DNS setup for this implementation. |
| Windows x64 | Permission to use the installation and project directories. These launchers are not native macOS/Linux installers. |
| Python 3.10+ | Install a supported Python 3.10+ interpreter separately. |
| Codex Bridge | A complete Windows x64 distribution from upstream; retain resources and notices. |
| Network | Browser access to Gemini and cloudflared access to Cloudflare. The connector may not inherit the browser's proxy settings. |

An ngrok account is not required for this route. Direct Workspace file operations do not require an OpenAI API key or a Codex account. Deliberate delegation to another agent uses its own account and quota. See [accounts and official links](accounts-and-links.md).

## 3. Extract into a permanent folder

Use a location such as `C:\Tools\GeminiLocalBridge`. Fully extract the archive; do not run inside a ZIP or Temp. Paths with spaces are supported by the launcher. Avoid mixing files from different editions.

The source ZIP contains code, templates, and documentation. The runtime ZIP additionally includes urllib3 and cloudflared. Neither includes Python, Bridge, real configuration, credentials, databases, or project data.

## 4. Install Python and the complete Bridge application

1. Obtain Python 3.10+ and Bridge from [official sources](accounts-and-links.md).
2. Extract all Bridge files, including DLLs, resources, LICENSE, NOTICE, and subdirectories. Copying only the EXE is insufficient.
3. Place Bridge in `software/bridge`, with `codex-bridge-windows-app.exe` directly inside it, or configure an existing installation path.
4. If using the source edition, place cloudflared at `src/cloudflared/cloudflared.exe`; see [software setup](software-setup.md).
5. Run `prepare.cmd`. It creates `config/local.json` and installs/checks urllib3 2.8.0 in `src/vendor`.
6. If interpreter discovery fails, first copy `config/local.example.json` to `config/local.json` and set `python_exe` to an actual interpreter path. Run preparation again.

Example local configuration:

```json
{
  "bridge_exe": "software/bridge/codex-bridge-windows-app.exe",
  "python_exe": "C:/Tools/Python/python.exe",
  "bridge_port": 50977,
  "proxy_port": 50978
}
```

These are example paths and ports. Inspect the actual Bridge MCP port instead of assuming it is 50977. If the proxy port changes, update the public tunnel service URL too. See [configuration](../config/README.md).

## 5. Register the project and enable Gemini in Bridge

1. Open the Bridge desktop application manually for initial configuration.
2. Register your actual project root folder. You do not need to copy your project into a default workspace. Operations affect the registered original directory.
3. Configure the read/write permissions the project needs.
4. Enable the Gemini connection and select **ngrok** as the cloud MCP connection mode. This is Bridge's tested external HTTPS hosting mode; the actual connector will be Cloudflare.

Command execution, full mode, and automatic approval are separate permission choices. They are not prerequisites for testing file access. Bridge's local permissions and Gemini's web approvals are independent.

## 6. Create a dedicated Cloudflare named tunnel

1. Sign in to Cloudflare and configure the domain/DNS according to its documentation.
2. In Cloudflare One / Zero Trust, find Networks -> Tunnels, Connectors, or Cloudflare Tunnels. Labels vary by UI version. Create a named `cloudflared` tunnel.
3. Add a published application route / public hostname:

| Field | Value |
| --- | --- |
| Subdomain | For example, mcp-newpc |
| Domain | Your managed domain |
| Path | Empty |
| Service type | HTTP |
| Service URL | `127.0.0.1:50978`, matching proxy_port |

4. Copy the connector token from the tunnel setup instructions. Save only the token as `config/tunnel-token.txt`, one line.
5. This launcher runs cloudflared as a user process. Do not also install/start another connector for the same route just to use this package.

Use a separate tunnel and hostname per computer. Sharing one token between computers with different local files can route requests to the wrong backend and mix up sessions/projects. For remotely managed tunnels, ingress is configured in Cloudflare's dashboard; this script does not override it.

The public endpoint must be reachable by Google's servers. Interactive login pages, CAPTCHA, and browser confirmation pages interrupt MCP. If your organization requires additional access controls, use an authentication method supported by the client with administrator guidance; preserve organizational policies.

## 7. Save the Bridge URL and start the components

1. In Bridge's cloud MCP settings, enter only the HTTPS root URL, for example `https://mcp-newpc.your-domain.example`. Do not append /mcp or /gemini-mcp manually.
2. Save/enable the connection and use **Copy Gemini-specific URL**. Save the complete new URL as `config/gemini-url.txt`, one line. Never reuse an old computer's project ID or credential URL.
3. Run `start.cmd`. It checks/starts Bridge, the compatibility proxy, and cloudflared in that order. Background windows are hidden; closing the launcher's message window does not stop them.
4. The proxy binds to 127.0.0.1; router inbound port forwarding is not needed for this tunnel route.
5. After a few seconds, run `check-local.cmd`, then `check-public.cmd`.

A PASS means the diagnostic client succeeded. You must still validate the Gemini web client. Public verification uses Python's proxy detection, which may differ from the browser's network settings. A diagnostic failure alone does not establish whether Google can reach the server. The verifier does not change system proxy settings.

Both credential files must stay local. Do not redistribute a configured folder. Proxy logs omit credential paths, headers, and file contents; treat tunnel logs as private operational material too.

## 8. Connect from Gemini

1. Open Gemini Settings -> Connected Apps -> Add a custom app. Some UI versions put this under Personal Intelligence.
2. Paste the complete Gemini-specific Bridge URL, not the HTTPS root. Leave OAuth client ID and secret blank for this documented route.
3. Review the tools and connect. You can call the app Codex Bridge.
4. Type `@` in a conversation and select the app.

If the custom app entry is missing, resolve account feature availability first. Installing local software cannot create that entry.

## 9. Validate actual queries and file operations

First ask:

> Through Codex Bridge, call bridge_status and list_projects and show the actual tool results. Do not submit a delegated agent task.

Success means real tool results for this computer. A conversational statement that the connection works is not evidence by itself.

Then use a disposable file in an explicitly selected project:

> Use Direct Workspace directly in this conversation; do not delegate to Codex or another model. Call list_projects to find the actual project_id for my selected project, then get_project to inspect capabilities. Create a new gemini-migration-test.txt in that project with the content "Migration write test", using create-only mode so an existing file is not overwritten. Read it back and show the actual result. Do not modify other files or run Git commit/push.

Then ask:

> Read gemini-migration-test.txt. Replace "Migration write test" exactly with "Migration edit succeeded" using the revision information returned by the read tool. Read it again to verify. Do not modify other files.

Open the file locally and confirm its contents. Creation, editing, deletion, and command execution can have separate permissions. Gemini's Always allow preference and Bridge's local approval rules are separate controls; local automatic approval cannot replace Google-side authorization.

## 10. Daily use and restart

Sign into Windows, enable your network proxy if needed, run `start.cmd`, and open Gemini with the associated app. Usually no new association is needed if the hostname and credentials are unchanged.

- Bridge's background service, the proxy, and cloudflared must remain running. The Bridge desktop window need not remain open.
- Create a Windows shortcut to start.cmd if useful; use a separate shortcut to the Bridge EXE when you need its UI.
- No Windows autostart task or crash-recovery service is installed by this project. Test an actual reboot on the target machine.
- `tunnel_state=stopped` in Bridge describes its built-in tunnel, not your external Cloudflare connector. Check real public tool calls.

See [daily use](daily-use.md).

## 11. Troubleshooting and acceptance limits

Logs are under `logs`: proxy.log for RPC/status information, proxy.stderr.log for Python errors, tunnel.log and tunnel.stderr.log for connector failures. Redact private data before sharing.

| Symptom | Check |
| --- | --- |
| Invalid URL / not a valid MCP server | Complete new URL, actual proxy routing, initialization/tool-list JSON conversion, account eligibility. |
| Trouble connecting / Session unavailable | Bridge/proxy ports, upstream connection reuse, duplicate tunnel connectors, actual logs. |
| Invalid SSE response / retry: 1000 | Run the compatibility proxy; route Cloudflare to its port rather than directly to Bridge. |
| Cloudflare 502 / 1033 | Local target availability, ingress port, connector status, network connectivity. |
| Port occupied | Identify the process before stopping an old instance or coordinating port changes. |
| Reads work, writes denied | Bridge project write permissions, Direct approvals, and Gemini operation authorization. |
| Project missing | Register the actual folder locally and query list_projects again. |
| Commands/network denied | Separate command rules, execution capabilities, child-process network policy, and Windows permissions. |

Validate the actual tool results and disk contents. Assess file writes, commands, delegation, long sessions, and restart recovery separately. See [troubleshooting](troubleshooting.md) and the [deployment checklist](../verification/deployment-checklist.md).
