---
date: 2026-12-10T21:28:45Z
title: "chainctl images overlays history"
slug: chainctl_images_overlays_history
url: /platform/chainctl/chainctl-docs/chainctl_images_overlays_history/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images overlays history

Show a Custom Assembly overlay's revisions.

### Synopsis

Show a Custom Assembly overlay's revisions, newest first.

Every change to an overlay's name or configuration is kept as a
numbered revision, with who made it and when. Each line summarizes what
changed from the revision before it. Use "chainctl images overlays diff"
to see a full change, and "chainctl images overlays rollback" to restore
an earlier configuration.

```
chainctl images overlays history <UID|NAME> [flags]
```

### Examples

```
  chainctl images overlays history my-overlay

  # Every revision with its full configuration
  chainctl images overlays history my-overlay -o json
```

### Options

```
  -o, --output string   Output format: text or json. (default "text")
```

### Options inherited from parent commands

```
      --api string         The url of the Chainguard platform API. (default "https://console-api.enforce.dev")
      --audience string    The Chainguard token audience to request. (default "https://console-api.enforce.dev")
      --config string      A specific chainctl config file. Uses CHAINCTL_CONFIG environment variable if a file is not passed explicitly.
      --console string     The url of the Chainguard platform Console. (default "https://console.chainguard.dev")
      --force-color        Force color output even when stdout is not a TTY.
  -h, --help               Help for chainctl
      --issuer string      The url of the Chainguard STS endpoint. (default "https://issuer.enforce.dev")
      --log-level string   Set the log level (debug, info) (default "ERROR")
  -o, --output string      Output format. One of: [csv, env, go-template, id, json, markdown, none, table, terse, tree, wide]
  -v, --v int              Set the log verbosity level.
```

### SEE ALSO

* [chainctl images overlays](/platform/chainctl/chainctl-docs/chainctl_images_overlays/)	 - Manage Custom Assembly overlays and the repos they are attached to.

