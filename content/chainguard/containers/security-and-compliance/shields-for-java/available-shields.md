---
title: "Available shields"
linktitle: "Available shields"
type: "article"
description: "The Java exploit shields that are published, the vulnerability each one guards against, which Java versions need it, and the release that fixes it."
date: 2026-12-09T15:00:00+00:00
lastmod: 2026-12-16T19:00:00+00:00
draft: false
tags: ["Chainguard Containers", "Reference", "Java", "CVE"]
images: []
weight: 8
toc: true
---

This page lists the shields that Chainguard has published. Each one guards against one vulnerability, in the JDK or in a Java library that your application bundles.

To use the first table, find your Java version in the "Needed on" column. If your version is at or past the release in "Fixed in", you already have the fix and don't need the shield.

You don't have to get this exactly right. A shield checks the Java version itself when it loads. On a version that doesn't need it, it does nothing and logs `not needed`.

## Shields for the JDK

| Shield | Version | Vulnerability | Needed on | Fixed in |
| --- | --- | --- | --- | --- |
| `CVE-2026-114938` | `0.1.3` | Java4Shell: crafted Base64 input writes outside a buffer in the JVM | Java 17 to 27, on x86-64 only | 17.0.21.1, 21.0.13.1, 25.0.5.1, 27.0.1.1 |
| `CVE-2026-114940` | `0.1.1` | A TLS client accepts a key exchange from a server that sent no certificate | Java 8, and 11 to 27 | 8u514, 11.0.33.1, 17.0.21.1, 21.0.13.1, 25.0.5.1, 27.0.1.1 |
| `CVE-2026-47063` | `0.1.4` | A forged CMS signature is accepted as valid | Java 8 to 25 | 8u502, 11.0.32, 17.0.20, 21.0.12, 25.0.4 |
| `CVE-2022-34169` | `0.1.3` | A crafted XSLT stylesheet makes the JDK build a corrupt class | Java 8 to 18 | 8u341, 11.0.16, 17.0.4, 18.0.2 |
| `CVE-2022-21449` | `0.1.3` | Psychic Signatures: a blank ECDSA signature is accepted as valid | Java 15 to 18 | 17.0.3, 18.0.1 |
| `CVE-2018-3149` | `0.1.4` | A JNDI lookup loads code from a remote address | Java 8 | 8u191 |

Java4Shell only exists on x86-64 CPUs that have AVX-512 VBMI, because the faulty code is a decoder the JVM uses only there. On other CPUs, arm64 included, the JDK isn't exposed and `shield-fetch` leaves this shield out.

## Shields for libraries

A library shield guards a library that your application bundles. It checks each copy of the library the JVM loads, guards the copies that need it, and stays out of the ones that have the fix.

| Shield | Version | Vulnerability | Library | Fixed in |
| --- | --- | --- | --- | --- |
| `CVE-2021-44228` | `0.1.2` | Log4Shell: Log4j runs a JNDI lookup from a logged message | `org.apache.logging.log4j:log4j-core` 2.0 and later | 2.15.0, or 2.12.2 on 2.12, or 2.3.1 on 2.3 |
| `CVE-2022-22965` | `0.1.3` | Spring4Shell: Spring data binding exposes the class loader | `org.springframework:spring-beans`, on Java 9 to 27 | 5.3.18, or 5.2.20 on 5.2 |
| `CVE-2022-42889` | `0.1.2` | Text4Shell: Commons Text interpolation runs script, DNS, and URL lookups | `org.apache.commons:commons-text` 1.5 and later | 1.10.0 |
| `CVE-2022-1471` | `0.1.2` | SnakeYAML builds any class that a YAML document names | `org.yaml:snakeyaml` 1.0 and later | 2.0 |

Every shield needs Java 8 or later. The "Version" column is the current version of each shield. Earlier versions stay in the registry, and the catalog marks them superseded.

## What each shield refuses

In blocking mode a shield refuses only the input that triggers its vulnerability:

| Shield | What it refuses |
| --- | --- |
| `CVE-2026-114938` | Base64 input whose last one to three bytes end in padding, before the affected decoder runs. |
| `CVE-2026-114940` | A TLS key exchange or end of handshake message that arrives while the server's certificate is still expected. |
| `CVE-2026-47063` | A CMS signature with no signed attributes, when the content it's checked against is itself a DER SET. |
| `CVE-2022-34169` | A generated class with more than 65,535 constants, before the XSLT compiler writes it. |
| `CVE-2022-21449` | An ECDSA signature whose values are zero or out of range. |
| `CVE-2018-3149` | Loading a JNDI object factory class from a remote code base, unless you've set `com.sun.jndi.ldap.object.trustURLCodebase` to `true`. |
| `CVE-2021-44228` | A JNDI lookup from a logged message that can leave the JVM. The lookup returns nothing and logging carries on. |
| `CVE-2022-22965` | Data binding to any property of a class but its names, and to any class loader or protection domain property. |
| `CVE-2022-42889` | A script, DNS, or URL lookup made through the default string interpolator. |
| `CVE-2022-1471` | A YAML tag that names a class outside the safe JDK value types and the types the caller expects. |

## Find the shield in the registry

Each shield is published under its ID in lower case, with a version tag:

```
cgr.dev/ORGANIZATION/shields/java/cve-2026-114938:0.1.3
```

Replace `ORGANIZATION` with your organization's registry path. The shields are there once an owner has turned them on with `chainctl images shields init`. To list them, run `chainctl images repos list --parent ORGANIZATION`. [Load a shield](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/#get-the-shield-and-verify-it) shows how to verify and download one.

## Try a shield

Two demos show a shield blocking a real exploit. Their sources are in [chainguard-demo/exploit-shields](https://github.com/chainguard-demo/exploit-shields):

| Demo | What it shows | Where it runs |
| --- | --- | --- |
| [Log4Shell on Kubernetes](https://github.com/chainguard-demo/exploit-shields/tree/main/log4shell-kubernetes) | A vulnerable application in a local cluster, exploited, then run with shields in log-only mode, then in blocking mode. Uses the `CVE-2021-44228` shield. | Any CPU, x86-64 or arm64. This includes a Mac with Apple Silicon. |
| [Java4Shell](https://github.com/chainguard-demo/exploit-shields/tree/main/java4shell/DEMO.md) | A test program that triggers the bug on a JDK that doesn't have the fix, with and without the `CVE-2026-114938` shield. | Linux on an x86-64 CPU with AVX-512 VBMI only. |

The Java4Shell demo has nothing to show on a Mac with Apple Silicon. Running the x86-64 image there with `--platform linux/amd64` doesn't help: the emulated CPU has no AVX-512, so the JDK isn't exposed and the test program reports `CLEAN` before any shield is loaded.
