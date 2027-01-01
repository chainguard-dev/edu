---
title: "Post-quantum cryptography in Chainguard Containers"
linktitle: "Post-quantum cryptography"
type: "article"
description: "Learn how Chainguard Containers use post-quantum key exchange by default, how to check that your connections use it, and what you still need to plan for."
date: 2026-12-03T00:00:00+00:00
lastmod: 2026-12-18T00:00:00+00:00
draft: false
tags: ["Chainguard Containers", "Security"]
images: []
weight: 35
toc: true
---

Chainguard Containers use post-quantum key exchange for TLS 1.3 by default. When your application connects to a server that also supports it, post-quantum key exchange protects the connection against "harvest now, decrypt later" attacks, in which an attacker records encrypted traffic today to decrypt it once quantum computers can break classical cryptography.

Post-quantum key exchange is on in Chainguard Containers on every plan, including the [Chainguard Starter and Chainguard Team](/get-started/plan-types/self-serve-plans/) plans. You don't need a FIPS container image to get post-quantum key exchange. Choose a FIPS container image only when a framework such as FedRAMP requires a validated cryptographic module. For more on FIPS container images and post-quantum cryptography, refer to [Verify that Chainguard FIPS containers are configured to use FIPS modules](/platform/fips/verify-fips/).

## How post-quantum key exchange works in Chainguard Containers

NIST standardized three post-quantum algorithms in 2024:

* ML-KEM ([FIPS 203](https://csrc.nist.gov/pubs/fips/203/final)), for key exchange
* ML-DSA ([FIPS 204](https://csrc.nist.gov/pubs/fips/204/final)), for digital signatures
* SLH-DSA ([FIPS 205](https://csrc.nist.gov/pubs/fips/205/final)), for hash-based digital signatures

Chainguard Containers use ML-KEM for TLS 1.3 key exchange by default. Most connections use a *hybrid* key exchange, which pairs a classical algorithm with ML-KEM as defined in [RFC 10024](https://www.rfc-editor.org/info/rfc10024/). A hybrid connection stays secure as long as either algorithm holds.

The OpenSSL configuration in Chainguard Containers lists key exchange groups in this order of preference:

1. Hybrid groups: `X25519MLKEM768` and `SecP256r1MLKEM768`
1. Pure ML-KEM and the CNSA 2.0 hybrid: `MLKEM1024` and `SecP384r1MLKEM1024`
1. Classical elliptic curves, such as `x25519` and `secp256r1`

During the TLS handshake, the client and server agree on the most preferred group they both support. If the server supports post-quantum key exchange, the connection uses it. If it doesn't, the connection falls back to a classical elliptic curve, so it keeps working.

Post-quantum key exchange requires TLS 1.3. A connection that negotiates TLS 1.2 uses classical key exchange.

For the full list of groups, cipher suites, and signature schemes, refer to the [OpenSSL 4.0 configuration](/chainguard/chainguard-os/openssl-4.0/) reference.

## Software that uses post-quantum key exchange by default

The following runtimes and TLS libraries in Chainguard Containers use `X25519MLKEM768` for TLS 1.3 key exchange by default:

* OpenSSL 3.5 and later, and software linked against it, such as Python and Node.js
* Go 1.24 and later
* Java 27 and later
* BoringSSL, used by software such as Envoy and Bun
* rustls, used by software such as Deno

OpenSSH 10 and later uses the hybrid `mlkem768x25519-sha256` key exchange for SSH by default.

OpenSSL also supports ML-DSA and SLH-DSA, but TLS connections use them only if you configure certificates and keys that use those algorithms.

## Check whether a connection uses post-quantum key exchange

To find out which key exchange group a TLS connection negotiates, connect to the server with `openssl s_client`. The following command runs `openssl` in the public `wolfi-base` container image. The `openssl` client in `wolfi-base` supports post-quantum key exchange, so this command shows whether the server you connect to supports it too. Replace `[[HOST]]` with the hostname of the server you want to check:

```shell
docker run --rm cgr.dev/chainguard/wolfi-base sh -c \
  'apk add -q openssl && openssl s_client -connect [[HOST]]:443 </dev/null 2>/dev/null | grep -E "Negotiated TLS1.3 group|Peer Temp Key"'
```

If the connection uses post-quantum key exchange, the output names a group that includes ML-KEM:

```output
Negotiated TLS1.3 group: X25519MLKEM768
```

If the connection uses classical key exchange, the output names a classical key type instead:

```output
Peer Temp Key: X25519, 253 bits
```

This output means the server doesn't support post-quantum key exchange, or the connection used TLS 1.2.

To check which key exchange OpenSSH in Chainguard Containers tries first, print the client's default configuration with `ssh -G`. This command doesn't connect to anything, so the hostname `localhost` is only a stand-in:

```shell
docker run --rm cgr.dev/chainguard/wolfi-base sh -c \
  'apk add -q openssh-client && ssh -G localhost 2>/dev/null | grep -i "^kexalgorithms"'
```

The output lists key exchange algorithms in order of preference:

```output
kexalgorithms mlkem768x25519-sha256,sntrup761x25519-sha512,...
```

The first algorithm, `mlkem768x25519-sha256`, is the post-quantum hybrid. When you connect to an SSH server that also supports it, the connection uses it. Otherwise, the connection uses the first algorithm in the list that the server supports.

## Keep post-quantum key exchange working

Post-quantum key exchange is on by default in Chainguard Containers, so applications that use the TLS defaults of their runtime get it without configuration. A few things can still keep a connection from using it:

* **Application TLS settings.** An application that sets its own list of key exchange groups or curves overrides the container image's defaults. Remove the override, or add the post-quantum groups to it.
* **Older TLS versions.** An application or server limited to TLS 1.2 can't use post-quantum key exchange, so make sure both sides of the connection allow TLS 1.3. For example, Envoy limits its connections to upstream servers to TLS 1.2 by default. To use post-quantum key exchange on those connections, set `common_tls_context.tls_params.tls_maximum_protocol_version` to `TLSv1_3` in the cluster's `UpstreamTlsContext`.
* **The other side of the connection.** The server or client you connect to must also support post-quantum key exchange.
* **Network appliances.** Firewalls, proxies, and other appliances that inspect TLS traffic often support only classical algorithms. Some force the connection to fall back to classical key exchange. Others drop the connection, because the post-quantum key share makes the first handshake message larger than they expect. If connections fail after you start using post-quantum key exchange, check these appliances, and ask your vendor about post-quantum support.

To pick up the latest cryptography updates, pull new builds of your container images regularly.

## What Chainguard Containers don't cover

Post-quantum key exchange protects data in transit. A full post-quantum migration also involves parts of your system that sit outside the container image:

* **Certificates and PKI.** The certificates your services present, and the certificate authorities that issue them, still use classical signatures unless you replace them with ML-DSA certificates.
* **Code and artifact signing.** Signatures on your own software use whatever algorithm your signing tools use.
* **Data at rest.** Key exchange for TLS doesn't change how stored data is encrypted.

{{< note >}}
If your systems must meet the CNSA 2.0 suite, use `MLKEM1024` for key exchange, or `SecP384r1MLKEM1024` if you need a hybrid, and `mldsa87` for signatures. Chainguard Containers support these algorithms, but meeting CNSA 2.0 also depends on how you configure and deploy your full system.
{{< /note >}}

## Learn more

* [OpenSSL 4.0 configuration](/chainguard/chainguard-os/openssl-4.0/) lists every key exchange group, cipher suite, and signature scheme, and which ones are on by default.
* [Cryptography Bills of Materials (CBOMs) for Chainguard Containers](/chainguard/containers/security-and-compliance/cboms/) explains how to list the post-quantum algorithms and default TLS groups in a container image.
* [Verify that Chainguard FIPS containers are configured to use FIPS modules](/platform/fips/verify-fips/) covers post-quantum cryptography in FIPS container images.
* [NIST's post-quantum cryptography project](https://csrc.nist.gov/projects/post-quantum-cryptography) explains the standards and NIST's migration guidance.
