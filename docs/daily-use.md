# Daily use and restarting Windows

Complete [initial setup](getting-started.md) first.

## Start a configured installation

1. Enable your network proxy if your browser needs it to reach Gemini.
2. Run start.cmd in the package root. It checks/starts the Bridge background service, compatibility proxy, and cloudflared process.
3. Wait a few seconds, open Gemini, and select the associated Codex Bridge app.
4. Ask Gemini to call bridge_status and list_projects. Continue only after actual tool results are returned.

Bridge's background service, the compatibility proxy, and cloudflared must remain running. The Bridge desktop window need not remain open. Closing the launcher's message window does not stop hidden background processes.

## Entry points

- prepare.cmd: create/check local configuration and urllib3 dependencies.
- start.cmd: start the components; missing configuration/software produces an error.
- check-local.cmd: read-only initialization, tool discovery, and status/project checks through the local proxy.
- check-public.cmd: the same read-only checks through the saved public URL. Python proxy handling can differ from the browser.

A running process alone does not prove public connectivity. Validate actual calls in Gemini.

## Work with an existing project

Register the original folder in Bridge instead of copying it to a default workspace. Ask Gemini to obtain the current project_id with list_projects and inspect capabilities before working.

> Use Direct Workspace directly on my selected project without delegating to another model. Get its actual project ID and capabilities, read README.md, then carry out my file tasks. Verify changes on disk. Do not run Git commit/push.

File access, commands, network access, Bridge approvals, and Gemini authorization have separate controls. Direct operations use the current Gemini model; intentional delegation uses another agent's model/account.

## Restart and common questions

- Usually keep the existing domain, tunnel, and Gemini association after reboot. Update them when hostnames or credentials change.
- No Windows autostart task or automatic crash recovery is installed. Test an actual restart on the target computer.
- Bridge's tunnel_state=stopped concerns its built-in tunnel. External Cloudflare health is established by public tool calls.
- Gemini's Always allow setting is independent of Bridge's local automatic approval. Review the associated app's operation permissions if prompts recur.
- Logs are under logs/. See [troubleshooting](troubleshooting.md) before sharing a redacted error report.
