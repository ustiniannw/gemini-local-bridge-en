# Configuration: fill only what your route needs

Run `scripts/prepare.cmd` to create `local.json` from `local.example.json`. Existing configurations remain compatible: omitted tunnel_mode defaults to cloudflare. Keep JSON keys in English and use forward slashes in paths.

| Key | Meaning |
| --- | --- |
| bridge_port | Actual local Bridge MCP port; integer 1–65535 |
| proxy_port | Unused local proxy port; must differ from bridge_port and match the tunnel destination |
| bridge_exe | Complete Bridge EXE path, absolute or relative to this package; used only if Bridge is not already listening |
| python_exe | Full Python 3.10+ executable path; blank uses PATH, then the Windows py launcher |
| tunnel_mode | cloudflare (default) or external (reuse an independently managed HTTPS endpoint) |
| cloudflared_exe | Optional absolute/package-relative executable path. Blank tries src/cloudflared/cloudflared.exe, then PATH. Ignored in external mode. |

`gemini-url.txt` is required in both modes. Paste only the complete HTTPS Gemini-specific URL copied from Bridge, one line. It is both the checker destination and the relay's exact allowed path. URLs with query/fragment, embedded user/password or encoded/multiple path segments are not supported. Never type a guessed secret or expose the URL in public.

`tunnel-token.txt` is required only in cloudflare mode. Paste only the dedicated connector token, not a complete command. External mode needs neither this file nor cloudflared: start your chosen tunnel separately and target the configured proxy port.

Credentials remain plaintext local files; use a private Windows folder. Git ignore rules protect neither copied folders nor Git history. Never distribute a configured installation. After changing the URL path, stop/restart the relay and update Gemini; changing only the HTTPS hostname also changes the accepted public Origin.
