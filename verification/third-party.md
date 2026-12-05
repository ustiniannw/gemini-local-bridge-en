# Third-party components

| Component | Distribution and license guidance |
| --- | --- |
| Project-authored code/docs | MIT; retain the root LICENSE. |
| urllib3 2.8.0 | [Upstream](https://github.com/urllib3/urllib3), MIT. Source installation uses requirements.txt; the runtime ZIP includes src/vendor with package metadata and its license. |
| cloudflared 2026.11.2 | [Upstream](https://github.com/cloudflare/cloudflared), Apache-2.0. Runtime path: src/cloudflared/cloudflared.exe. Retain [the license](cloudflared-LICENSE.txt) and applicable notices. |
| Codex Bridge | Obtain separately from [upstream](https://github.com/Fanch-hui/codex-bridge/releases). Review the selected distribution's terms before redistribution; see [guidance](bridge-redistribution.md). |
| Python | Install separately under its own license. |

Google/Gemini and Cloudflare services remain subject to their own terms, eligibility, and permissions. This project supplies no subscriptions and grants no additional service rights.

Retain public dependency author names, copyright notices, and required package-maintainer metadata. These are software attribution, not local account configuration.
