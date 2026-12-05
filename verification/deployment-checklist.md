# Deployment acceptance checklist

Use this checklist on the computer where the package is installed. Record any results privately, outside public source and release assets.

1. Confirm Windows x64, Python 3.10+, a complete Bridge installation, and the Gemini custom-app entry.
2. Run prepare.cmd. Check configuration and urllib3 loading. Running it again should preserve local settings.
3. Match bridge_port to Bridge's actual MCP port and proxy_port to public ingress. Resolve port conflicts by identifying their owner.
4. Configure a dedicated domain/tunnel and save the connector token and complete Gemini URL in the documented local files. Keep those values private.
5. Run start.cmd. Check local listeners, then check-local.cmd and check-public.cmd. The verifier exercises initialization, a GET SSE stream, tool discovery, read-only queries, and session cleanup.
6. In Gemini, select the associated app and actually invoke bridge_status and list_projects.
7. Choose the actual project ID. In a new disposable file, create content without overwriting an existing file, read it, make a precise edit with the current revision information, and read again. Confirm the file locally.
8. Review write, command, network, and web-side approval permissions separately. A read-only check is not evidence of command or write capability.
9. Test Windows restart recovery and long-session/network behavior according to the intended workload. Do not assume automatic startup or crash recovery.

Publish only deployment instructions and templates. Keep execution outputs, machine details, project lists, session information, credentials, logs, and screenshots private. See [security guidance](../SECURITY.md).
