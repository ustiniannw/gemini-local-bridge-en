# Gemini Local Bridge

Connect Gemini web to an authorized local project through Codex Bridge. This Windows package provides an MCP/SSE compatibility proxy, startup scripts, read-only connection checks, and deployment documentation.

## Requirements

- Windows x64 and Python 3.10+.
- A complete Codex Bridge installation obtained from its upstream release page.
- A Gemini account that actually exposes custom MCP apps. Subscription alone does not guarantee this feature; account, region, rollout, and administrator policies may affect availability.
- A manageable domain and a stable public HTTPS endpoint. Domain registrars and suffixes are unrestricted.
- Browser access to Gemini and connector access to the tunnel provider.

The launcher integrates Cloudflare named tunnels. Other public tunnels or reverse proxies require configuration changes and client acceptance checks. An ngrok account is not required for this route, although Bridge's external-hosting selector uses the label **ngrok**.

## Connection flow

```text
Gemini web -> public HTTPS endpoint -> Cloudflare named tunnel
           -> 127.0.0.1:50978 (compatibility proxy)
           -> 127.0.0.1:50977 (Codex Bridge MCP)
           -> registered local project
```

Ports are configurable examples. Point public ingress at the proxy port and set the actual Bridge MCP port in local configuration. The proxy reuses upstream HTTP connections, converts initialize/tools/list SSE replies to JSON, and filters optional retry fields and empty SSE data messages. Bridge retains authentication and project approvals.

## Package choices

- Source: code, templates, documentation, and licenses. Run prepare.cmd to install urllib3 2.8.0 into src/vendor.
- Runtime ZIP: the same source plus urllib3 2.8.0 and cloudflared 2026.11.2 with their licenses. It still requires Python and a separate complete Bridge installation.
- Keep configured credentials and project files local. Fill the templates during deployment.

## Quick start

1. Fully extract into a permanent folder, such as `C:\Tools\GeminiLocalBridge`.
2. Install Python and Bridge using [official download links](docs/accounts-and-links.md). Place software as described in [software setup](docs/software-setup.md).
3. Run prepare.cmd. If Python discovery fails, copy config/local.example.json to config/local.json and set python_exe first.
4. Register the actual project folder in Bridge, set its permissions, enable Gemini, and select the ngrok external-hosting mode.
5. Create a dedicated Cloudflare named tunnel and hostname; set the HTTP service to 127.0.0.1:50978, matching proxy_port.
6. Save the HTTPS root in Bridge and copy its complete Gemini-specific URL. Save your connector token in config/tunnel-token.txt and the complete URL in config/gemini-url.txt.
7. Run start.cmd, check-local.cmd, and check-public.cmd.
8. Add the full URL in Gemini's custom app settings; leave the OAuth client ID and secret blank for this route. Select the app and actually call bridge_status and list_projects.
9. Create, read, edit, and re-read a disposable file in the selected project before starting important work.

See [the beginner guide](docs/getting-started.md), [AI deployment instructions](AI-DEPLOY.md), and the [acceptance checklist](verification/deployment-checklist.md). First setup includes account login, tunnel configuration, and authorization; configuration enables one-click startup, not unattended account provisioning.

## Files and entry points

```text
prepare.cmd / start.cmd / check-local.cmd / check-public.cmd
docs/          Setup, official links, daily use, and troubleshooting
config/        Configuration examples
scripts/       Windows launcher
src/           MCP proxy and read-only verifier
verification/  Deployment checklist and third-party licenses
```

Runtime directories src/vendor, src/cloudflared, software, and logs are excluded from source control. See [configuration](config/README.md) before entering local values.

## Permissions and operation

Register an existing project folder directly; copying it into a default workspace is unnecessary. Direct Workspace uses the Gemini model selected in the web session. Intentional delegation uses the other agent's model, account, and quota. File access, command execution, networking, Bridge approvals, and Gemini web authorization are separate controls.

Keep Bridge's background service, the compatibility proxy, and cloudflared running. The Bridge desktop window need not stay open. Run start.cmd after signing into Windows; this project does not register autostart or automatic crash recovery. Validate writes, commands, restart recovery, and long sessions according to your needs. A status query alone does not establish those capabilities.

The proxy binds to loopback, with a 330-second upstream read timeout. Configure public ingress for SSE and appropriate stream timeouts. See [domain requirements](docs/domain-requirements.md), [daily use](docs/daily-use.md), [troubleshooting](docs/troubleshooting.md), and [security guidance](SECURITY.md).

## License

Project-authored code and documentation use [MIT](LICENSE). Dependencies retain their own terms; see [license notes](LICENSE-NOTES.md) and [third-party notices](verification/third-party.md). The public runtime package excludes the complete Bridge distribution; obtain it upstream and review [redistribution guidance](verification/bridge-redistribution.md) before repackaging it.

This is a community integration and does not imply endorsement by Google, OpenAI, Cloudflare, or the upstream Bridge project.
