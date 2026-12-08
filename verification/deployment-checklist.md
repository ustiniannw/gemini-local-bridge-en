# Deployment acceptance checklist

1. Confirm the Gemini custom MCP entry, Windows x64, Python 3.10+ and a complete Bridge installation.
2. Prepare dependencies; check local ports and the complete private Gemini URL.
3. Choose cloudflare or external mode. Only cloudflare requires this launcher's connector token/client. External HTTPS must forward to the proxy port and support streaming without browser challenges.
4. Run startup twice to check process reuse; run local/public diagnostics. GET 405 may be valid; actual read-only tool calls must pass. A running process alone is insufficient.
5. Associate/review tools in Gemini. Call bridge_status and list_projects and check real tool responses.
6. Select the intended registered project, create a uniquely named disposable file without overwriting, read/edit/read using current revisions and verify disk contents.
7. Check write, command, network, delegation and Gemini/Bridge permissions separately. Verify restart and long-session behavior for your workload.
8. Keep secrets/config/logs/project data private. Stop/restart the relay after changing ports, credential paths or code. Do not assume autostart or automatic recovery.

Record results privately; do not put account details, runtime records or local paths in public releases. No test can certify account-ban immunity or future platform compatibility.

- [ ] Manager option 8 reports zero blocking prerequisites; warnings reviewed. Private urllib3 imports without global packages.
