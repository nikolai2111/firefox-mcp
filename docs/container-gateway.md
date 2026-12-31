# Firefox MCP Gateway container

This fork builds a container around the Mozilla Firefox MCP server **v0.11.2** and serves it over stateful Streamable HTTP through Supergateway. It is a community-maintained container image, not an official Mozilla image or release.

## Published image

A GitHub Release tag `v0.11.2` publishes these GHCR tags:

```text
ghcr.io/nikolai2111/firefox-mcp-gateway:0.11.2
ghcr.io/nikolai2111/firefox-mcp-gateway:latest
```

The MCP endpoint is `/mcp` on port `8000`. Requests require `Authorization: Bearer <SUPERGATEWAY_API_KEY>`.

## Local Compose

Copy `.env.example` to `.env`, set a long random `SUPERGATEWAY_API_KEY`, then run:

```sh
docker compose up --build
```

The supplied Compose file binds port 8000 to localhost. If another machine or container needs access, change the host-side binding deliberately and restrict access with the API key and firewall.

## TrueNAS / OpenCode

Use the published GHCR image in a TrueNAS Custom App and set `SUPERGATEWAY_API_KEY` in the app environment. OpenCode can connect as a remote MCP server at `http://<truenas-host>:8000/mcp` with the same token in a Bearer authorization header. Do not expose this browser-control endpoint to the public internet without an additional access-control layer.

The image uses Firefox ESR from the Debian base image. Check the built image's Firefox version against the Firefox MCP requirement (Firefox 153 or newer) when rebuilding.
