---
date: 2026-12-10T11:40:57Z
title: "chainctl uploads osv dump"
slug: chainctl_uploads_osv_dump
url: /platform/chainctl/chainctl-docs/chainctl_uploads_osv_dump/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl uploads osv dump

Download the OSV corpus archive.

```
chainctl uploads osv dump [-o PATH]
```

### Options

```
  -o, --output string   Path to write the archive; use - for stdout. (default "Athena-osv-dump.tar.gz")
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
  -v, --v int                      Set the log verbosity level.
```

### SEE ALSO

* [chainctl uploads osv](/platform/chainctl/chainctl-docs/chainctl_uploads_osv/)	 - Query the Private OSV corpus (Argos members).

