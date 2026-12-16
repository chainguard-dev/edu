---
title: "Overview of Java exploit shields"
linktitle: "Overview"
type: "article"
description: "What an exploit shield is, when to use one, and how it guards a Java application against a known vulnerability until you deploy the patched image."
date: 2026-12-08T19:00:00+00:00
lastmod: 2026-12-16T18:30:00+00:00
draft: false
tags: ["Chainguard Containers", "Overview", "Java", "CVE"]
images: []
weight: 5
toc: true
---

A patched image fixes a vulnerability, but deploying it takes time. You test the new image, wait for a release window, and roll it out. Until then, the vulnerable code keeps running.

An exploit shield covers that gap. A shield is one signed JAR file that guards a Java application against one known vulnerability. The JVM loads it with one option and a restart. You don't rebuild the image or change the application.

This page explains what a shield is, how it behaves, and how Chainguard publishes one. If you're new to shields, [Start here](/chainguard/containers/security-and-compliance/shields-for-java/start-here/) is a gentler first read, and the [FAQ](/chainguard/containers/security-and-compliance/shields-for-java/faq/) has short answers. The other pages in this section cover the details:

* [Available shields](/chainguard/containers/security-and-compliance/shields-for-java/available-shields/)
* [When a CVE lands](/chainguard/containers/security-and-compliance/shields-for-java/when-a-cve-lands/)
* [Load a shield](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/)
* [Load a shield on Java FIPS images](/chainguard/containers/security-and-compliance/shields-for-java/fips/)
* [Load a shield on Elasticsearch, Keycloak, and Kafka](/chainguard/containers/security-and-compliance/shields-for-java/application-images/)
* [Troubleshoot a shield](/chainguard/containers/security-and-compliance/shields-for-java/troubleshooting/)

## What a shield is

A shield is a Java agent. You load it with the JVM's `-javaagent` option:

```
-javaagent:/shields/shield-CVE-2026-114938.jar
```

Each shield targets one vulnerability and names it in its ID. At startup, the shield checks the JDK it's running in and does one of two things:

* **The JDK needs the guard.** The shield adds a check in front of the vulnerable code. The check refuses the input that triggers the vulnerability and lets everything else through.
* **The JDK already has the fix.** The shield changes nothing and says so in the log.

A shield for a library works the same way. It checks each copy of the library the JVM loads, such as Log4j, and guards the copies that need it.

A shield is a stopgap. The fix is the patched image. Remove the option after the patched image is running.

A shield runs inside your application's own JVM. There is no extra container, no service on the node, and no network call from the shield. Every shield needs Java 8 or later.

## What a shield does at runtime

A shield runs in one of two modes:

| Mode | What the shield does |
| --- | --- |
| `log` (the default) | Logs each input it would block and changes nothing. |
| `block` | Refuses each matching input and logs it. |

Start in `log` mode. Watch the logs under real traffic, then switch to `block` when the logs show no matches from legitimate requests.

The shield writes one line to standard error when the JVM starts:

```
chainguard-shield id=CVE-2026-114938 event=loaded mode=log status=installed ...
```

Refer to [Read the startup log](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/#read-the-startup-log) for what each field means.

## How Chainguard publishes a shield

Chainguard publishes each shield as a signed OCI artifact in the Chainguard Registry. Before a shield is published, Chainguard tests it against a working exploit for the vulnerability on every supported Java version, with the shield loaded and without it.

Every shield has the following:

* A version tag, such as `0.1.0`. Refer to a shield by its version tag or digest, never by `latest`.
* A signature that you verify with `cosign` before you load the JAR file.
* Annotations that name the shield's ID, version, advisory, and status.
* Signed test results, attached to the shield, from the exploit runs described above.

Chainguard also publishes a signed catalog: the list of every published shield, with the Java versions and library versions each one is needed on. The `shield-fetch` tool reads it to load the shields.

Shields are opt-in. Once an owner runs `chainctl images shields init`, your organization holds its own copy of the catalog and of each shield, under `cgr.dev/ORGANIZATION/shields/java/`, and the registry keeps them current. [Available shields](/chainguard/containers/security-and-compliance/shields-for-java/available-shields/) shows the same list for people.

Chainguard can withdraw a shield after publishing it. A withdrawal is a signed statement attached to the shield. The `shield-fetch` tool checks for a withdrawal each time your application starts.

## Supported images

The guides in this section cover the following Chainguard Containers:

| Image | Guide |
| --- | --- |
| `jdk` and `jre`, Java 17, 21, 25, and 27, including `-dev` variants | [Load a shield](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/) |
| `jdk-fips` and `jre-fips` | [Load a shield on Java FIPS images](/chainguard/containers/security-and-compliance/shields-for-java/fips/) |
| `elasticsearch`, `keycloak`, and `kafka` | [Load a shield on Elasticsearch, Keycloak, and Kafka](/chainguard/containers/security-and-compliance/shields-for-java/application-images/) |

A shield works on any image that runs a supported JDK. What differs between images is how the `-javaagent` option reaches the JVM.

## Security considerations

A shield is code that runs inside your JVM. Treat it the way you treat any other code you deploy:

* Verify the signature before you load a shield. [Load a shield](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/#get-the-shield-and-verify-it) shows the commands.
* Mount the shield read-only. Anyone who can write to the directory that holds the JAR file chooses what code runs in your JVM.
* Refer to container images and shields by digest in production.
