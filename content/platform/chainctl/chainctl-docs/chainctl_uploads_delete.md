---
date: 2026-12-11T22:23:17Z
title: "chainctl uploads delete"
slug: chainctl_uploads_delete
url: /platform/chainctl/chainctl-docs/chainctl_uploads_delete/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl uploads delete

Delete an upload and its blob.

```
chainctl uploads delete UPLOAD_ID [--yes]
```

### Options

```
      --yes[=true|false]   Skip the confirmation prompt.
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

* [chainctl uploads](/platform/chainctl/chainctl-docs/chainctl_uploads/)	 - Athena: client-side-encrypted file uploads and their analysis results.

