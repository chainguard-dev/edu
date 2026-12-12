---
date: 2026-12-11T22:23:17Z
title: "chainctl policy decision"
slug: chainctl_policy_decision
url: /platform/chainctl/chainctl-docs/chainctl_policy_decision/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy decision

Inspect policy decisions.

### Synopsis

A policy decision records the outcome of evaluating one policy
against one artifact at pull time. Decisions are recorded for both
enforced and dry-run policies, so you can review what a policy blocked,
or would have blocked, before promoting it to enforce mode.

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

* [chainctl policy](/platform/chainctl/chainctl-docs/chainctl_policy/)	 - Manage policies.
* [chainctl policy decision list](/platform/chainctl/chainctl-docs/chainctl_policy_decision_list/)	 - List policy decisions.

