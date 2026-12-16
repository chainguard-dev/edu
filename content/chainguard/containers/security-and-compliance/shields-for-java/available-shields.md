---
title: "Available shields"
linktitle: "Available shields"
type: "article"
description: "The Java exploit shields that are published, the vulnerability each one guards against, which Java versions need it, and the release that fixes it."
date: 2026-12-09T15:00:00+00:00
lastmod: 2026-12-16T18:00:00+00:00
draft: false
tags: ["Chainguard Containers", "Reference", "Java", "CVE"]
images: []
weight: 8
toc: true
---

This page lists the shields that Chainguard has published. Each one guards against one vulnerability in the JDK.

To use the table, find your Java version in the "Needed on" column. If your version is at or past the release in "Fixed in", you already have the fix and don't need the shield.

You don't have to get this exactly right. A shield checks the Java version itself when it loads. On a version that doesn't need it, it does nothing and logs `not needed`.

## The shields

| Shield | Vulnerability | Needed on | Fixed in |
| --- | --- | --- | --- |
| `CVE-2026-114938` | Java4Shell: crafted Base64 input writes outside a buffer in the JVM | Java 16 to 27, on x86-64 only | 17.0.21.1, 21.0.13.1, 25.0.5.1, 27.0.1.1 |
| `CVE-2026-47063` | A forged CMS signature is accepted as valid | Java 8 to 25 | 8u502, 11.0.32, 17.0.20, 21.0.12, 25.0.4 |
| `CVE-2022-34169` | A crafted XSLT stylesheet makes the JDK build a corrupt class | Java 8 to 18 | 8u341, 11.0.16, 17.0.4, 18.0.2 |
| `CVE-2022-21449` | Psychic Signatures: a blank ECDSA signature is accepted as valid | Java 15 to 18 | 17.0.3, 18.0.1 |
| `CVE-2018-3149` | A JNDI lookup loads code from a remote address | Java 8 | 8u191 |

Every shield needs Java 8 or later.

## What each shield refuses

In blocking mode a shield refuses only the input that triggers its vulnerability:

| Shield | What it refuses |
| --- | --- |
| `CVE-2026-114938` | Base64 input whose last one to three bytes end in padding, before the affected decoder runs. |
| `CVE-2026-47063` | A CMS signature with no signed attributes, when the content it's checked against is itself a DER SET. |
| `CVE-2022-34169` | A generated class with more than 65,535 constants, before the XSLT compiler writes it. |
| `CVE-2022-21449` | An ECDSA signature whose values are zero or out of range. |
| `CVE-2018-3149` | Loading a JNDI object factory class from a remote code base, unless you've set `com.sun.jndi.ldap.object.trustURLCodebase` to `true`. |

## Find the shield in the registry

Each shield is published under its ID in lower case, with a version tag:

```
cgr.dev/ORGANIZATION/shields/java/cve-2026-114938:0.1.0
```

Replace `ORGANIZATION` with your organization's registry path. The shields are there once an owner has turned them on with `chainctl images shields init`. [Load a shield](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/#get-the-shield-and-verify-it) shows how to verify and download one.

## Shields for libraries

The shields on this page guard the JDK itself. Shields that guard a library your application bundles, such as a logging library, work the same way and are in development. This page will list them when they're published.
