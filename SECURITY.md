# Security and scope

The Gemini credential URL and Cloudflare connector token are secrets. Store them in a private local folder. Do not publish configured installations, screenshots containing tokens, logs, databases or project data. Ignoring files in Git does not remove historical exposure; revoke/rotate leaked credentials and update the local URL/tunnel/Gemini configuration.

The relay listens on 127.0.0.1 and forwards only the exact configured Gemini URL path. It does not expose Bridge's other routes. Bridge still authenticates requests and enforces project/operation approvals. Supplied Origin headers must match the saved public origin or https://gemini.google.com. Absence of Origin is normal for server-to-server clients and is not an authorization bypass: the secret path and Bridge authentication still apply.

The public tunnel intentionally exposes that credential endpoint. HTTPS is transport protection, not a replacement for authentication or project permissions. The Python relay is a personal/local integration, not a hardened multi-user Internet service; it has no global connection cap, rate limiter or automatic recovery. Use provider/organization controls suited to the client. A valid credential holder can invoke tools allowed by Bridge.

Only authorize needed projects. Tool-read data is processed by Gemini. Prompt injection in project files and mistaken tool calls can cause unwanted changes within granted permissions; keep backups and review edits. Never relabel writes as read-only or disable existing approvals to avoid prompts.

Errors omit URLs/bodies, and proxy logs contain fixed request types/statuses only, rotating at ~1 MiB with two backups. Tunnel logs remain private and have separate retention. The read-only checker refuses redirects so credentials are not resent to a different destination.

This community integration has no official platform endorsement and cannot guarantee account-ban immunity. Use supported account features within current service terms and quotas. When reporting a problem, include versions and redacted HTTP status/type only. Do not post credentials or exploitable private details; use the owner's private reporting route if available.

Menu/Stop remain usable with broken configuration. Status uses the same URL/configuration validators as startup, prints states only, and does not authenticate a tunnel token merely because it is nonempty.
