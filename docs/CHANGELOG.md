# 0.2.4-preview

- Fix Chinese private dependency installation to match the relay import directory.
- Add read-only first-deployment check (manager option 8 / -Preflight) with aggregated prerequisites and safe hints.
- Validate package-local urllib3 without system/user site packages; fail explicitly when the relay private dependency is missing.
- Keep existing configuration, entrypoints, protocol and permissions compatible.

# 0.2.3-preview

- Keep one manager at the root; group optional shortcuts under scripts, guides under docs and license notes under verification.
- Update command paths and document links. Release assets contain one deployment runtime ZIP; GitHub supplies source downloads.
- Retain configuration paths, ports, protocol handling and permission behavior.

# 0.2.2-preview

- Add per-stage elapsed times and redacted next-action hints to local/public read-only diagnostics.
- Add bounded per-operation --timeout and safe structured --json output; no automatic mutation retries.
- Distinguish expected client disconnects and idle GET stream closure from failed upstream RPC requests in proxy logs; retain genuine error classifications and timing.
- Keep existing manager, permissions, credential handling, tunnel modes and 330-second upstream idle timeout.

# 0.2.1-preview

- Add the manager, status and scoped Stop entrypoints to both source/runtime editions.
- Run Menu/Stop before reading configuration; malformed or missing JSON cannot block stopping this folder's processes.
- Reuse configuration and URL validators for status; distinguish missing/empty/invalid/valid without printing credentials. Nonempty token files are not labeled authenticated.
- Preserve shared Bridge, external ingress, existing configuration defaults and all previous entrypoints.
- Source/runtime assets include matching first-party code; never redistribute configured runtime folders.

# Changes: 0.2.0-preview

- Restrict relay routing to the configured Gemini credential path; reject unexpected origins, malformed request framing and invalid RPC JSON before forwarding.
- Incremental SSE framing handles LF/CRLF/CR and chunk boundaries; discovery returns at its matching reply instead of waiting for EOF. Preserve event IDs, remove incompatible retry/empty data fields, decode upstream content encodings and remove hop-by-hop headers.
- Read-only diagnostics accept optional GET streams and negotiated protocol versions, refuse redirects and omit sensitive response/exception data. A Direct option compares public connectivity without changing system proxy settings.
- Add external ingress mode and configurable/PATH cloudflared reuse. Reuse an already-running Bridge without requiring another software copy. Match Cloudflare processes by both executable and token-file path.
- Simplify deployment to six steps and document provider/domain choices, online data processing, quota/approval boundaries and remaining operational limits. Keep existing entrypoints and old configuration defaults.
- Bound proxy-log retention, preserve launcher exit codes and provide offline transport regressions using a fake local service.

Updating code on disk does not replace a running relay. Stop the old relay, install the complete matching edition, preserve credentials privately and rerun local/public/Gemini/file-operation checks. Do not overlay partial files or claim live deployment solely from offline regression results.
