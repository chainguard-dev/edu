---
date: 2026-12-18T12:03:24Z
title: "chainctl images shields list"
slug: chainctl_images_shields_list
url: /platform/chainctl/chainctl-docs/chainctl_images_shields_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images shields list

List the shields that apply to an image.

### Synopsis

List the shields that apply to a Java image: for each, the CVE it blocks,
the Java versions it covers, what it refuses, the advisory with the fixed
version, and how to load it, log-only form first.

The image's Java version and architecture come from the release file of the
JDK the image's entrypoint or command starts, or the one JAVA_HOME names when
that says nothing, read from the image's layers. What the image does
not say keeps a shield on the list: the shield checks the JVM again when it
loads, and stays out of one that does not need it. A shield for a library is
listed as one to check, since an image cannot say whether the application
packs the library.

A shield whose fix is in the image's Java version is named after the list as
not needed, with the release that fixed it. Remove one only after verifying
that the deployment runs the Java version found in the image. Shields are
named this way only when the image's entrypoint or command itself starts
Java, as a program and not a script: otherwise, for the Java version found in
the image, they are counted and not named, since a script can start another
JDK.

The shield catalog is read from the Chainguard API. --catalog names another
one, a file or an https URL, as "shield-catalog list" writes it.

--sbom names an SBOM of the image or the application, in SPDX 2 or CycloneDX
JSON. Each library shield then says which copies of its library the SBOM
lists, and which of them need the shield. No shield is taken off the list
for it: an SBOM can list some jars and not others, so a library it does not
show may still be there.

--image-sbom reads the SPDX SBOM attested to the image, as Chainguard images
carry one, in place of a file. The attestation must name the image's digest.
One attached as a sigstore bundle is verified as signed by Chainguard, and
is the one read when the image has it. One in the older format, under the
image's .att tag, is read only when there is no verified bundle, and without
a signature check: the SBOM only adds a line to each library shield, and
"cosign verify-attestation" checks who signed it.

```
chainctl images shields list {IMAGE_REF} [--catalog=FILE|URL] [--platform=PLATFORM] [--sbom=FILE | --image-sbom]
```

### Examples

```
  # List the shields that apply to an image
  chainctl images shields list cgr.dev/chainguard/jre:latest

  # Say what an SBOM shows of each library a shield guards
  chainctl images shields list cgr.dev/chainguard/jre:latest --sbom app.cdx.json

  # The same, from the SBOM attached to the image
  chainctl images shields list cgr.dev/chainguard/jre:latest --image-sbom

  # As JSON
  chainctl images shields list cgr.dev/chainguard/jre:latest -o json

  # From a catalog file, with no call to the API
  chainctl images shields list cgr.dev/chainguard/jre:latest --catalog catalog.json
```

### Options

```
      --catalog string            File or https URL holding a shield catalog, as shield-catalog list writes it, to read in place of the Chainguard API's
      --image-sbom[=true|false]   Read the SPDX SBOM attached to the image, in place of --sbom
      --platform string           Platform of the image whose Java is read (e.g., linux/amd64, linux/arm64) (default "linux/amd64")
      --sbom string               SBOM file of the image or the application (SPDX 2 or CycloneDX JSON); each library shield then says what the SBOM shows of its library
```

### Options inherited from parent commands

```
      --api string                 The url of the Chainguard platform API. (default "https://console-api.enforce.dev")
      --audience string            The Chainguard token audience to request. (default "https://console-api.enforce.dev")
      --config string              A specific chainctl config file. Uses CHAINCTL_CONFIG environment variable if a file is not passed explicitly.
      --console string             The url of the Chainguard platform Console. (default "https://console.chainguard.dev")
      --force-color[=true|false]   Force color output even when stdout is not a TTY.
  -h, --help[=true|false]          Help for chainctl
      --issuer string              The url of the Chainguard STS endpoint. (default "https://issuer.enforce.dev")
      --log-level string           Set the log level (debug, info) (default "ERROR")
  -o, --output string              Output format. One of: [csv, env, go-template, id, json, markdown, none, table, terse, tree, wide]
  -v, --v int                      Set the log verbosity level.
```

### SEE ALSO

* [chainctl images shields](/platform/chainctl/chainctl-docs/chainctl_images_shields/)	 - Java exploit shields: small Java agents that block one known vulnerability until the patched image is deployed.

