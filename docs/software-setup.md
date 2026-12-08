# Software installation and placement

In external tunnel mode, skip cloudflared installation/placement entirely. With cloudflare mode, an existing client can be reused through cloudflared_exe or PATH. An already-running Bridge does not need to be copied into this package.


## Python and urllib3

Install [Python 3.10+ for Windows](https://www.python.org/downloads/windows/). Run scripts/prepare.cmd. The launcher tries python.exe on PATH or py.exe; alternatively set python_exe in config/local.json before running it.

The source edition installs the pinned dependency into the project directory:

```text
python -m pip install --no-compile --no-deps --target src/vendor -r requirements.txt
```

The runtime edition already includes urllib3 2.8.0 in src/vendor. Preparation checks its version. Keep its license and metadata. Source installation needs pip and download/cache access; configure process proxy settings if needed and retain TLS verification.

## Codex Bridge

Download a complete Windows x64 release from [upstream](https://github.com/Fanch-hui/codex-bridge/releases). Extract it into software/bridge so software/bridge/codex-bridge-windows-app.exe exists, or set bridge_exe to a complete existing installation. Keep DLLs, resources, LICENSE, NOTICE, and subdirectories; copying only the EXE is insufficient.

The software directory is Git-ignored and is not part of the public source/runtime package.

## cloudflared

The runtime ZIP includes cloudflared 2026.11.2. For a source deployment, download [the Windows x64 executable](https://github.com/cloudflare/cloudflared/releases/download/2026.11.2/cloudflared-windows-amd64.exe) and place it at src/cloudflared/cloudflared.exe. Retain [the license](../verification/cloudflared-LICENSE.txt).

Configure the account, DNS, named tunnel, public route, and connector token separately. Use a dedicated hostname/tunnel for each backend with distinct project data.

## Source publication boundary

Commit code, documentation, examples, requirements, and licenses only. Keep real configuration, credentials, dependencies, executables, logs, and project data local. .gitignore prevents accidental new additions but cannot remove a secret from Git history.

## Verify a clean installation

Menu **8** imports the package-local urllib3 with system/user site packages disabled. The runtime ZIP needs no pip download if its private dependency is intact. Source installation requires pip and a package index or a wheel; restricted-network users can install the exact wheel into src/vendor with the documented pip command and `--no-index --find-links <wheel-directory>`. Never copy a global Python environment into the project.
