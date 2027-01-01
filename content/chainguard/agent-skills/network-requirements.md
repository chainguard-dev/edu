---
title: "Chainguard Agent Skills network requirements"
linktitle: "Network requirements"
description: "Learn which hosts chainctl and Cosign contact when you list, install, push, harden, and verify Chainguard Agent Skills, so you can allow them through firewalls and proxies."
type: "article"
date: 2026-12-21T00:00:00+00:00
lastmod: 2026-12-21T00:00:00+00:00
draft: false
tags: ["Agent Skills", "Reference"]
images: []
menu:
  docs:
    parent: "agent-skills"
toc: true
weight: 70
---

To use [Chainguard Agent Skills](/chainguard/agent-skills/overview/) on a network with a firewall, proxy, or allowlist, allow outbound HTTPS on port `443` to the hosts in this guide. They cover the `chainctl skills` commands, the [Public Skills MCP server](/chainguard/agent-skills/public-skills-mcp/), and verifying skill signatures with Cosign.

## Chainguard hosts

| Hostname | Needed for |
|----------|------------|
| `skills.cgr.dev` | Describing, verifying, pulling, and installing hardened skills, including skills from the [public registry](/chainguard/agent-skills/public-registry/). Also serves the Public Skills MCP server at `https://skills.cgr.dev/mcp`. |
| `uploads.cgr.dev` | Pushing skills to your organization's uploads registry, submitting an upload for hardening, and pulling or installing an upload. |
| `issuer.enforce.dev` | Signing in with `chainctl`, and the OAuth sign-in for the Public Skills MCP server. |
| `console-api.enforce.dev` | Listing skills, installing, pushing, hardening, checking hardening jobs, managing entitlements, accepting terms, deleting skills, and verifying skills in your organization's private registry. |
| `dl.enforce.dev` | Downloading and updating `chainctl`. |

`chainctl skills list` reads from `console-api.enforce.dev` and doesn't contact either registry. If `list` works but `pull` or `install` fails, check access to `skills.cgr.dev`, `uploads.cgr.dev`, and the blob storage host in the next section.

Signing in through a browser also reaches the login hosts described in [Troubleshoot chainctl login](/platform/chainctl-usage/authentication-options/#troubleshoot-chainctl-login).

## Third-party hosts

| Hostname | Needed for |
|----------|------------|
| `9236a389bd48b984df91adc1bc924620.r2.cloudflarestorage.com` | Downloading skill files. Both `skills.cgr.dev` and `uploads.cgr.dev` serve skill content from this Cloudflare R2 host. |
| `tuf-repo-cdn.sigstore.dev` | Checking signatures. `chainctl skills verify`, the `--verify` flag of `pull` and `install`, and `cosign verify` all fetch the Sigstore trust root from this host. |

The same Cloudflare R2 host serves Chainguard Containers and Chainguard Libraries, so you may have allowed it already. For those products, refer to [Chainguard Containers network requirements](/chainguard/containers/registry/network-requirements/) and [Chainguard Libraries network requirements](/chainguard/libraries/introduction/network-requirements/).

## Hosts by task

If you allow hosts per workflow, use the following table to find the hosts each task needs:

| Task | Hosts |
|------|-------|
| Browse the public registry with `chainctl skills list` | `console-api.enforce.dev`, `issuer.enforce.dev` |
| Describe or pull a public or hardened skill | `skills.cgr.dev`, Cloudflare R2 host |
| Install a skill | `skills.cgr.dev` or `uploads.cgr.dev`, Cloudflare R2 host, `console-api.enforce.dev`, `issuer.enforce.dev` |
| Push a skill | `uploads.cgr.dev`, `console-api.enforce.dev`, `issuer.enforce.dev` |
| Harden a skill and download the result | `uploads.cgr.dev`, `skills.cgr.dev`, Cloudflare R2 host, `console-api.enforce.dev`, `issuer.enforce.dev` |
| Verify a signature | `skills.cgr.dev`, Cloudflare R2 host, `tuf-repo-cdn.sigstore.dev`, plus `console-api.enforce.dev` and `issuer.enforce.dev` for skills in your organization's private registry |
| Use the Public Skills MCP server | `skills.cgr.dev`, `issuer.enforce.dev` |
