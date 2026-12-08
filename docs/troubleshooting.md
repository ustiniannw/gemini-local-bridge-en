# Diagnose one layer at a time

1. Confirm Bridge's actual MCP port and project registration.
2. Run scripts/check-local.cmd. Fix local service/configuration first.
3. Run scripts/check-public.cmd. Check your chosen ingress, TLS, network and intermediary pages.
4. Call bridge_status/list_projects in Gemini. Then verify create/read/edit on a disposable file.

| Symptom | Action |
| --- | --- |
| 404 from relay | Copy the complete Gemini-specific URL into config/gemini-url.txt; restart the relay after changing the path. Root/admin/alternate paths are intentionally not forwarded. |
| 403 from relay | Check the request Origin. The configured public origin and Gemini origin are accepted; do not bypass Bridge approvals. |
| 400 / 411 / 413 / 501 | Use a valid single JSON-RPC request, unambiguous Content-Length, at most 16 MiB. Chunked request uploads and JSON-RPC batches are not supported. Streaming responses are supported. |
| 502 / connection refused | Check Bridge port/service, proxy stderr and upstream idle-read timeout. |
| retry: 1000 error | Route public HTTPS to the compatibility proxy, not directly to Bridge. |
| No reply until timeout | Confirm SSE buffering is disabled in the external ingress. The relay forwards complete events incrementally; upstream inactivity beyond 330 seconds closes that request. |
| GET returns 405 | Valid for Streamable HTTP servers without an independent event stream; the checker continues to real tool calls. |
| Local PASS / public failure | Check tunnel route, hostname, connector state and Python HTTP proxy settings. Use the Direct diagnostic option to compare without changing system proxy settings. |
| Public PASS / Gemini failure | Check custom-app eligibility, saved URL, authorization and Google's network path. |
| Read works / writes denied | Review the selected project's write capabilities and both Bridge/Gemini permissions. |
| Port conflict | Identify its owner; do not blindly stop unrelated processes. Change Bridge/proxy/tunnel ports together where required. |

Logs omit request URLs, payloads, client-supplied method names and file contents. Do not publish configuration, tunnel logs, session headers, private hosts or full exception screenshots. Errors deliberately omit potentially sensitive details. Check configuration locally rather than pasting credentials into a chat.

If local.json is broken, open manage.cmd or scripts/stop.cmd first; fix JSON privately. Status distinguishes missing/empty/invalid files. A valid URL format does not prove endpoint authentication or connectivity.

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
