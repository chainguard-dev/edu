---
date: 2026-12-10T11:40:57Z
title: "chainctl uploads describe"
slug: chainctl_uploads_describe
url: /platform/chainctl/chainctl-docs/chainctl_uploads_describe/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl uploads describe

Show an upload's per-file analysis outcomes: which CGPs each file produced.

### Synopsis

Show the per-file analysis outcomes for a single upload.

JSON output (-o json) shape depends on whether --file is set:
  - Without --file: the full ArgosDocument is returned, including all bindings.
  - With --file: only the bindings matching that archive-relative filename are
    returned as a JSON array (not the enclosing document).

```
chainctl uploads describe UPLOAD_ID|FILENAME [--file NAME] [--output=id|json|table]
```

### Examples

```

# Show every file in an upload with its analysis status and CGP IDs
chainctl uploads describe 6b5df0.../deadbeef

# Reference an upload by its filename instead of its id
chainctl uploads describe findings.zip

# Emit the full document as JSON (all bindings included)
chainctl uploads describe 6b5df0.../deadbeef -o json

# Emit only the bindings for a specific file as a JSON array
chainctl uploads describe 6b5df0.../deadbeef --file findings/sql-injection.md -o json

# List the CGP IDs a specific file produced
chainctl uploads describe 6b5df0.../deadbeef --file findings/sql-injection.md -o id

```

### Options

```
      --file string   Restrict output to this archive-relative filename.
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

