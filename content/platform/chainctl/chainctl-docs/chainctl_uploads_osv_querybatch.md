---
date: 2026-12-11T22:23:17Z
title: "chainctl uploads osv querybatch"
slug: chainctl_uploads_osv_querybatch
url: /platform/chainctl/chainctl-docs/chainctl_uploads_osv_querybatch/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl uploads osv querybatch

Run a batch of OSV queries from a JSON file.

### Synopsis

Run a batch of OSV queries from a JSON file.

Results are abbreviated (id + modified only). Use 'osv get \<id>' to fetch full
detail for any record of interest.

```
chainctl uploads osv querybatch --file PATH
```

### Options

```
  -f, --file string   Path to a JSON file of OSV queries.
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

* [chainctl uploads osv](/platform/chainctl/chainctl-docs/chainctl_uploads_osv/)	 - Query the Private OSV corpus (Argos members).

