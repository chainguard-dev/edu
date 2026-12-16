---
title: "Load a shield"
linktitle: "Load a shield"
type: "article"
description: "How to verify an exploit shield, load it into a Java application on the jdk and jre images with Docker or Kubernetes, and switch it from logging to blocking."
date: 2026-12-08T19:00:00+00:00
lastmod: 2026-12-16T18:00:00+00:00
draft: false
tags: ["Chainguard Containers", "Procedural", "Java", "CVE"]
images: []
weight: 10
toc: true
---

This page shows how to load an exploit shield into a Java application. Every image follows the same five steps:

1. Get the shield and verify it.
2. Mount it read-only in the application's container.
3. Add the `-javaagent` option in log-only form and restart.
4. Read the startup log.
5. Switch to blocking.

For what changes in your deployment on the day of a CVE, how failure modes behave, and how to turn a shield off, refer to [When a CVE lands](/chainguard/containers/security-and-compliance/shields-for-java/when-a-cve-lands/).

The examples use the `jre` and `jdk` images for Java 17, 21, 25, and 27, and their `-dev` variants. For other images, follow steps one and two here, then refer to the guide for your image:

* [Load a shield on Java FIPS images](/chainguard/containers/security-and-compliance/shields-for-java/fips/)
* [Load a shield on Elasticsearch, Keycloak, and Kafka](/chainguard/containers/security-and-compliance/shields-for-java/application-images/)

## Prerequisites

Before you start, you need the following:

* [`crane`](https://github.com/google/go-containerregistry/blob/main/cmd/crane/README.md), [`cosign`](https://docs.sigstore.dev/cosign/system_config/installation/), [`jq`](https://jqlang.org/), and [`oras`](https://oras.land/docs/installation) installed.
* A login to the Chainguard Registry. Run `chainctl auth configure-docker` to set one up.
* Exploit shields turned on for your organization. They are in beta and opt-in: an owner runs the following once, and the shields arrive under `cgr.dev/ORGANIZATION/shields/java/` within about 30 minutes.

  ```sh
  chainctl images shields init --parent ORGANIZATION
  ```

  If pulling from `cgr.dev/ORGANIZATION/shields/java/` is refused, shields are not on yet.
* The identity that signs shields and the issuer of that identity. Chainguard publishes both with each shield.

## Get the shield and verify it

Set the following variables. Replace `ORGANIZATION` with your organization's name in the Chainguard Registry. The identity and issuer are the ones that sign every shield:

```shell
export SHIELD=cgr.dev/ORGANIZATION/shields/java/cve-2026-114938
export ID=CVE-2026-114938
export VERSION=0.1.0
export SHIELD_IDENTITY=https://issuer.enforce.dev/ce2d1984a010471142503340d670612d63ffb9f6/7c36e3c503573537
export SHIELD_ISSUER=https://issuer.enforce.dev
```

Then resolve the tag to a digest, verify the signature, check the annotations, and pull the JAR file:

```shell
DIGEST=$(crane digest "$SHIELD:$VERSION") &&
cosign verify "$SHIELD@$DIGEST" \
  --certificate-identity "$SHIELD_IDENTITY" \
  --certificate-oidc-issuer "$SHIELD_ISSUER" &&
crane manifest "$SHIELD@$DIGEST" | jq -e --arg id "$ID" --arg v "$VERSION" '.annotations
  | .["dev.chainguard.shield.id"] == $id
    and .["dev.chainguard.shield.version"] == $v
    and .["dev.chainguard.shield.status"] == "active"' &&
mkdir -p shields &&
oras pull "$SHIELD@$DIGEST" -o shields &&
chmod a+rx shields && chmod a+r "shields/shield-$ID.jar"
```

This writes `shields/shield-CVE-2026-114938.jar`. Each command runs only when the one before it succeeds:

* `crane digest` resolves the tag once. Every later command uses that digest, so a tag that moves between two commands changes nothing.
* `cosign verify` checks the signature against the signing identity. On cosign older than 3.1, add `--use-signed-timestamps` to this command, or it fails with `threshold not met for verified log entry integrated timestamps`.
* The `jq` filter checks that the manifest names the shield and version you asked for, and that its status was `active` when Chainguard published it. One identity signs every shield, so the signature alone doesn't tell you which shield you have.
* `chmod` lets the application's user read the JAR file.

> **Note**: These commands don't detect a withdrawal. A manifest never changes, so a shield that Chainguard withdraws after publishing still passes them. In Kubernetes, `shield-fetch run` checks for a withdrawal at every start. If you pull a shield by hand, watch its advisory.

## Load the shield with Docker

Mount the `shields` directory read-only at `/shields` and add the `-javaagent` option.

The `jre` images use `/usr/bin/java` as their entrypoint, so the option goes in front of the application's arguments:

```shell
docker run --rm \
  -v "$PWD/shields:/shields:ro" \
  cgr.dev/chainguard/jre:<tag> \
  -javaagent:/shields/shield-CVE-2026-114938.jar -jar /app/app.jar
```

The `jdk` images have no entrypoint, so the command starts with `java`:

```shell
docker run --rm \
  -v "$PWD/shields:/shields:ro" \
  cgr.dev/chainguard/jdk:<tag> \
  java -javaagent:/shields/shield-CVE-2026-114938.jar -jar /app/app.jar
```

If you can't change the arguments, set `JDK_JAVA_OPTIONS` instead:

```shell
docker run --rm \
  -v "$PWD/shields:/shields:ro" \
  -e JDK_JAVA_OPTIONS=-javaagent:/shields/shield-CVE-2026-114938.jar \
  cgr.dev/chainguard/jre:<tag> -jar /app/app.jar
```

The `jre` and `jdk` images don't set `JDK_JAVA_OPTIONS`. Other images might. Check with the following command, and if the image sets the variable, keep its value and add the option after it:

```shell
docker inspect --format '{{json .Config.Env}}' <image>
```

## Read the startup log

The shield writes one line to standard error for each JVM:

```
chainguard-shield id=CVE-2026-114938 event=loaded mode=log status=installed target=java.util.Base64$Decoder.decode0 jdk=21.0.13.0.3 ...
```

The JVM might print lines of its own before it, such as `NOTE: Picked up JDK_JAVA_OPTIONS`.

| What the log shows | Meaning |
| --- | --- |
| `event=loaded ... status=installed` | The JVM needs the guard and has it. |
| `event=loaded ... status=partial` | The shield guarded some copies of the class and not others. An `event=not-installed` line names each copy it left. |
| `event=not-installed reason="not needed: ..."` | The JDK already has the fix. The shield changes nothing. |
| No `chainguard-shield` line | The option didn't reach the JVM. |

In log-only mode, each input the shield would refuse shows as an `event=would-block` line.

## Switch to blocking

Switch to blocking when the logs show no `event=would-block` lines from legitimate traffic. You can switch in either of two ways:

* Add `=mode=block` to the option: `-javaagent:/shields/shield-CVE-2026-114938.jar=mode=block`.
* Set `CHAINGUARD_SHIELD_MODE=block` in the container's environment.

For example:

```shell
docker run --rm \
  -v "$PWD/shields:/shields:ro" \
  -e CHAINGUARD_SHIELD_MODE=block \
  cgr.dev/chainguard/jre:<tag> \
  -javaagent:/shields/shield-CVE-2026-114938.jar -jar /app/app.jar
```

After the restart, the startup line shows `mode=block`:

```
chainguard-shield id=CVE-2026-114938 event=loaded mode=block status=installed ...
```

Each refused input shows as an `event=blocked` line.

## Load the shield in Kubernetes

In Kubernetes, the `shield-fetch` tool does the first two steps for you. You put `shield-fetch run` in front of the application's command, in the application's own container. Each time the container starts, `shield-fetch run` does the following:

1. Reads the JDK that the command starts.
2. Pulls and verifies the shields that the catalog lists for that JDK.
3. Checks that Chainguard hasn't withdrawn any of them.
4. Adds the shields to `JDK_JAVA_OPTIONS`, after any value the image set.
5. Starts the application's command.

`shield-fetch run` fails open. If it can't read the catalog, reach the registry, or verify a signature, the application starts without the shield. A `chainguard-shield-fetch event=failed reason="..."` line in the log says why.

An init container copies the `shield-fetch` binary into the pod, and a ConfigMap holds the catalog. The application's container looks like the following:

```yaml
containers:
  - name: app
    image: cgr.dev/chainguard/jre:<tag>
    command:
      - /opt/shield-fetch/shield-fetch
      - run
      - --catalog=/etc/shields/catalog.json
      - --dir=/shields
      - --timeout=10s
      - --identity=$(SHIELD_IDENTITY)
      - --issuer=$(SHIELD_ISSUER)
      - --
    args: ["java", "-jar", "/app/app.jar"]
    env:
      - name: SHIELD_IDENTITY
        value: "https://issuer.enforce.dev/ce2d1984a010471142503340d670612d63ffb9f6/7c36e3c503573537"
      - name: SHIELD_ISSUER
        value: "https://issuer.enforce.dev"
      - name: CHAINGUARD_SHIELD_MODE
        value: log
    volumeMounts:
      - name: shield-fetch
        mountPath: /opt/shield-fetch
        readOnly: true
      - name: shields
        mountPath: /shields
      - name: catalog
        mountPath: /etc/shields
        readOnly: true
```

The `command` field replaces the image's entrypoint, so `args` starts with `java` on a `jre` image too.

Check the following when you adapt the example:

* **Define `SHIELD_IDENTITY` and `SHIELD_ISSUER` in `env`.** Kubernetes passes `$(NAME)` through unchanged when the container has no variable of that name, and then no signature matches.
* **Make `--dir` writable by the application's user.** Chainguard Containers run as user 65532, which can't create `/shields`. Mount an `emptyDir` volume at that path.
* **Mount a pull secret in the application's container** if the registry requires a login, and point `DOCKER_CONFIG` at it. `shield-fetch run` pulls in the application's container, not in an init container.
* **Keep `--timeout` inside the startup probe's budget.** All registry work happens before `java` starts. With no route to the registry, the application starts only when the timeout runs out.
* **Add `--env=JAVA_TOOL_OPTIONS` on Java 8.** Java 8 doesn't read `JDK_JAVA_OPTIONS`.

Check the startup line with the following command:

```shell
kubectl logs <pod> -c app | grep chainguard-shield
```

### Switch to blocking in Kubernetes

You can switch to blocking in any of three ways:

| Setting | What it blocks |
| --- | --- |
| `--block=CVE-2026-114938` on the command | The one shield you name. |
| `--mode=block` on the command | Every shield that `shield-fetch run` loads. |
| `CHAINGUARD_SHIELD_MODE=block` in `env` | Every shield that `shield-fetch run` loads. |

With `--catalog`, the last two settings include shields that Chainguard publishes later. A new shield blocks from the restart that first loads it, before you've watched it log. To block only the shields you've watched, name each one with `--block` and leave the mode unset.

To take `shield-fetch` out of the path without changing the command, set `CHAINGUARD_SHIELD_DISABLE` to any value. To turn it back on, remove the variable. Setting it to `0` or `false` still disables `shield-fetch`.

## Remove the shield

Remove the option after the patched image is running. On a JDK that has the fix, the shield stays out on its own, so an option you leave in place does no harm.
