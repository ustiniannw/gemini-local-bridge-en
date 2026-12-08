# Deployment in six steps

## 1. Check eligibility before downloading

Your Gemini account must actually show a custom MCP application entry. Account type, region, rollout and administrator policy affect availability. Local installation cannot enable a missing entry. Check [accounts and downloads](accounts-and-links.md).

## 2. Prepare local software

Use Windows x64 with Python 3.10+ and a complete upstream Bridge distribution. Keep its DLLs/resources/licenses together. Extract this project into a permanent folder and run `scripts/prepare.cmd`. Source installs urllib3 privately; runtime already contains it. Do not install Python or Bridge again if correct installations exist.

If Python is not found, copy `config/local.example.json` to `config/local.json`, set python_exe and rerun preparation. Set bridge_port to Bridge's actual MCP port. Set bridge_exe only if automatic Bridge startup is needed. See [software setup](software-setup.md).


Before preparation, open manage.cmd and choose **8 First deployment check**. It only reports prerequisites. Choose **6 Prepare**, fill local configuration/credentials, then run **8** again. Fix blocking issues before local/public diagnostics.

## 3. Register your project in Bridge

Open Bridge, register the actual project root, configure required read/write access, enable Gemini and select external HTTPS hosting (the documented UI calls this ngrok). No project copy is required. Commands, subprocess networking, delegation, local approvals and Gemini permissions are separate choices; none should be silently enabled.

## 4. Choose public HTTPS

Cloudflare mode: create a dedicated named tunnel and public hostname under your supported DNS configuration. Point its HTTP service to `127.0.0.1:proxy_port` and save its connector token to `config/tunnel-token.txt`. No inbound router port is needed.

External mode: set tunnel_mode to external. Run an existing tunnel or reverse proxy independently and forward to `http://127.0.0.1:proxy_port`. A provider's stable HTTPS hostname may replace a purchased domain. This launcher does not install/manage that provider, add secret headers or remove its browser warning pages. Verify SSE, HTTP methods and session headers yourself. See [domain and ingress requirements](domain-requirements.md).

For either route, use a separate explicit backend for installations with different projects; do not load-balance one stateful connection across unrelated computers.

## 5. Save the link and start

In Bridge save only your public HTTPS root. Copy its complete Gemini-specific URL to `config/gemini-url.txt`. Then run scripts/start.cmd, scripts/check-local.cmd, scripts/check-public.cmd in order. Runtime processes must remain running. Public checks use system/Python HTTP proxy settings; for a direct diagnostic only, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/start-and-check.ps1 -Verify -Public -Direct
```

This changes no system proxy setting. A local PASS and public failure indicate different network/routing paths; Google's reachability still needs a Gemini test.

## 6. Associate and verify actual edits

In Gemini add the complete URL as a custom app. Leave OAuth client ID/secret blank for this credential-URL route. Review the offered tools and authorize only what you need.

First ask Gemini to call bridge_status and list_projects and show actual tool results. Then select a registered project, read README, create a uniquely named disposable file with create-only semantics, read it, make an exact edit using the current revision information and read it again. Verify disk contents locally. Do not overwrite existing files, enable blanket permissions or run Git commit/push as part of the test.

Read [daily use](daily-use.md) and the [acceptance checklist](../verification/deployment-checklist.md). File writes, commands, long sessions and restart recovery require separate checks. This is not a fully offline tool and does not bypass Gemini account limits.
