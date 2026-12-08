# Accounts and official download links

## Gemini

- [Gemini web](https://gemini.google.com/)
- [Create a Google account](https://accounts.google.com/signup)
- [Google AI plans](https://one.google.com/about/google-ai-plans/)
- [Gemini permissions help](https://support.google.com/gemini/answer/18766567?hl=en)
- [Gemini Help](https://support.google.com/gemini/)

Confirm that your account exposes custom MCP apps before installing local components. Paid plans do not guarantee that entry. Account type, region, rollout, and organization policy can affect availability.

## Bridge

- [Codex Bridge upstream project](https://github.com/Fanch-hui/codex-bridge)
- [Complete upstream releases](https://github.com/Fanch-hui/codex-bridge/releases)

Choose a complete Windows x64 distribution and retain its resources, DLLs, licenses, and notices. Check the selected release's requirements. Obtain the application directly from upstream; it is not included here.

## Cloudflare (only for the integrated Cloudflare route)

- [Dashboard](https://dash.cloudflare.com/)
- [Sign up](https://dash.cloudflare.com/sign-up)
- [Cloudflare One](https://one.dash.cloudflare.com/)
- [Add a domain/site](https://developers.cloudflare.com/fundamentals/manage-domains/add-site/)
- [Tunnel documentation](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/)
- [cloudflared project](https://github.com/cloudflare/cloudflared)
- [Bundled runtime version: 2026.11.2](https://github.com/cloudflare/cloudflared/releases/tag/2026.11.2)
- [Windows x64 executable](https://github.com/cloudflare/cloudflared/releases/download/2026.11.2/cloudflared-windows-amd64.exe)

Buy the domain from any registrar. Follow Cloudflare's supported DNS setup for the named tunnel. Account verification, plan limits, and billing requirements depend on the service. Use a separate tunnel and route for each computer with distinct local data.

## Python and dependencies

- [Python Windows downloads](https://www.python.org/downloads/windows/)
- [urllib3 project](https://github.com/urllib3/urllib3)
- [Pinned urllib3 2.8.0](https://pypi.org/project/urllib3/2.8.0/)
- [urllib3 documentation](https://urllib3.readthedocs.io/)
- [MCP HTTP transport specification](https://modelcontextprotocol.io/specification/2025-11-25/basic/transports)

Install Python 3.10+ separately. scripts/prepare.cmd installs/checks the project-local urllib3 version. The runtime ZIP includes urllib3 and cloudflared; the source ZIP does not.

These public links may require suitable network access. Browser and Python/pip/connector proxy settings can differ. Direct file operations require no OpenAI API key. An ngrok account is needed only if you choose that provider. For [ngrok](https://ngrok.com/) or another independent ingress, use external mode and validate its actual HTTPS/SSE behavior. A provider-supplied stable hostname can avoid a separate domain purchase.
