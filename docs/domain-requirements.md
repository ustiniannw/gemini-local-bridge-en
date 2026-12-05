# Domain and public ingress requirements

The domain registrar and suffix are unrestricted. You do not need to buy a domain from Cloudflare. You need authority to manage the relevant DNS records and a stable public HTTPS MCP endpoint with a trusted certificate that Google's servers can reach.

The provided launcher integrates a Cloudflare named tunnel. Follow Cloudflare's supported DNS setup when using it. Another stable tunnel, public server, or reverse proxy may work, but requires startup/configuration adaptation and new acceptance testing; these are not validated implementations in this project.

Public ingress must forward the full MCP path and session headers, support POST/GET/DELETE and SSE, and preserve streaming behavior. It must not insert advertisements, interactive login, CAPTCHA, or browser confirmation pages; cache tool responses; or buffer long event streams. Configure appropriate idle/stream timeouts and supported authentication controls. Avoid frequently changing URLs.

A system proxy connects the browser to Gemini; a public tunnel connects Google's servers back to this computer. Diagnose them separately. Use independent hostnames and explicit backend routes for computers with different local data so stateful sessions are not distributed to the wrong machine.
