---
date: 2026-12-11T22:23:17Z
title: "chainctl uploads"
slug: chainctl_uploads
url: /platform/chainctl/chainctl-docs/chainctl_uploads/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl uploads

Athena: client-side-encrypted file uploads and their analysis results.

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

* [chainctl](/platform/chainctl/chainctl-docs/chainctl/)	 - Chainguard Control
* [chainctl uploads create](/platform/chainctl/chainctl-docs/chainctl_uploads_create/)	 - Encrypt a local file and upload it.
* [chainctl uploads delete](/platform/chainctl/chainctl-docs/chainctl_uploads_delete/)	 - Delete an upload and its blob.
* [chainctl uploads describe](/platform/chainctl/chainctl-docs/chainctl_uploads_describe/)	 - Show an upload's per-file analysis outcomes: which CGPs each file produced.
* [chainctl uploads list](/platform/chainctl/chainctl-docs/chainctl_uploads_list/)	 - List uploads.
* [chainctl uploads osv](/platform/chainctl/chainctl-docs/chainctl_uploads_osv/)	 - Query the Private OSV corpus (Argos members).
* [chainctl uploads stats](/platform/chainctl/chainctl-docs/chainctl_uploads_stats/)	 - Show aggregate submission, finding, and CGP statistics.
* [chainctl uploads vex](/platform/chainctl/chainctl-docs/chainctl_uploads_vex/)	 - Fetch the private Athena VEX feed (Argos members).

