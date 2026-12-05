# Reporting problems and protecting credentials

The secret in the Gemini MCP URL path and the Cloudflare connector token are access credentials. Never put actual values in public issues, screenshots, logs, or source code.

When reporting a problem, include software versions, request method, response status, and redacted errors. Remove private hostnames where appropriate, full credential paths, session IDs, project paths, and file contents.

If a credential is exposed, revoke/rotate it with the relevant service and update local configuration. Deleting the current file or adding .gitignore does not remove a secret from Git history. Do not publish active credentials or exploitable details; use a private contact/reporting method supplied by the repository owner when available.

The proxy binds to loopback. Bridge enforces authentication and project approvals, and Gemini controls web-side authorization. Preserve these controls; never label write operations as read-only to avoid approval.
