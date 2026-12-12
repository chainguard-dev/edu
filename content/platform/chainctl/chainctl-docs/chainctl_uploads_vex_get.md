---
date: 2026-12-11T22:23:17Z
title: "chainctl uploads vex get"
slug: chainctl_uploads_vex_get
url: /platform/chainctl/chainctl-docs/chainctl_uploads_vex_get/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl uploads vex get

Fetch the OpenVEX document for a package.

```
chainctl uploads vex get --ecosystem ECOSYSTEM --package NAME
```

### Examples

```

# Fetch the OpenVEX document for a PyPI package
chainctl uploads vex get --ecosystem pypi --package urllib3

# Namespaced packages carry the namespace in --package
chainctl uploads vex get --ecosystem maven --package io.netty/netty-codec-dns

```

### Options

```
      --ecosystem string   Feed ecosystem as a purl type, e.g. pypi, maven, npm, golang (required).
      --package string     Package name within the ecosystem, including any namespace, e.g. io.netty/netty-codec-dns (required).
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

* [chainctl uploads vex](/platform/chainctl/chainctl-docs/chainctl_uploads_vex/)	 - Fetch the private Athena VEX feed (Argos members).

