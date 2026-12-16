---
title: "How to verify file signatures with Cosign"
linktitle: "Verify file signatures"
aliases:
- /open-source/sigstore/rekor/how-to-verify-file-signatures-with-rekor-or-curl/
type: "article"
description: "Use Cosign to verify non-container software artifacts"
lead: "Cosign can verify software artifacts beyond containers"
date: 2022-12-21T15:22:20+01:00
lastmod: 2026-12-10T00:00:00+00:00
draft: false
tags: ["Cosign", "Procedural"]
images: []
menu:
  docs:
    parent: "cosign"
weight: 60
toc: true
---

Chainguard signs the release binaries of its open source tools with [Cosign](https://docs.sigstore.dev/cosign/), so you can confirm that a binary you downloaded came from Chainguard and hasn't been altered.

This tutorial verifies a release of [`apko`](/open-source/build-tools/apko/), a command-line tool for building container images using a declarative language based on YAML. The same method works for any file signed with a Cosign keyless signature.

## Prerequisites

This tutorial assumes you [have Cosign installed](/open-source/sigstore/cosign/how-to-install-cosign/).

## Verifying a binary with Cosign keyless signatures

All `apko` releases include [keyless signatures](/open-source/sigstore/cosign/an-introduction-to-cosign/#how-keyless-signing-works) created with Cosign. Each release publishes a signature file and a signing certificate alongside every binary.

This example uses the `apko_1.5.14_linux_arm64.tar.gz` tar archive from the `apko` [GitHub Release v1.5.14 page](https://github.com/chainguard-dev/apko/releases/tag/v1.5.14).

Copy the following three URLs from the list of assets on that page:

1. The release itself: `https://github.com/chainguard-dev/apko/releases/download/v1.5.14/apko_1.5.14_linux_arm64.tar.gz`
2. The signature file: `https://github.com/chainguard-dev/apko/releases/download/v1.5.14/apko_1.5.14_linux_arm64.tar.gz.sig`
3. The public certificate: `https://github.com/chainguard-dev/apko/releases/download/v1.5.14/apko_1.5.14_linux_arm64.tar.gz.crt`

With these URLs, construct (or copy) the following command to verify the tar archive:

```sh
cosign verify-blob \
  --signature https://github.com/chainguard-dev/apko/releases/download/v1.5.14/apko_1.5.14_linux_arm64.tar.gz.sig \
  --certificate https://github.com/chainguard-dev/apko/releases/download/v1.5.14/apko_1.5.14_linux_arm64.tar.gz.crt \
  --certificate-oidc-issuer "https://token.actions.githubusercontent.com" \
  --certificate-identity "https://github.com/chainguard-dev/apko/.github/workflows/release.yaml@refs/heads/main" \
  https://github.com/chainguard-dev/apko/releases/download/v1.5.14/apko_1.5.14_linux_arm64.tar.gz
```

The command may take a moment to run. When it completes, it prints the following output:

```output
Flag --signature has been deprecated, please use --bundle to provide a signature
Flag --certificate has been deprecated, please use --bundle with --trusted-root to provide the public certificate
Verified OK
```

Cosign v3 prefers a single signature bundle file and warns about the separate `--signature` and `--certificate` flags. The `apko` releases publish a separate signature and certificate, so these flags are still the way to verify them, and you can ignore the warnings.

If any of the URLs are incorrect, if there was a problem with the `apko` release file, if the signature or certificate identity don't match, or if the release file was not signed, Cosign returns an error like the following:

```output
Error: searching log query: [POST /api/v1/log/entries/retrieve][400] searchLogQueryBadRequest {"code":400,"message":"verifying signature: invalid signature when validating ASN.1 encoded signature"}
error during command execution: searching log query: [POST /api/v1/log/entries/retrieve][400] searchLogQueryBadRequest {"code":400,"message":"verifying signature: invalid signature when validating ASN.1 encoded signature"}
```

An error means the artifact wasn't created correctly or the file is corrupted or invalid. Download a fresh copy and verify it again, or try a different version with a working signature.
