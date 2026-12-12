---
date: 2026-12-11T22:23:17Z
title: "chainctl images overlays diff"
slug: chainctl_images_overlays_diff
url: /platform/chainctl/chainctl-docs/chainctl_images_overlays_diff/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images overlays diff

Show the configuration change between two revisions of a Custom Assembly overlay.

### Synopsis

Show the configuration change between two revisions of a Custom
Assembly overlay, as a unified diff of the YAML that "chainctl images
overlays update -f" accepts. With one revision, the diff runs from that
revision to the current one.

```
chainctl images overlays diff <UID|NAME> <REVISION> [REVISION] [flags]
```

### Examples

```
  # What changed since revision 2
  chainctl images overlays diff my-overlay 2

  # What changed from revision 2 to revision 3
  chainctl images overlays diff my-overlay 2 3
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

