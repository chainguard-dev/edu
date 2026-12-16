---
title: "Load a shield on Java FIPS images"
linktitle: "Java FIPS images"
type: "article"
description: "How to load an exploit shield on the jdk-fips and jre-fips images without replacing the settings that keep the JVM in FIPS mode."
date: 2026-12-08T19:00:00+00:00
lastmod: 2026-12-16T18:30:00+00:00
draft: false
tags: ["Chainguard Containers", "Procedural", "Java", "FIPS"]
images: []
weight: 20
toc: true
---

This page shows how to load an exploit shield on the `jdk-fips` and `jre-fips` images. A shield adds no security provider and no cryptography, so the image keeps its FIPS settings with the shield loaded. The risk is in how the `-javaagent` option reaches the JVM.

The Java 17 and 21 FIPS images set two environment variables, and the image breaks if you replace either one:

```
JAVA_TOOL_OPTIONS=--module-path=/usr/share/java/bouncycastle-fips
JDK_JAVA_OPTIONS=--add-exports=java.base/sun.security.internal.spec=ALL-UNNAMED --add-exports=java.base/sun.security.provider=ALL-UNNAMED -Djavax.net.ssl.trustStoreType=FIPS
```

From Java 25 on, the FIPS settings are built into the JDK and the images set neither variable.

The `docker run -e` flag and a Kubernetes `env` entry both replace a variable. Use one of the methods on this page instead.

Before you start, [get the shield and verify it](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/#get-the-shield-and-verify-it).

## Load the shield with Docker

On `jre-fips`, the entrypoint is `java`, so pass the option as an argument:

```shell
docker run --rm \
  -v "$PWD/shields:/shields:ro" \
  cgr.dev/chainguard/jre-fips:<tag> \
  -javaagent:/shields/shield-CVE-2026-114938.jar -jar /app/app.jar
```

On `jdk-fips`, there's no entrypoint, so the command starts with `java`:

```shell
docker run --rm \
  -v "$PWD/shields:/shields:ro" \
  cgr.dev/chainguard/jdk-fips:<tag> \
  java -javaagent:/shields/shield-CVE-2026-114938.jar -jar /app/app.jar
```

If the option has to go in `JDK_JAVA_OPTIONS`, include the image's own value first. Read that value with `docker inspect --format '{{json .Config.Env}}' <image>`. On Java 17 and 21, the command looks like the following:

```shell
docker run --rm \
  -v "$PWD/shields:/shields:ro" \
  -e JDK_JAVA_OPTIONS="--add-exports=java.base/sun.security.internal.spec=ALL-UNNAMED --add-exports=java.base/sun.security.provider=ALL-UNNAMED -Djavax.net.ssl.trustStoreType=FIPS -javaagent:/shields/shield-CVE-2026-114938.jar" \
  cgr.dev/chainguard/jre-fips:<tag> -jar /app/app.jar
```

In a Dockerfile, append to the variable without repeating its value:

```dockerfile
ENV JDK_JAVA_OPTIONS="${JDK_JAVA_OPTIONS} -javaagent:/shields/shield-CVE-2026-114938.jar"
```

If you run the container with `--read-only`, add `--tmpfs /tmp:exec`. The FIPS entropy source needs a writable `/tmp`, with or without a shield.

## Check the FIPS settings

The JVM prints its own security settings. Run the image the way you run it with the shield, with `-XshowSettings:security:providers -version` in place of the application:

```shell
docker run --rm \
  -v "$PWD/shields:/shields:ro" \
  cgr.dev/chainguard/jdk-fips:<tag> \
  java -javaagent:/shields/shield-CVE-2026-114938.jar \
  -XshowSettings:security:providers -version 2>&1 |
  grep -E 'chainguard-shield|Picked up|Provider name'
```

The output looks like the following:

```
NOTE: Picked up JDK_JAVA_OPTIONS: --add-exports=java.base/sun.security.internal.spec=ALL-UNNAMED --add-exports=java.base/sun.security.provider=ALL-UNNAMED -Djavax.net.ssl.trustStoreType=FIPS
Picked up JAVA_TOOL_OPTIONS: --module-path=/usr/share/java/bouncycastle-fips
chainguard-shield id=CVE-2026-114938 event=loaded mode=log status=installed ...
        Provider name: BCFIPS
        Provider name: BCJSSE
        Provider name: BCRNG
        ...
```

Check two things:

* The provider list starts with `BCFIPS`, `BCJSSE`, and `BCRNG`, the same as without the option.
* On Java 17 and 21, the `Picked up JDK_JAVA_OPTIONS` line still contains `-Djavax.net.ssl.trustStoreType=FIPS`. If it contains only the `-javaagent` option, you replaced the variable.

Java 25 and later print neither `Picked up` line.

The following table shows what happens with each method on the Java 17 and 21 images:

| What you set | `jre-fips` | `jdk-fips` |
| --- | --- | --- |
| The option as an argument | Works | Works |
| The option appended to `JDK_JAVA_OPTIONS` | Works | Works |
| `JDK_JAVA_OPTIONS` replaced | TLS fails with `DER length more than 4 bytes` | TLS fails with `DER length more than 4 bytes` |
| `JAVA_TOOL_OPTIONS` replaced | Works, because the entrypoint repeats the module path | Fails with `AES KeyGenerator not available` |

## Load the shield in Kubernetes

Follow [Load the shield in Kubernetes](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/#load-the-shield-in-kubernetes) with the FIPS image, with one change: don't set `JDK_JAVA_OPTIONS`. An `env` entry replaces the value the image sets, and on Java 17 and 21 that value carries the FIPS settings.

Give the file to `java` as its first argument instead:

```yaml
containers:
  - name: app
    image: cgr.dev/ORGANIZATION/jre-fips:<tag>
    args: ["@/shields/java.args", "-jar", "/app/app.jar"]
```

On `jdk-fips`, which has no entrypoint, the command is `java` and the file is its first argument. Don't add an `env` entry for `JDK_JAVA_OPTIONS` or `JAVA_TOOL_OPTIONS`. Then [check the FIPS settings](#check-the-fips-settings) in the running pod's log.
