# Connection behavior and troubleshooting

## Compatibility proxy

The proxy reuses upstream HTTP connections, returns equivalent JSON for initialize/tools/list SSE responses, and streams other SSE responses while filtering optional retry fields and empty data messages. JSON-RPC IDs, tool data, event IDs, and session headers remain part of the exchange. Bridge enforces authentication and project approvals. The proxy does not fabricate successful tool results or automatically retry writes.

## Diagnose by layer

| Symptom | What to check |
| --- | --- |
| Invalid URL / not a valid MCP server | Paste the complete Gemini URL copied from Bridge. Check the custom-app entry, initialization response, and route to the compatibility proxy. |
| Trouble connecting / Session unavailable | Check Bridge/proxy ports, local processes, session forwarding, and duplicate connectors. |
| Invalid SSE response / retry: 1000 | Ensure traffic passes through the compatibility proxy and public ingress points to proxy_port. |
| Cloudflare 502 / 1033 | Check local target availability, route configuration, connector connectivity, and logs. |
| Port occupied | Identify the process owner before stopping it or coordinating port changes. |
| Read succeeds, write denied | Check project write permissions, Bridge approval, and Gemini authorization separately. |
| Project missing | Register the actual project folder and obtain its current ID using list_projects. |
| Command or network denied | Review command rules, execution capabilities, child-process network policy, and Windows permissions. |
| Browser works, Python check fails | Check Python/system proxy handling separately from browser settings. |

Use check-local.cmd before check-public.cmd, then actually invoke tools in Gemini. A running process or a successful handshake alone is insufficient. Inspect logs/proxy.log, proxy.stderr.log, tunnel.log, and tunnel.stderr.log locally; redact credentials and private file contents before sharing an error.

Do not treat HEAD or OAuth metadata status codes in isolation as proof of failure. Do not create fake OAuth responses or change authorization controls to hide an error.

## Permissions and models

Direct Workspace uses the current Gemini model to operate local tools. Delegation uses another agent's configured model/account. Bridge's automatic approval and Gemini's operation preferences are independent. Full mode does not guarantee unrestricted machine access, arbitrary commands, or child-process networking. Keep authentication and accurate tool descriptions intact.

Follow the [deployment checklist](../verification/deployment-checklist.md) for read/write and restart acceptance. Test important operations in disposable files and verify the actual result on disk.
