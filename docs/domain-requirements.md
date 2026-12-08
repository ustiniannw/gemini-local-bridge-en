# Public HTTPS requirements

Choose Cloudflare mode for the integrated named-tunnel launcher, or external mode to reuse another tunnel/reverse proxy. A domain can be registered with any merchant. Buying one is necessary only if the chosen route requires your own domain; some providers supply a usable stable hostname. DNS control and Cloudflare-supported setup are necessary for the documented Cloudflare route.

The public endpoint must be reachable by Google's servers with a trusted HTTPS certificate. Preserve the full credential path, POST/GET/DELETE/OPTIONS, session headers and SSE streaming. Do not cache MCP responses or buffer events. Browser warnings, advertisements, CAPTCHA and interactive sign-in pages are not MCP responses. Configure stream/idle timeouts appropriate to your service.

The local relay accepts the exact saved path only, with no query, fragment or alternate subpath. Keep that URL secret. If an Origin header is supplied, the relay accepts the configured public origin or https://gemini.google.com; Bridge may apply further checks. Do not disable organizational authentication controls; choose a client-supported route instead.

A system proxy connects the browser to Gemini; a tunnel connects Google's servers to the local project. They are different network paths and may need different settings. Registrar pricing, renewal, identity verification, provider limits and service terms remain your responsibility. This integration is not a promise of free service or account safety.
