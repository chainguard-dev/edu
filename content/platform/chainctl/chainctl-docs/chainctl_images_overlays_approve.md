---
date: 2026-12-10T21:28:45Z
title: "chainctl images overlays approve"
slug: chainctl_images_overlays_approve
url: /platform/chainctl/chainctl-docs/chainctl_images_overlays_approve/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images overlays approve

Approve a proposed change to a Custom Assembly overlay.

### Synopsis

Approve an overlay's open proposal, making it live. It shows the change
from the live configuration and the number of bindings that use the
overlay, then asks for confirmation unless --yes is given.

Repos the overlay is attached to are rebuilt with the approved
configuration. Someone other than the proposal's author has to approve
it.

```
chainctl images overlays approve <UID|NAME> <REVISION> [flags]
```

### Examples

```
  chainctl images overlays approve my-overlay 4
```

### Options

```
      --reason string   A note recorded with the approval.
  -y, --yes             Skip the confirmation prompt.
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

