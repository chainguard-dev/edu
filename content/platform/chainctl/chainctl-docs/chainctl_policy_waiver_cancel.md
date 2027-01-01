---
date: 2026-12-29T20:54:18Z
title: "chainctl policy waiver cancel"
slug: chainctl_policy_waiver_cancel
url: /platform/chainctl/chainctl-docs/chainctl_policy_waiver_cancel/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy waiver cancel

Cancel a pending policy waiver you filed.

### Synopsis

Cancel a waiver you filed while it is still pending. It closes as
cancelled and never reopens: file a new waiver if you need one later.

Only the requester can cancel a waiver, and only while it is pending. A
waiver that timed out can't be cancelled.

```
chainctl policy waiver cancel WAIVER_ID [--output=json|table] [flags]
```

### Examples

```
  # Cancel a waiver
  chainctl policy waiver cancel <waiver-id>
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

* [chainctl policy waiver](/platform/chainctl/chainctl-docs/chainctl_policy_waiver/)	 - Request policy waivers, follow them, and decide them.

