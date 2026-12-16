---
title: "Load a shield"
linktitle: "Load a shield"
type: "article"
description: "How to verify an exploit shield, load it into a Java application on the jdk and jre images with Docker or Kubernetes, and switch it from logging to blocking."
date: 2026-12-08T19:00:00+00:00
lastmod: 2026-12-16T19:00:00+00:00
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

  The command also adds the `shield-fetch` image to your organization, which the Kubernetes steps on this page use. It takes one image slot. Check that the shields have arrived:

  ```sh
  crane ls cgr.dev/ORGANIZATION/shields/java/catalog
  ```

  This prints `latest` once they have. If the repository isn't found, shields aren't on yet.
* The identity that signs shields and the issuer of that identity. Chainguard publishes both with each shield.

## Get the shield and verify it

Set the following variables. Replace `ORGANIZATION` with your organization's name in the Chainguard Registry. The identity and issuer are the ones that sign every shield:

```shell
export SHIELD=cgr.dev/ORGANIZATION/shields/java/cve-2026-114938
export ID=CVE-2026-114938
export VERSION=0.1.3
export SHIELD_IDENTITY=https://issuer.enforce.dev/ce2d1984a010471142503340d670612d63ffb9f6/7c36e3c503573537
export SHIELD_ISSUER=https://issuer.enforce.dev
```

[Available shields](/chainguard/containers/security-and-compliance/shields-for-java/available-shields/) lists the current version of each shield.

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

> **Note**: These commands don't detect a withdrawal. A manifest never changes, so a shield that Chainguard withdraws after publishing still passes them. In Kubernetes, `shield-fetch` checks for a withdrawal at every start. If you pull a shield by hand, watch its advisory.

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

A shield for a library writes `status=armed` when it loads, and an `event=guarded` line for each copy of the library it guards:

```
chainguard-shield id=CVE-2021-44228 event=loaded mode=log status=armed target=org.apache.logging.log4j.core.lookup.JndiLookup.lookup ...
chainguard-shield id=CVE-2021-44228 event=guarded target=org.apache.logging.log4j.core.lookup.JndiLookup library=log4j-core version=2.14.1
```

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

In Kubernetes, the `shield-fetch` image does the first two steps for you. An init container runs `shield-fetch pull` before the application starts. It does the following:

1. Reads the signed catalog from your organization, at the digest you name.
2. Pulls every shield the catalog lists and verifies each signature.
3. Checks that Chainguard hasn't withdrawn any of them.
4. Writes the shields, and a file named `java.args` with one `-javaagent` option for each, to a volume the application mounts read-only.

The application's container reads that file through `JDK_JAVA_OPTIONS`. Each shield then checks the JVM and its libraries for itself, and stays out where it isn't needed.

The init container fails open. If it can't read the catalog, reach the registry, or verify a signature, it writes the file without that shield, the application starts, and a `chainguard-shield-fetch event=failed reason="..."` line in the init container's log says why.

`shield-fetch pull` allows 30 seconds for all its registry work unless you pass `--timeout`. On a slow network that isn't enough for the whole catalog, and the pod starts with only some of the shields. The example below allows five minutes. Probes start after an init container finishes, so the longer limit doesn't affect them.

### Pin the catalog and the image

Name the catalog and the `shield-fetch` image by digest:

```shell
crane digest cgr.dev/ORGANIZATION/shields/java/catalog:latest
crane digest cgr.dev/ORGANIZATION/shield-fetch:latest
```

With a digest, the shields a pod can load are written in its spec. A new shield arrives when you change the digest and roll out, as any other change to the workload does. A pod restart alone never adds one.

### Give the cluster a login

The shields and the `shield-fetch` image are in your organization, so the cluster needs a pull secret:

```shell
chainctl auth pull-token create --parent=ORGANIZATION --ttl=24h
kubectl create secret docker-registry shields-pull \
  --docker-server=cgr.dev \
  --docker-username=<username> \
  --docker-password=<password>
```

Use the username and password that the first command prints. Choose a `--ttl` that suits the workload: the init container needs the secret at every start.

### The pod

The parts of the pod template that load shields look like the following:

```yaml
spec:
  imagePullSecrets:
    - name: shields-pull
  initContainers:
    - name: shields
      image: cgr.dev/ORGANIZATION/shield-fetch@sha256:<digest>
      command: ["/usr/bin/shield-fetch"]
      args:
        - pull
        - --catalog=oci://cgr.dev/ORGANIZATION/shields/java/catalog@sha256:<digest>
        - --java-home=
        - --dir=/shields
        - --args-file=java.args
        - --mode=log
        - --identity=https://issuer.enforce.dev/ce2d1984a010471142503340d670612d63ffb9f6/7c36e3c503573537
        - --issuer=https://issuer.enforce.dev
        - --timeout=5m
      env:
        - name: DOCKER_CONFIG
          value: /registry-auth
      volumeMounts:
        - name: shields
          mountPath: /shields
        - name: registry-auth
          mountPath: /registry-auth
          readOnly: true
        - name: tmp
          mountPath: /tmp
  containers:
    - name: app
      image: cgr.dev/ORGANIZATION/jre:<tag>
      args: ["-jar", "/app/app.jar"]
      env:
        - name: JDK_JAVA_OPTIONS
          value: "@/shields/java.args"
      volumeMounts:
        - name: shields
          mountPath: /shields
          readOnly: true
  volumes:
    - name: shields
      emptyDir: {}
    - name: tmp
      emptyDir: {}
    - name: registry-auth
      secret:
        secretName: shields-pull
        items:
          - key: .dockerconfigjson
            path: config.json
```

Check the following when you adapt the example:

* **`--java-home=` is empty on purpose.** The init container has no JDK to inspect, so it pulls every shield in the catalog, and each shield decides inside the application's JVM.
* **`JDK_JAVA_OPTIONS` is the whole value.** Kubernetes can't append to a variable. If the image or your Deployment already sets `JDK_JAVA_OPTIONS`, state those options first and `@/shields/java.args` after them.
* **Some images read another variable.** An image that starts `java` from a script takes `@/shields/java.args` in the variable its script reads. Refer to [Load a shield on Elasticsearch, Keycloak, and Kafka](/chainguard/containers/security-and-compliance/shields-for-java/application-images/) and [Load a shield on Java FIPS images](/chainguard/containers/security-and-compliance/shields-for-java/fips/).
* **Java 8 doesn't read `JDK_JAVA_OPTIONS`.** Use `JAVA_TOOL_OPTIONS` there.
* **Mount the shields read-only in the application.** Anyone who can write to that directory chooses what code runs in the JVM.

Read what the init container did, then the shields' own lines:

```shell
kubectl logs <pod> -c shields
kubectl logs <pod> -c app | grep chainguard-shield
```

The first shows an `event=ready` line and an `event=loading` line for each shield. The second shows one `event=loaded` or `event=not-installed` line for each.

For a complete example that you can run in a local cluster, from a new organization to a blocked exploit, refer to the [Log4Shell on Kubernetes demo](https://github.com/chainguard-demo/exploit-shields/tree/main/log4shell-kubernetes). It runs on any CPU. The chart it installs is in the same repository, under [`chart/log4shell-demo`](https://github.com/chainguard-demo/exploit-shields/tree/main/log4shell-kubernetes/chart/log4shell-demo).

### Switch to blocking in Kubernetes

Change `--mode=log` to `--mode=block` on the init container and roll out. Every shield the catalog lists then blocks. Because the catalog is pinned by digest, that is exactly the set you watched in log-only mode: a shield that Chainguard publishes later isn't loaded until you move the digest.

When you move the digest to a newer catalog, switch back to `--mode=log` in the same change if you want to watch the new shields before they block.

To load no shields without changing the pod's shape, set `CHAINGUARD_SHIELD_DISABLE` to any value on the init container. It then writes `java.args` empty. To turn shields back on, remove the variable. Setting it to `0` or `false` still disables them.

## Remove the shield

Remove the option after the patched image is running. On a JDK that has the fix, the shield stays out on its own, so an option you leave in place does no harm.
