# Local configuration: three files

## local.json

`prepare.cmd` copies `local.example.json` to `local.json` if needed. You can also copy it manually before running the launcher. Keep the English JSON keys unchanged.

- `bridge_exe`: complete Bridge executable path, or a path relative to the package root. Default: `software/bridge/codex-bridge-windows-app.exe`.
- `python_exe`: full Python 3.10+ executable path. An empty value tries PATH's python.exe, then the py.exe launcher.
- `bridge_port`: actual Bridge MCP port; tested default 50977.
- `proxy_port`: compatibility proxy port; default 50978. Match the Cloudflare service URL.

Use forward slashes in JSON paths, for example `C:/Tools/Python/python.exe`, or double each backslash. Real local.json is Git-ignored; local.example.json is public.

## tunnel-token.txt

Copy `tunnel-token.example.txt` to `tunnel-token.txt`, then replace its entire contents with the connector token for this computer's dedicated Cloudflare named tunnel. Save only the token, on one line, not the whole command.

## gemini-url.txt

Copy `gemini-url.example.txt` to `gemini-url.txt`, then replace its entire contents with the complete HTTPS Gemini-specific URL copied from this computer's Bridge. This is not just the website root URL. The verifier reads this file.

Examples are not active configuration. Both text files are credentials: never publish them, paste them into issues, or add their contents to Markdown documentation.
