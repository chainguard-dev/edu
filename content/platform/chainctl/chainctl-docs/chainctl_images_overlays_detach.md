---
date: 2026-12-10T11:40:57Z
title: "chainctl images overlays detach"
slug: chainctl_images_overlays_detach
url: /platform/chainctl/chainctl-docs/chainctl_images_overlays_detach/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images overlays detach

Detach a Custom Assembly overlay from a repo.

### Synopsis

Detach a Custom Assembly overlay from a repo by deleting its binding.

The binding UID is printed by "attach" and shown under each overlay by
"chainctl images overlays list". The overlay itself is kept.

```
chainctl images overlays detach <BINDING_UID> [flags]
```

### Examples

```
  # Find the binding UID, then detach it
  chainctl images overlays list --parent my-org
  chainctl images overlays detach <BINDING_UID>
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

* [chainctl images overlays](/platform/chainctl/chainctl-docs/chainctl_images_overlays/)	 - Manage Custom Assembly overlays and the repos they are attached to.

