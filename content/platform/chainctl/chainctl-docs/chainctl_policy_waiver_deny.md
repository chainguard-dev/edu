---
date: 2026-12-29T20:54:18Z
title: "chainctl policy waiver deny"
slug: chainctl_policy_waiver_deny
url: /platform/chainctl/chainctl-docs/chainctl_policy_waiver_deny/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy waiver deny

Deny a pending policy waiver.

### Synopsis

Deny every policy on a pending waiver. The artifact stays blocked, and
the requester can read your reason.

Denying requires the policies.override.create capability, which owners
hold. You can't deny a waiver you filed: cancel it instead. A waiver that
timed out can no longer be decided.

```
chainctl policy waiver deny WAIVER_ID --reason REASON [--output=json|table] [flags]
```

### Examples

```
  # Deny a waiver
  chainctl policy waiver deny <waiver-id> --reason="upgrade to the fixed release instead"
```

### Options

```
      --reason string   Why you deny the waiver, which the requester reads.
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

