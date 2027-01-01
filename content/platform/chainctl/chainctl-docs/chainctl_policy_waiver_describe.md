---
date: 2026-12-29T20:54:18Z
title: "chainctl policy waiver describe"
slug: chainctl_policy_waiver_describe
url: /platform/chainctl/chainctl-docs/chainctl_policy_waiver_describe/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy waiver describe

Describe a policy waiver.

### Synopsis

Show a waiver, the decision on each of its policies, and the policy
override an approval created or extended for each.

You can describe the waivers you filed, and every waiver in the
organizations where you hold policies.waiver.list. A waiver you can't read
is reported as not found.

--output json prints the waiver as "chainctl policy waiver list" does.

```
chainctl policy waiver describe WAIVER_ID [--output=json|table] [flags]
```

### Examples

```
  # Describe a waiver
  chainctl policy waiver describe <waiver-id>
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

