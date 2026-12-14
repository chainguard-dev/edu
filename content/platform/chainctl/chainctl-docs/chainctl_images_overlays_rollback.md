---
date: 2026-12-11T22:23:17Z
title: "chainctl images overlays rollback"
slug: chainctl_images_overlays_rollback
url: /platform/chainctl/chainctl-docs/chainctl_images_overlays_rollback/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images overlays rollback

Restore an earlier configuration of a Custom Assembly overlay.

### Synopsis

Restore an earlier revision's configuration of a Custom Assembly
overlay. The overlay keeps its name and gets a new revision with that
configuration; history is never rewritten. It shows the change and the
repos the overlay is attached to, then asks for confirmation unless
--yes is given.

Repos the overlay is attached to are rebuilt with the restored
configuration. If the overlay changes after the command reads it, the
rollback fails instead of overwriting that change; re-run it to see the
new difference.

```
chainctl images overlays rollback <UID|NAME> <REVISION> [flags]
```

### Examples

```
  chainctl images overlays rollback my-overlay 2
```

### Options

```
  -y, --yes[=true|false]   Skip the confirmation prompt.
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

