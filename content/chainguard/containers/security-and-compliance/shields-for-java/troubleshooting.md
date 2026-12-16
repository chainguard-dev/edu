---
title: "Troubleshoot a shield"
linktitle: "Troubleshooting"
type: "article"
description: "How to diagnose an exploit shield that doesn't load, a JVM that doesn't start, or a FIPS image that fails TLS after you add a shield."
date: 2026-12-08T19:00:00+00:00
lastmod: 2026-12-16T18:00:00+00:00
draft: false
tags: ["Chainguard Containers", "Troubleshooting", "Java"]
images: []
weight: 40
toc: true
---

This page lists problems you might see after you add an exploit shield to a Java application, and how to fix each one.

## The JVM doesn't start

The JVM reports that it can't find or open the agent JAR file. The file isn't at the path that the `-javaagent` option names. A JVM refuses to start when a `-javaagent` file is missing.

To fix this, correct the volume mount or remove the option. Check that the application's user can read the file:

```shell
chmod a+rx shields && chmod a+r shields/shield-CVE-2026-114938.jar
```

This can't happen with `shield-fetch run`, which adds the option only for a JAR file that it verified and wrote.

## The log has no chainguard-shield line

The option didn't reach the JVM. Check the variable or file that your image reads:

| Image | Where the option goes |
| --- | --- |
| `jdk`, `jre`, `jdk-fips`, and `jre-fips` | An argument to `java`, or `JDK_JAVA_OPTIONS` |
| `elasticsearch` | A file in `jvm.options.d`, or `ES_JAVA_OPTS` |
| `keycloak` | `JAVA_OPTS_APPEND` |
| `kafka` | `KAFKA_OPTS` |

On Java 8, the JVM doesn't read `JDK_JAVA_OPTIONS`. Use `JAVA_TOOL_OPTIONS`, or add `--env=JAVA_TOOL_OPTIONS` to `shield-fetch run`.

## The log shows event=not-installed

Read the `reason` field:

| Reason | Meaning |
| --- | --- |
| `not needed: this JDK has the fix` | The JDK is patched. The shield changes nothing, and you can remove the option. |
| `this Shield is already loaded in this JVM` | The option reached the JVM twice. The first copy is in force. |

## The log shows chainguard-shield-fetch event=failed

`shield-fetch run` couldn't load a shield, and the application started without it. The `reason` field says why. Check the following:

* **The catalog.** The file that `--catalog` names exists and is mounted in the application's container.
* **The registry.** The container can reach the registry, and a pull secret is mounted in the application's container with `DOCKER_CONFIG` pointed at it.
* **The signing identity.** `SHIELD_IDENTITY` and `SHIELD_ISSUER` are defined in the container's `env`. Kubernetes passes `$(NAME)` through unchanged when the variable is missing, and then no signature matches.
* **The directory.** The application's user can write to the path that `--dir` names. Mount an `emptyDir` volume there.

## The pod restarts before the application starts

`shield-fetch run` does all its registry work before `java` starts. With no route to the registry, the application starts only when `--timeout` runs out, and a startup probe tuned for the image alone can end the pod first. Keep `--timeout` inside the probe's budget, or give the probe more time.

## A FIPS image fails TLS after you add a shield

You replaced a variable that the image sets. On the Java 17 and 21 FIPS images, `JDK_JAVA_OPTIONS` and `JAVA_TOOL_OPTIONS` carry the FIPS settings. Refer to [Check the FIPS settings](/chainguard/containers/security-and-compliance/shields-for-java/fips/#check-the-fips-settings).

## A shield blocks legitimate traffic

Switch the shield back to log-only mode: remove `=mode=block` from the option, or set `CHAINGUARD_SHIELD_MODE=log`, and restart. Then contact Chainguard customer support with the `event=blocked` lines from the log.

For other ways to disable a shield or control fail-open and fail-closed startup behavior, refer to [When a CVE lands](/chainguard/containers/security-and-compliance/shields-for-java/when-a-cve-lands/).
