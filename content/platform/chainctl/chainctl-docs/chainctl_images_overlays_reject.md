---
date: 2026-12-10T21:28:45Z
title: "chainctl images overlays reject"
slug: chainctl_images_overlays_reject
url: /platform/chainctl/chainctl-docs/chainctl_images_overlays_reject/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images overlays reject

Reject a proposed change to a Custom Assembly overlay.

### Synopsis

Reject an overlay's open proposal. The live configuration does not
change, and the proposal stays in the overlay's history as rejected.
Someone other than the proposal's author has to reject it; an author who
wants to replace a proposal can propose again instead.

```
chainctl images overlays reject <UID|NAME> <REVISION> [flags]
```

### Examples

```
  chainctl images overlays reject my-overlay 4 --reason "wrong package"
```

### Options

```
      --reason string   Why the change is rejected, recorded in the overlay's history.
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

