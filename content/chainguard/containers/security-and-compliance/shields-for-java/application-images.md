---
title: "Load a shield on Elasticsearch, Keycloak, and Kafka"
linktitle: "Elasticsearch, Keycloak, and Kafka"
type: "article"
description: "How to load an exploit shield on the elasticsearch, keycloak, and kafka images, where a launcher script starts the JVM."
date: 2026-12-08T19:00:00+00:00
lastmod: 2026-12-16T18:00:00+00:00
draft: false
tags: ["Chainguard Containers", "Procedural", "Java"]
images: []
weight: 30
toc: true
---

Some Chainguard Containers start the JVM from a launcher script. On these images, arguments after the image name aren't JVM options, so the `-javaagent` option reaches the JVM through a variable or file that the launcher reads.

| Image | Where the option goes |
| --- | --- |
| `elasticsearch` | A file in `jvm.options.d`, or `ES_JAVA_OPTS` |
| `keycloak` | `JAVA_OPTS_APPEND` |
| `kafka` | `KAFKA_OPTS` |

Before you start, [get the shield and verify it](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/#get-the-shield-and-verify-it). The Kubernetes examples on this page change the `command` and `args` of the Deployment in [Load the shield in Kubernetes](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/#load-the-shield-in-kubernetes).

## Elasticsearch

The Elasticsearch launcher reads JVM options from `config/jvm.options.d/*.options` and from `ES_JAVA_OPTS`. Chainguard tested both methods on Elasticsearch 9.2.

### Docker

Use a file in `jvm.options.d`. This leaves `ES_JAVA_OPTS` free for your own settings, such as heap size. Write the file next to the JAR file:

```shell
echo "-javaagent:/shields/shield-CVE-2026-114938.jar" > shields/shield.options
chmod a+r shields/shield.options shields/shield-CVE-2026-114938.jar
docker run -d --name es \
  -e discovery.type=single-node \
  -v "$PWD/shields:/shields:ro" \
  -v "$PWD/shields/shield.options:/usr/share/elasticsearch/config/jvm.options.d/shield.options:ro" \
  cgr.dev/chainguard/elasticsearch:<tag>
docker logs es 2>&1 | grep chainguard-shield
```

To block, change the line in `shield.options` to `-javaagent:/shields/shield-CVE-2026-114938.jar=mode=block` and restart.

You can use `ES_JAVA_OPTS` instead. Keep any options you already set there:

```shell
docker run -d --name es \
  -e discovery.type=single-node \
  -e ES_JAVA_OPTS="-Xms1g -Xmx1g -javaagent:/shields/shield-CVE-2026-114938.jar" \
  -v "$PWD/shields:/shields:ro" \
  cgr.dev/chainguard/elasticsearch:<tag>
```

The image doesn't set `ES_JAVA_OPTS` itself.

### Kubernetes

The command in front of the JVM is a script, not `java`, so name the JDK with `--java-home`. Put the image's own entrypoint and command after the `--`:

```yaml
command:
  - /opt/shield-fetch/shield-fetch
  - run
  - --catalog=/etc/shields/catalog.json
  - --dir=/shields
  - --timeout=10s
  - --java-home=/usr/lib/jvm/default-jvm
  - --identity=$(SHIELD_IDENTITY)
  - --issuer=$(SHIELD_ISSUER)
  - --
args: ["/sbin/tini", "--", "/usr/bin/docker-entrypoint.sh", "eswrapper"]
```

Elasticsearch needs two security settings that differ from the `jre` and `jdk` images. Without them, it stops before it serves requests, with or without a shield:

* Set `runAsUser: 1000` and `runAsGroup: 1000` in the pod's `securityContext`. The image's user owns `/usr/share/elasticsearch/config`.
* Set `readOnlyRootFilesystem: false` on the container. Elasticsearch writes its keystore into `config` at every start.

`shield-fetch run` adds the option to `JDK_JAVA_OPTIONS`, so `ES_JAVA_OPTS` stays yours. The launcher passes `JDK_JAVA_OPTIONS` to the server JVM, so the launcher's JVM and the server both load the shield. The log has a startup line from each.

## Keycloak

The Keycloak entrypoint is `kc.sh`, which builds the JVM's options and adds `JAVA_OPTS_APPEND` at the end. Use `JAVA_OPTS_APPEND`, not `JAVA_OPTS`, which replaces the heap and garbage collection settings that `kc.sh` chooses. Chainguard tested this method on Keycloak 26.4.

### Docker

```shell
docker run -d --name kc \
  -e KC_BOOTSTRAP_ADMIN_USERNAME=admin -e KC_BOOTSTRAP_ADMIN_PASSWORD=<password> \
  -e JAVA_OPTS_APPEND="-javaagent:/shields/shield-CVE-2026-114938.jar" \
  -v "$PWD/shields:/shields:ro" \
  cgr.dev/chainguard/keycloak:<tag> start-dev
docker logs kc 2>&1 | grep chainguard-shield
```

The `start` and `start-dev` commands can run two JVMs, one that builds the server and one that runs it, so the startup line might appear twice.

To block, add `-e CHAINGUARD_SHIELD_MODE=block`, or end the option with `=mode=block`. If you already set `JAVA_OPTS_APPEND`, add the option to its value.

### Kubernetes

`kc.sh` is a script, so name the JDK with `--java-home`. Put `kc.sh` and its arguments after the `--`:

```yaml
command:
  - /opt/shield-fetch/shield-fetch
  - run
  - --catalog=/etc/shields/catalog.json
  - --dir=/shields
  - --timeout=10s
  - --java-home=/usr/lib/jvm/default-jvm
  - --identity=$(SHIELD_IDENTITY)
  - --issuer=$(SHIELD_ISSUER)
  - --
args: ["/usr/bin/kc.sh", "start"]
```

The `java` launcher reads the `JDK_JAVA_OPTIONS` value that `shield-fetch run` sets, so `JAVA_OPTS_APPEND` stays yours.

## Kafka

The Kafka image starts with `/etc/kafka/docker/run`, which calls `kafka-server-start.sh`. That script passes `KAFKA_OPTS` to the JVM. Chainguard tested this method on Apache Kafka 4.1.

### Docker

```shell
docker run -d --name kafka \
  -e KAFKA_OPTS="-javaagent:/shields/shield-CVE-2026-114938.jar" \
  -v "$PWD/shields:/shields:ro" \
  cgr.dev/chainguard/kafka:<tag>
docker logs kafka 2>&1 | grep chainguard-shield
```

To block, add `-e CHAINGUARD_SHIELD_MODE=block`, or end the option with `=mode=block`.

`KAFKA_OPTS` can carry other options, such as a JAAS file. If you already set it, add the option to its value. The `kafka-*.sh` command-line tools read `KAFKA_OPTS` too, so they load the shield when you run them in the same container.

### Kubernetes

Put the image's own entrypoint and command after the `--`. The image sets `JAVA_HOME`, so you don't need `--java-home`:

```yaml
command:
  - /opt/shield-fetch/shield-fetch
  - run
  - --catalog=/etc/shields/catalog.json
  - --dir=/shields
  - --timeout=10s
  - --identity=$(SHIELD_IDENTITY)
  - --issuer=$(SHIELD_ISSUER)
  - --
args: ["/__cacert_entrypoint.sh", "/etc/kafka/docker/run"]
```

Kafka needs two security settings that differ from the `jre` and `jdk` images. Without them, the run script stops before Java starts:

* Set `runAsUser: 1000` and `runAsGroup: 1000` in the pod's `securityContext`.
* Set `readOnlyRootFilesystem: false` on the container. The run script writes its configuration into `/opt/kafka/config` at every start.

`shield-fetch run` adds the option to `JDK_JAVA_OPTIONS`, so `KAFKA_OPTS` stays yours, and the broker's log has one startup line. The `kafka-*.sh` tools in the same container don't load the shield this way, because they don't start through `shield-fetch`.

If `KAFKA_OPTS` also carries the option, the log has a second line:

```
chainguard-shield id=CVE-2026-114938 event=not-installed reason="this Shield is already loaded in this JVM"
```

The option reached the JVM twice, and the second copy stays out. The first line is the one that counts.
