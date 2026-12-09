---
title: "AI Documentation Security"
lead: "Security and transparency for AI-ready documentation"
description: "Learn about the security measures and compilation process for Chainguard's AI documentation bundles"
type: "article"
date: 2025-07-30T10:00:00+00:00
lastmod: 2026-12-09T14:36:13+00:00
draft: false
images: []
weight: 20
seo:
  robots: "noindex, follow"
menu:
  main:
    identifier: "ai-docs-security"
    parent: ""
    weight: 9999
    hidden: true
---

## Overview

Chainguard compiles its documentation into a bundle for AI tools, published as a downloadable file and inside the `ghcr.io/chainguard-dev/ai-docs` container image. This page describes the checks each build runs, what the compiler changes, and how you can verify what you received.

## Security measures

### Automated scanning

Every build checks the bundle before it publishes anything:

- **Credential scan**: The build fails if the bundle contains a pattern that looks like an AWS access key, a GitHub token (`ghp_` or `ghs_`), or an `sk-` API key. The build log reports only line numbers, so a suspected key never appears in a public log.
- **Example key replacement**: The compiler replaces Tailscale `tskey-client-` example keys with a placeholder.
- **Bundle size limit**: The build fails if the compiled bundle exceeds 50 MB.
- **Source filtering**: The compiler reads only the Markdown files under `content/` and the dfc mappings file.

### Signatures

The container image is signed with Sigstore Cosign:

- **Keyless signing**: The build signs with a short-lived certificate issued to the edu repository's GitHub Actions workflow, so no long-lived signing key exists.
- **Transparency log**: Each signature is recorded in Rekor.
- **Signed by digest**: The signature covers the image's immutable digest, not a tag.

The bundle you download directly isn't signed. To get a copy you can verify, extract the bundle from the signed container image.

### Content integrity

The container image carries a `checksums.txt` file with SHA-256 checksums for the bundle and the package catalog. The image's `verify` command checks them, and its `extract` command runs `verify` before it copies any file.

## How the bundle is compiled

### Sources

The bundle is compiled from the chainguard-dev/edu repository and has two parts:

- **Documentation pages**: Every page published on this site.
- **Dockerfile Converter mappings**: The package and image mappings from chainguard-dev/dfc, which a nightly job copies into the edu repository.

### Build environment

- **Runner**: Each build runs on a fresh GitHub-hosted runner, which GitHub discards when the job ends.
- **Restricted egress**: [StepSecurity Harden-Runner](https://github.com/step-security/harden-runner) blocks network access to any endpoint outside each job's allowlist.
- **Scoped permissions**: The job that compiles the bundle can read the repository, push the container image, and deploy the MCP server, but it can't write to the repository. A separate job opens the pull request that refreshes the downloadable bundle.

### What the compiler changes

The compiler removes HTML comments and replaces Tailscale `tskey-client-` example keys with `tskey-client-EXAMPLE_KEY_REPLACED`. It redacts nothing else. When the credential scan finds a key pattern, the build fails instead, and the source page has to be fixed before the bundle can publish.

## Verify what you received

### Verify the container image

Verify the container image signature before you use the documentation it carries:

```bash
cosign verify ghcr.io/chainguard-dev/ai-docs:latest \
  --certificate-identity-regexp ".*github.com/chainguard-dev/edu.*" \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

### Verify the bundle

Check the bundle against the image's checksums:

```bash
docker run --rm ghcr.io/chainguard-dev/ai-docs:latest verify
```

After you extract the bundle, you can check the extracted files the same way:

```bash
cd chainguard-ai-docs
sha256sum -c checksums.txt
```

## Build schedule

- **Nightly**: A scheduled build runs at 02:00 UTC.
- **On change**: A merge that changes the documentation or the compilation scripts starts a build.
- **Every build**: Each build pushes an updated container image to GHCR.

## Report a security issue

If you find a security issue, don't open a public issue. Email security@chainguard.dev with:

- A description of the issue
- The steps to reproduce it
- Its potential impact

## FAQ

### Why does an example key read EXAMPLE_KEY_REPLACED?

The compiler replaces Tailscale `tskey-client-` example keys with this placeholder, so the published bundle doesn't trigger secret-scanning alerts.

### Can I build the bundle myself?

Yes. The compilation scripts are open source:

```bash
git clone https://github.com/chainguard-dev/edu
cd edu
python3 scripts/compile_docs.py
```

The compiler reads only the edu repository, so a clone is all it needs. It writes the bundle to `static/downloads/chainguard-complete-docs.md`.

### How do I check the build logs?

The build logs are public: see the [compile workflow's runs](https://github.com/chainguard-dev/edu/actions/workflows/compile-ai-docs-from-gcs.yaml) in GitHub Actions.

### What if verification fails?

1. Update Cosign to the latest version.
2. Check your network connection. Cosign fetches the signature from the registry.
3. Pull the image again with `docker pull ghcr.io/chainguard-dev/ai-docs:latest`.
4. If verification still fails, report it to support@chainguard.dev.

## Additional resources

- [Sigstore documentation](https://docs.sigstore.dev/)
- [Cosign installation](https://docs.sigstore.dev/cosign/system_config/installation/)
- [Supply-chain Levels for Software Artifacts (SLSA)](https://slsa.dev/)
- [Chainguard security practices](https://security.chainguard.dev/)
