# Deployment instructions for an AI assistant

This project supports assisted deployment, not unattended setup on a blank computer. Once software, accounts, a dedicated tunnel, and credentials are configured, `start.cmd` restores the local components.

## Suggested user request

> Read README.md, AI-DEPLOY.md, and docs/getting-started.md. Deploy this project on this Windows x64 computer. Inspect existing Python, Bridge, cloudflared, ports, and local configuration first; reuse working installations. Configure only this project. Do not overwrite existing projects, change organizational network policies, publish credentials, or run Git commit/push. Ask me to complete account login, Cloudflare setup, Gemini app association, and authorization when needed. Verify actual tool results and finish with Gemini queries plus an authorized disposable file read/write/edit test.

## Inputs

| Input | Handling |
| --- | --- |
| Installation folder | Use a permanent local folder; quote paths containing spaces. |
| Python 3.10+ | Locate an existing interpreter or use the official download; save its path only in local.json. |
| Bridge executable | Reuse a complete installation, including resources and DLLs. |
| Bridge MCP port | Inspect the actual setting; 50977 is only the tested default. |
| Proxy port | Check availability; default 50978 must match the tunnel route. |
| Public hostname and named tunnel | A separate route for this computer. |
| Cloudflare connector token | User saves it directly to config/tunnel-token.txt; do not ask them to paste it in chat. |
| Complete Gemini URL | User saves it directly to config/gemini-url.txt; do not print or publish it. |

Confirm that the user's Gemini account exposes custom MCP apps before installing local components. Scripts cannot provide subscription eligibility or activate a missing product feature.

## Execution order

1. Read actual configuration and inspect the environment. Do not overwrite existing credentials or alter another running instance.
2. Locate/install Python, the complete Bridge application, and cloudflared using [official links](docs/accounts-and-links.md). Keep TLS verification enabled.
3. Run `prepare.cmd`; confirm urllib3 2.8.0 loads from src/vendor.
4. Have the user configure the Bridge project, Gemini switch, dedicated Cloudflare route, and local credential files. Confirm file presence without printing contents.
5. Run `start.cmd`; check actual processes and ports. Identify the owner of a port conflict before stopping anything.
6. Run `check-local.cmd` and `check-public.cmd`: initialization, an open GET SSE stream, tool discovery, two read-only calls, and session cleanup.
7. Have the user connect the new URL in Gemini and actually call bridge_status and list_projects.
8. With permission, create a new disposable file in the selected project, read it, edit using the current revision information, read again, and confirm on disk. Do not substitute read-only checks for write validation.

## Completion report

Report installed/reused software, changed files without secrets, commands and actual results, Gemini web results, and untested capabilities. Identify login, network, eligibility, or external-service blockers honestly.

MIT does not change Bridge or Gemini permissions. Preserve authentication and approvals. Do not disguise write tools as read-only. Direct file operations and delegation to another model are separate paths; follow the user's choice.
