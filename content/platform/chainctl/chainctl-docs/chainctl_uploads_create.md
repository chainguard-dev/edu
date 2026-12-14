---
date: 2026-12-11T22:23:17Z
title: "chainctl uploads create"
slug: chainctl_uploads_create
url: /platform/chainctl/chainctl-docs/chainctl_uploads_create/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl uploads create

Encrypt a local file and upload it.

```
chainctl uploads create [--parent ORG] --file PATH
```

### Examples

```

# Upload a single file under a verified organization
chainctl uploads create --parent acme.com --file ./findings.zip

```

### Options

```
  -f, --file string     Path to the local file to encrypt + upload (required).
      --parent string   Organization (name or UIDP) to nest the upload under. If unset, auto-selects when the caller belongs to a single org; otherwise prompts.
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

