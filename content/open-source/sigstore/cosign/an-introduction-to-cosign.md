---
title: "An introduction to Cosign"
linktitle: "Introduction"
type: "article"
lead: "How Chainguard uses Cosign to sign its container images, and how you can verify them"
description: "Learn what Cosign is, how Chainguard uses it to sign Chainguard Containers, and how to verify those signatures and sign your own artifacts"
date: 2022-07-19T08:49:31+00:00
lastmod: 2026-12-10T00:00:00+00:00
draft: false
tags: ["Cosign", "Overview"]
images: []
menu:
  docs:
    parent: "cosign"
weight: 10
toc: true
---

[Cosign](https://docs.sigstore.dev/cosign/) is an open source tool from the [Sigstore](https://www.sigstore.dev/) project that signs and verifies software artifacts. It stores signatures in an OCI (Open Container Initiative) registry alongside the artifacts they sign. Cosign was built with container images in mind, but it can also sign SBOMs (software bills of materials), blobs, Helm charts, and other files.

Chainguard signs every Chainguard Container, along with its attestations, with Sigstore. Cosign is the tool you use to check those signatures. A valid signature confirms that a container image came from Chainguard and that no one changed it after Chainguard built it.

This page explains how Chainguard signs its container images, shows you how to verify one with Cosign, and shows you how to sign your own artifacts.

## Why Chainguard signs its container images

A container image passes through many hands before it runs in your cluster: registries, mirrors, CI pipelines, and caches. Attacks such as the [SolarWinds](https://www.businessinsider.com/solarwinds-hack-explained-government-agencies-cyber-security-2020-12) and [Codecov](https://www.reuters.com/technology/codecov-hackers-breached-hundreds-restricted-customer-sites-sources-2021-04-19/) breaches showed how attackers can tamper with software on its way to users.

A signature answers two questions about a container image:

* **Who built it?** The signature ties the container image to a verified identity, such as Chainguard's release workflow.
* **Has it changed since?** The signature covers the container image's digest, so any change to the image breaks the signature.

Chainguard also signs *attestations* for each container image. An attestation is signed metadata about an artifact, such as an SBOM or a record of how the image was built. Because the attestations are signed, you can trust that an SBOM describes the container image it's attached to.

## How keyless signing works

Chainguard signs its container images with *keyless signing*, the signing method that Sigstore recommends. Despite the name, keyless signing still uses keys. The difference is that the keys are short-lived, so there's no long-lived private key to store, rotate, or leak.

Keyless signing works in these steps:

1. The signer, such as a CI workflow, proves its identity with an OpenID Connect (OIDC) token.
1. Sigstore's certificate authority, [Fulcio](https://www.chainguard.dev/supply-chain-security-101/what-is-sigstore-fulcio), issues a short-lived certificate that binds a new, temporary key pair to that identity.
1. Cosign signs the artifact with the temporary private key and then discards the key.
1. Sigstore's transparency log, [Rekor](https://www.chainguard.dev/supply-chain-security-101/what-is-sigstore-rekor), records the signature. The record proves that the signature was made while the certificate was valid.

When you verify a keyless signature, you don't check it against a public key. Instead, you tell Cosign which identity and OIDC issuer you expect, and Cosign confirms that the certificate matches them.

Chainguard signs container images with these identities:

* In the public registry, `cgr.dev/chainguard`, a GitHub Actions release workflow in the `chainguard-images/images` repository signs each Free container image.
* In your organization's private registry, Chainguard signs each Production container image with one of two Chainguard identities in your organization. The `image-syncer` identity signs container images imported from the Chainguard Containers catalog, and the `custom-image-builder` identity signs container images customized for your organization, such as those built with [Custom Assembly](/chainguard/containers/custom-assembly/overview/).

## Verify a Chainguard Container with Cosign

To follow this example, [install Cosign](/open-source/sigstore/cosign/how-to-install-cosign/) and [jq](https://jqlang.org/).

The following command verifies the signature on the Free `go` container image. The `--certificate-oidc-issuer` and `--certificate-identity` flags tell Cosign to accept only signatures made by Chainguard's release workflow:

```shell
cosign verify \
  --certificate-oidc-issuer=https://token.actions.githubusercontent.com \
  --certificate-identity=https://github.com/chainguard-images/images/.github/workflows/release.yaml@refs/heads/main \
  cgr.dev/chainguard/go | jq
```

If the signature is valid, Cosign lists the checks it performed, followed by the signature details as JSON:

```output
Verification for cgr.dev/chainguard/go --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - Existence of the claims in the transparency log was verified offline
  - The code-signing certificate was verified using trusted certificate authority certificates
```

If the container image wasn't signed by that identity, or if it changed after signing, the command fails with an error.

You can verify a container image's SBOM attestation the same way. The `--type` flag selects the SPDX SBOM attestation:

```shell
cosign verify-attestation \
  --type https://spdx.dev/Document \
  --certificate-oidc-issuer=https://token.actions.githubusercontent.com \
  --certificate-identity=https://github.com/chainguard-images/images/.github/workflows/release.yaml@refs/heads/main \
  cgr.dev/chainguard/go | jq
```

Container images in your organization's private registry use a different issuer and identities. For the commands to verify them, and to download attestations, refer to [Verifying Chainguard Containers and metadata signatures with Cosign](/chainguard/containers/security-and-compliance/verifying-chainguard-images-and-metadata-signatures-with-cosign/).

## Sign your own container images

You can also use Cosign to sign the container images you build, such as images built on top of a Chainguard Container. The examples in this section use [Docker Hub](https://hub.docker.com/) to store the signature. They use a repository named `demo-container` that holds a container image. To follow along, log in to Docker Hub on your machine, then set a variable to your Docker Hub username. Replace `[[DOCKER_HUB_USERNAME]]` with your username:

```sh
DH_USERNAME=[[DOCKER_HUB_USERNAME]]
```

### Sign with keyless signing

Sign the container image by its digest rather than its tag. A tag can later point to a different container image, but a digest always identifies the same one, and Cosign warns that signing by tag will be removed in a future release. The following command saves the digest of a container image you've pushed to a registry:

```sh
DIGEST=$(docker inspect --format='{{index .RepoDigests 0}}' $DH_USERNAME/demo-container)
```

Pass the digest to `cosign sign`:

```sh
cosign sign $DIGEST
```

Cosign asks you to agree to have your information stored permanently in the public transparency log:

```output
    The sigstore service, hosted by sigstore a Series of LF Projects, LLC, is provided pursuant to the Hosted Project Tools Terms of Use, available at https://lfprojects.org/policies/hosted-project-tools-terms-of-use/.
    Note that if your submission includes personal data associated with this signed artifact, it will be part of an immutable record.
    This may include the email address associated with the account with which you authenticate your contractual Agreement.
    This information will be used for signing this artifact and will be stored in public transparency logs and cannot be removed later, and is subject to the Immutable Record notice at https://lfprojects.org/policies/hosted-project-tools-immutable-records/.

By typing 'y', you attest that (1) you are not submitting the personal data of any other person; and (2) you understand and agree to the statement and the Agreement terms at the URLs listed above.
Are you sure you would like to continue? [y/N] y
Your browser will now be opened to:
...
```

After you type `y`, a browser window opens and asks you to log in to Sigstore with GitHub, Google, or Microsoft. When the browser shows `Sigstore Authentication Successful!`, you can close the window. Cosign then pushes the signature to your repository.

{{< note >}}
The email address tied to the account you log in with becomes permanently and publicly visible in the Rekor transparency log. This tells others that you signed the artifact, so choose your login account with that in mind.
{{< /note >}}

To verify the signature, pass the signer's email address to `--certificate-identity` and the OIDC provider they logged in with to `--certificate-oidc-issuer`. For example, this command verifies a signature made with a Google account:

```sh
cosign verify \
    --certificate-identity username@gmail.com \
    --certificate-oidc-issuer https://accounts.google.com \
    $DH_USERNAME/demo-container
```

```output
Verification for index.docker.io/[[DOCKER_HUB_USERNAME]]/demo-container:latest --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - Existence of the claims in the transparency log was verified offline
  - The code-signing certificate was verified using trusted certificate authority certificates

[{"critical":{"identity":{"docker-reference":"index.docker.io/[[DOCKER_HUB_USERNAME]]/demo-container"},"image":{"docker-manifest-digest":"sha256:e..."},"type":"cosign container image signature"},"optional":{"1.3.6.1.4.1.57264.1.1":"https://accounts.google.com","Bundle":{"SignedEntryTimestamp":"...","Payload":{"body":"eyJhcGlWZX...X19","integratedTime":...,"logIndex":...,"logID":"..."}},"Issuer":"https://accounts.google.com","Subject":"username@gmail.com"}}]
```

The end of the JSON output shows the issuer and the signer's email address, in this case `"Issuer":"https://accounts.google.com","Subject":"username@gmail.com"`.

### Sign with a key pair

You can also sign with a long-lived key pair. First, generate the key pair:

```sh
cosign generate-key-pair
```

```output
Enter password for private key:
Enter again:
Private key written to cosign.key
Public key written to cosign.pub
```

Sign the container image with the private key. This command uses the `DIGEST` variable from [Sign with keyless signing](#sign-with-keyless-signing), so set it first if you skipped that section. Cosign stores the signature in the registry:

```sh
cosign sign --key cosign.key $DIGEST
```

```output
Enter password for private key:
Signing artifact...
Pushing signature to: index.docker.io/[[DOCKER_HUB_USERNAME]]/demo-container
```

Verify the signature with the public key. The command returns `0` if it finds at least one Cosign signature on the artifact that matches the key, and it prints each valid signature as JSON:

```sh
cosign verify --key cosign.pub $DH_USERNAME/demo-container
```

```output
Verification for index.docker.io/[[DOCKER_HUB_USERNAME]]/demo-container:latest --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - Existence of the claims in the transparency log was verified offline
  - The signatures were verified against the specified public key

[{"critical":{"identity":{"docker-reference":"index.docker.io/[[DOCKER_HUB_USERNAME]]/demo-container:latest"},"image":{"docker-manifest-digest":"sha256:..."},"type":"https://sigstore.dev/cosign/sign/v1"},"optional":{}}]
```

## Next steps

To learn more about verifying Chainguard Containers and signing your own artifacts, read these guides:

* [Verifying Chainguard Containers and metadata signatures with Cosign](/chainguard/containers/security-and-compliance/verifying-chainguard-images-and-metadata-signatures-with-cosign/) covers the private registry, attestations, and scripting.
* [How to retrieve attestations and SBOMs for Chainguard Containers](/chainguard/containers/security-and-compliance/retrieve-image-sboms/) shows how to download and inspect SBOMs.
* [Verifying signatures in air-gapped environments](/open-source/sigstore/cosign/verifying-in-air-gapped-environments/) explains how to verify Chainguard Containers without access to the public Sigstore infrastructure.
* [How to sign a container image with Cosign](/open-source/sigstore/cosign/how-to-sign-a-container-with-cosign/) is a longer tutorial on signing container images.

*An earlier version of this material was published in the [Cosign chapter](https://learning.edx.org/course/course-v1:LinuxFoundationX+LFS182x+2T2022/block-v1:LinuxFoundationX+LFS182x+2T2022+type@sequential+block@204b98f35bca48c194d1868e0356bef1/block-v1:LinuxFoundationX+LFS182x+2T2022+type@vertical+block@2f0ad9cb8f124a39ab555ac8bf1a114c) of the Linux Foundation [Sigstore course](https://learning.edx.org/course/course-v1:LinuxFoundationX+LFS182x+2T2022/home).*
