---
title: "AI Documentation Security"
lead: "Security and transparency for AI-ready documentation"
description: "Learn about the security measures and compilation process for Chainguard's AI documentation bundles"
type: "article"
date: 2025-07-30T10:00:00+00:00
lastmod: 2026-12-09T14:33:09+00:00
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

Chainguard's AI documentation bundles are compiled with multiple security measures to ensure developers can trust the content they're using with AI coding assistants. This page details our security practices and compilation process.

## Security Measures

### 1. Automated Security Scanning

Every build checks the bundle before it publishes anything:

- **Credential scan**: The build fails if the bundle contains a pattern that looks like an AWS access key, a GitHub token (`ghp_` or `ghs_`), or an `sk-` API key. The build log reports only line numbers, so a suspected key never appears in a public log.
- **Example key replacement**: The compiler replaces Tailscale `tskey-client-` example keys with a placeholder.
- **Bundle size limit**: The build fails if the compiled bundle exceeds 50 MB.
- **Source filtering**: The compiler reads only the Markdown files under `content/` and the dfc mappings file.

### 2. Cryptographic Signatures

The container image, `ghcr.io/chainguard-dev/ai-docs`, is signed with Sigstore Cosign:

- **Keyless signing**: The build signs with a short-lived certificate issued to the edu repository's GitHub Actions workflow, so no long-lived signing key exists.
- **Transparency log**: Each signature is recorded in Rekor.
- **Signed by digest**: The signature covers the image's immutable digest, not a tag.

The bundle you download directly isn't signed. To get a copy you can verify, extract the bundle from the signed container image.

### 3. Content Integrity

The container image carries a `checksums.txt` file with SHA-256 checksums for the bundle and the package catalog. The image's `verify` command checks them, and its `extract` command runs `verify` before it copies any file.

## Compilation Process

### Source Repositories

Documentation is compiled from the **chainguard-dev/edu** repository:

1. **Documentation pages**: every page published on this site
2. **Dockerfile Converter mappings**: the package and image mappings from **chainguard-dev/dfc**, which a nightly job copies into the edu repository

### Build Environment

- **GitHub Actions**: Secure, ephemeral build environment
- **Restricted Egress**: Network access limited to required endpoints via [StepSecurity Harden Runner](https://github.com/step-security/harden-runner)
- **Minimal Permissions**: Only required repository access

### What Gets Filtered

During compilation, the compiler removes HTML comments and replaces Tailscale `tskey-client-` example keys with `tskey-client-EXAMPLE_KEY_REPLACED`. It redacts nothing else. When the credential scan finds a key pattern, the build fails instead, and the source page has to be fixed before the bundle can publish.

## Verification Guide

### Container Image Verification

Verify the container image signature before pulling documentation:

```bash
cosign verify ghcr.io/chainguard-dev/ai-docs:latest \
  --certificate-identity-regexp ".*github.com/chainguard-dev/edu.*" \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

### Bundle integrity

Check the bundle against the image's checksums:

```bash
docker run --rm ghcr.io/chainguard-dev/ai-docs:latest verify
```

After you extract the bundle, you can check the extracted files the same way:

```bash
cd chainguard-ai-docs
sha256sum -c checksums.txt
```

## Build Frequency

- **Scheduled Builds**: Nightly at 2 AM UTC
- **On-Demand**: Triggered by documentation changes and by changes to the compilation scripts
- **Container Distribution**: Updated container pushed to GHCR on each build

## Security Reporting

If you discover a security issue:

1. **Do NOT** open a public issue
2. Email security@chainguard.dev
3. Include:
   - Description of the issue
   - Steps to reproduce
   - Potential impact

## FAQ

### Why does an example key read EXAMPLE_KEY_REPLACED?

The compiler replaces Tailscale `tskey-client-` example keys with this placeholder, so the published bundle doesn't trigger secret-scanning alerts.

### Can I build the bundle myself?

Yes! The compilation scripts are open source:

```bash
git clone https://github.com/chainguard-dev/edu
cd edu
python3 scripts/compile_docs.py
```

The compiler reads only the edu repository, so a clone is all it needs. It writes the bundle to `static/downloads/chainguard-complete-docs.md`.

### How do I verify the build logs?

Build logs are public on GitHub Actions:

- [View Build Logs](https://github.com/chainguard-dev/edu/actions/workflows/compile-ai-docs-from-gcs.yaml)

### What if verification fails?

1. Ensure you have the latest version of cosign
2. Check your internet connection (for transparency log verification)
3. Pull the image again with `docker pull ghcr.io/chainguard-dev/ai-docs:latest`
4. Report persistent issues to support@chainguard.dev

## Additional Resources

- [Sigstore Documentation](https://docs.sigstore.dev/)
- [Cosign Installation](https://docs.sigstore.dev/cosign/system_config/installation/)
- [Supply Chain Security](https://slsa.dev/)
- [Chainguard Security Practices](https://security.chainguard.dev/)
