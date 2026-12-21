---
title: "Cryptography Bills of Materials (CBOMs) for Chainguard Containers"
linktitle: "CBOMs"
type: "article"
description: "Learn what the Cryptography Bill of Materials (CBOM) in a Chainguard container image covers, how to retrieve it with Cosign, and how to query it for post-quantum algorithms, TLS defaults, and FIPS certificates."
date: 2026-12-18T00:00:00+00:00
lastmod: 2026-12-18T00:00:00+00:00
draft: false
tags: ["Chainguard Containers", "SBOM", "Security"]
images: []
weight: 25
toc: true
---

A Cryptography Bill of Materials (CBOM) is an inventory of the cryptography in a piece of software: the cryptographic libraries, the algorithms they provide, and the protocols they implement. Where a Software Bill of Materials (SBOM) answers "which packages are in this container image?", a CBOM answers "which cryptography is in this container image?"

Regulators and auditors increasingly ask for that inventory, especially as organizations plan their move to post-quantum cryptography. A CBOM lets you answer from data instead of by inspecting packages by hand. For example, you can identify which algorithms an image offers, which ones are post-quantum, which key exchange groups TLS uses by default, and which FIPS certificates cover the cryptographic module.

Chainguard includes CBOM data in the signed CycloneDX SBOM attestation of each Chainguard container image. This guide explains what that CBOM covers, how to retrieve it, and how to query it.

## Prerequisites

To follow the examples in this guide, you need:

* Access to your organization's registry. To configure Docker credentials, which Cosign also uses, run `chainctl auth configure-docker`.
* [Cosign](/open-source/sigstore/cosign/how-to-install-cosign/), version 2.2.1 or later, to download the CBOM from the command line
* [jq](https://jqlang.github.io/jq/download/), to query the CBOM

## What the CBOM covers

The CBOM in a Chainguard container image describes the OpenSSL libraries in the image:

* **Cryptographic modules.** Each OpenSSL provider that the image loads, such as the OpenSSL default provider or the Chainguard FIPS Provider for OpenSSL, with its version.
* **Algorithms.** Every algorithm each provider offers, including block ciphers, hashes, signatures, key exchange, and key derivation functions. Each algorithm lists its family, parameter set, and object identifier (OID), and, for many algorithms, its classical and NIST quantum security levels.
* **Protocols.** The TLS 1.3, TLS 1.2, and DTLS 1.2 implementations in `libssl`, with their cipher suites, key exchange groups, and signature schemes, including which ones are on by default.
* **Certifications.** In FIPS container images, the FIPS 140-3 certificate and entropy source certificate of the FIPS provider.

Chainguard generates this data at build time by running a probe against the image's OpenSSL libraries, so the CBOM reflects the configuration that ships in that specific image.

Keep the following limits in mind when you use the CBOM:

* **The CBOM lists what OpenSSL supports, not what your application uses.** An algorithm in the CBOM is available to software that calls OpenSSL. Whether your application uses it depends on your code and configuration.
* **The CBOM covers OpenSSL only.** Cryptography that doesn't go through OpenSSL, such as Go's standard library, Java's built-in providers, BoringSSL, or rustls, doesn't appear in it. A container image without OpenSSL, such as `static`, still has a CycloneDX attestation, but it contains no cryptographic assets.
* **The CBOM is available to customers only.** CycloneDX attestations, and the CBOM data inside them, are available for container images in your organization's registry at `cgr.dev/[[ORGANIZATION]]`. Container images in the public `cgr.dev/chainguard` registry don't have them.
* **Older builds don't have a CBOM.** Chainguard added CBOM data to new builds in stages, finishing on December 18, 2026, and doesn't add it to existing builds. A build from before that date might have a CycloneDX attestation without CBOM data. To get a CBOM, pull a build of the image from after that date. A tag that Chainguard no longer rebuilds, such as an older patch release, doesn't get one.

## Retrieve the CBOM

The CBOM is part of the CycloneDX SBOM attestation, so you retrieve it the same way you retrieve that SBOM: with Cosign, or from the Chainguard Console. For more on attestations, refer to [How to retrieve SBOMs and attestations for Chainguard Containers](/chainguard/containers/security-and-compliance/retrieve-image-sboms/).

### Download the CBOM with Cosign

The following command downloads the CycloneDX attestation for the `python` container image, extracts the CycloneDX document, and saves it to `python-cbom.json`. Replace `[[ORGANIZATION]]` with the name of your Chainguard organization:

```shell
cosign download attestation \
  --platform linux/amd64 \
  --predicate-type https://cyclonedx.org/bom \
  cgr.dev/[[ORGANIZATION]]/python | jq -rs 'map(.payload // empty) + map(.dsseEnvelope.payload // empty) | first' | base64 -d | jq '.predicate' > python-cbom.json
```

The file is a CycloneDX 1.7 document. It contains the image's SBOM, with each installed package as a `library` component, and the CBOM, with each algorithm and protocol as a `cryptographic-asset` component. Because the CBOM is part of a signed attestation, you can verify it with Cosign like any other Chainguard attestation. For details, refer to [Verifying Chainguard Containers and metadata signatures with Cosign](/chainguard/containers/security-and-compliance/verifying-chainguard-images-and-metadata-signatures-with-cosign/).

### Download the CBOM from the Chainguard Console

To download the same CycloneDX document from the [Chainguard Console](https://console.chainguard.dev):

1. In the navigation menu, under **Containers**, click **Images**.
1. Click the container image you want, such as `python`.
1. Click the **SBOM** tab.
1. If the image has more than one version or architecture, select the one you want from the drop-down menus above the package table.
1. Click **Download**, and then click **CycloneDX**.

The Console saves the CycloneDX document as a JSON file. To use it with the examples in this guide, replace `python-cbom.json` in each command with the name of the file you downloaded.

## How the CBOM is structured

The CBOM follows the [CycloneDX CBOM specification](https://cyclonedx.org/capabilities/cbom/). It uses three parts of the CycloneDX document:

* **Components.** The OpenSSL providers and `libssl` appear as `library` components, with a `bom-ref` such as `library/openssl/default@4.0.4` or `library/openssl/fips@3.6.0`. Each algorithm and protocol appears as a `cryptographic-asset` component. Its `cryptoProperties` field holds the details, such as `algorithmProperties.algorithmFamily`, `algorithmProperties.primitive`, and `algorithmProperties.nistQuantumSecurityLevel` for an algorithm, or `protocolProperties.cipherSuites` for a protocol.
* **Dependencies.** Each provider's entry in the `dependencies` array lists the algorithms it offers in its `provides` field. Each protocol's entry lists the algorithms it uses in its `dependsOn` field.
* **Properties.** Chainguard adds properties with the `chainguard:cbom:` prefix for details that the CycloneDX schema doesn't cover.

The following table describes the Chainguard properties:

| Property | Found on | Description |
|---|---|---|
| `chainguard:cbom:openssl:provider` | Providers and algorithms | The OpenSSL provider that offers the algorithm, such as `default`, `legacy`, or `fips` |
| `chainguard:cbom:tls:enabledByDefault` | Protocols | Whether the protocol version is on in the image's default OpenSSL configuration |
| `chainguard:cbom:tls:defaultGroups` | Protocols | The key exchange groups the protocol offers by default |
| `chainguard:cbom:tls:defaultCipherSuites` | Protocols | The cipher suites the protocol offers by default |
| `chainguard:cbom:discovery:probe` | All CBOM components | The path of the probe that found the component |
| `chainguard:cbom:discovery:reportedNames` | Algorithms | The names OpenSSL reports for the algorithm |

{{< note >}}
Not every algorithm in the CBOM has a `nistQuantumSecurityLevel`. The post-quantum algorithms ML-KEM, ML-DSA, and SLH-DSA have one, as do AES and some SHA-2 and SHA-3 hashes. Classical public-key algorithms such as RSA, ECDSA, and ECDH don't have one, and neither do some other algorithms, such as HMAC and ChaCha20. A missing level doesn't mean an algorithm is or isn't quantum-resistant. To find the post-quantum algorithms, filter on the algorithm family, as the next section shows.
{{< /note >}}

## Query the CBOM

The examples in this section use jq to answer common questions with the `python-cbom.json` file you downloaded earlier.

### Summarize the cryptographic assets

To count the cryptographic assets by type, run the following command:

```shell
jq -r '[.components[] | select(.type == "cryptographic-asset") | .cryptoProperties.algorithmProperties.primitive // .cryptoProperties.assetType] | group_by(.) | map("\(.[0]): \(length)")[]' python-cbom.json
```

The output lists each algorithm primitive, such as `block-cipher` or `kem` (key encapsulation mechanism), and the `protocol` asset type, with a count for each:

```output
ae: 13
block-cipher: 28
hash: 17
kdf: 12
kem: 3
key-agree: 3
key-wrap: 6
mac: 8
pke: 2
protocol: 3
signature: 29
stream-cipher: 1
xof: 4
```

The counts vary by image and by build.

### List the post-quantum algorithms

To list the NIST post-quantum algorithms in the image and their NIST quantum security levels, filter on the ML-KEM, ML-DSA, and SLH-DSA algorithm families:

```shell
jq -r '.components[] | select(.cryptoProperties.algorithmProperties.algorithmFamily | IN("ML-KEM", "ML-DSA", "SLH-DSA")) | "\(.name): level \(.cryptoProperties.algorithmProperties.nistQuantumSecurityLevel)"' python-cbom.json
```

The output begins like the following:

```output
ML-DSA-44: level 2
ML-DSA-65: level 3
ML-DSA-87: level 5
ML-KEM-1024: level 5
ML-KEM-512: level 1
ML-KEM-768: level 3
SLH-DSA-SHA2-128f: level 1
...
```

For more on how Chainguard Containers use these algorithms, refer to [Post-quantum cryptography in Chainguard Containers](/chainguard/containers/security-and-compliance/post-quantum-cryptography/).

### Check the default TLS key exchange groups

To find which key exchange groups each protocol offers by default, read the `chainguard:cbom:tls:defaultGroups` property of each protocol:

```shell
jq -r '.components[] | select(.cryptoProperties.assetType == "protocol") | .name as $protocol | .properties[] | select(.name == "chainguard:cbom:tls:defaultGroups") | "\($protocol): \(.value)"' python-cbom.json
```

The output shows that TLS 1.3 offers post-quantum and hybrid groups by default, and TLS 1.2 offers classical groups only:

```output
TLSv1.3: secp256r1, secp384r1, secp521r1, x25519, MLKEM1024, SecP256r1MLKEM768, X25519MLKEM768, SecP384r1MLKEM1024
TLSv1.2: secp256r1, secp384r1, secp521r1, x25519
DTLSv1.2: secp256r1, secp384r1, secp521r1, x25519
```

### Count the algorithms each provider offers

To check which OpenSSL providers the image loads and how many cryptographic assets each one offers, read the `provides` field of each library's dependency entry:

```shell
jq -r '.dependencies[] | select(.ref | startswith("library/")) | select(.provides) | "\(.ref): \(.provides | length)"' python-cbom.json
```

The output names each provider and `libssl`, with a count of the algorithms or protocols each one offers:

```output
library/openssl/default@4.0.4: 120
library/openssl/legacy@4.1.1: 6
library/openssl/libssl: 3
```

The `legacy` provider is the Chainguard Legacy Allowed provider. It offers a few older algorithms, such as MD4 and MD5, for uses that don't depend on their security, for example checksums that existing file formats and services require. Chainguard container images load it by default. To turn it off, set the `CHAINGUARD_LEGACY_ALLOWED` environment variable to `0`. For more on the legacy provider, refer to [FIPS and non-approved algorithms](/platform/fips/non-approved-algorithms/).

### Check the FIPS certificates in a FIPS container image

In a FIPS container image, the FIPS provider component links to its NIST certificates. Download the CBOM for a FIPS container image, such as `python-fips`, the same way as earlier, and save it to `python-fips-cbom.json`. Then run the following command:

```shell
jq '.components[] | select(.type == "library" and any(.externalReferences[]?; .type == "certification-report")) | {name, version, certificates: [.externalReferences[] | select(.type == "certification-report") | .url]}' python-fips-cbom.json
```

The output names the FIPS provider, its version, and links to its CMVP certificate and entropy source validation certificate:

```output
{
  "name": "Chainguard FIPS Provider for OpenSSL",
  "version": "3.6.0",
  "certificates": [
    "https://csrc.nist.gov/projects/cryptographic-module-validation-program/certificate/5523",
    "https://csrc.nist.gov/projects/cryptographic-module-validation-program/entropy-validations/certificate/191"
  ]
}
```

Each algorithm in a FIPS container image's CBOM also has a `certificationLevel` of `fips140-3-l1`. In other container images, algorithms have a `certificationLevel` of `none`.

## Detect post-quantum support from the package list

Chainguard packages that implement a post-quantum standard depend on an empty *SBOM indicator* package named for that standard. For example, OpenSSL's `libcrypto` package depends on `PQC-MLKEM`, and its `libssl` package depends on `PQC-RFC-10024`. Indicator packages appear in the package list of both the SPDX and CycloneDX SBOMs, including the SBOMs of public container images, so any tool that reads an SBOM can detect post-quantum support without parsing the CBOM.

Indicator packages also cover cryptography that the CBOM doesn't, such as libsodium, Nettle, and OpenJDK.

The following table lists the indicator packages and the standard each one indicates:

| Indicator package | Standard |
|---|---|
| `PQC-MLKEM` | ML-KEM key encapsulation ([FIPS 203](https://csrc.nist.gov/pubs/fips/203/final)) |
| `PQC-MLDSA` | ML-DSA signatures ([FIPS 204](https://csrc.nist.gov/pubs/fips/204/final)) |
| `PQC-SLHDSA` | SLH-DSA signatures ([FIPS 205](https://csrc.nist.gov/pubs/fips/205/final)) |
| `PQC-RFC-10024` | Hybrid post-quantum key exchange in TLS 1.3 ([RFC 10024](https://www.rfc-editor.org/info/rfc10024/)) |
| `PQC-FIPS-203`, `PQC-FIPS-204`, `PQC-FIPS-205` | ML-KEM, ML-DSA, and SLH-DSA inside a FIPS 140-3 validated module |

In FIPS container images, the `PQC-FIPS-*` packages are dependencies of the validated module's own indicator package, such as `NIST-CMVP-5523`. They indicate that the validated module implements the standard. For more on `NIST-CMVP-*` packages, refer to [SBOM indicators](/platform/fips/verify-fips/#sbom-indicators).

To list the post-quantum indicator packages in the CycloneDX document you downloaded earlier, run the following command:

```shell
jq -r '.components[] | select(.name | startswith("PQC-")) | .name' python-cbom.json | sort -u
```

The output lists each indicator package in the image:

```output
PQC-MLDSA
PQC-MLKEM
PQC-RFC-10024
PQC-SLHDSA
```

## Learn more

* [Post-quantum cryptography in Chainguard Containers](/chainguard/containers/security-and-compliance/post-quantum-cryptography/) explains how Chainguard Containers use post-quantum key exchange by default.
* [How to retrieve SBOMs and attestations for Chainguard Containers](/chainguard/containers/security-and-compliance/retrieve-image-sboms/) lists every attestation type Chainguard publishes.
* [Verify that Chainguard FIPS containers are configured to use FIPS modules](/platform/fips/verify-fips/) covers FIPS modules and post-quantum cryptography in FIPS container images.
* The [CycloneDX CBOM guide](https://cyclonedx.org/capabilities/cbom/) describes the CBOM format in full.
