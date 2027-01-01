---
date: 2026-12-29T20:54:18Z
title: "chainctl harness policies"
slug: chainctl_harness_policies
url: /platform/chainctl/chainctl-docs/chainctl_harness_policies/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl harness policies

Set which repositories the security review of pull requests covers, and what it blocks.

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

* [chainctl harness](/platform/chainctl/chainctl-docs/chainctl_harness/)	 - Set what the security review of pull requests covers, and read what it found.
* [chainctl harness policies apply](/platform/chainctl/chainctl-docs/chainctl_harness_policies_apply/)	 - Create a security policy from a file, or change the one of its name.
* [chainctl harness policies delete](/platform/chainctl/chainctl-docs/chainctl_harness_policies_delete/)	 - Delete a security policy.
* [chainctl harness policies describe](/platform/chainctl/chainctl-docs/chainctl_harness_policies_describe/)	 - Print one security policy, as a file for policies apply.
* [chainctl harness policies history](/platform/chainctl/chainctl-docs/chainctl_harness_policies_history/)	 - List who changed an organization's security policies, newest first.
* [chainctl harness policies list](/platform/chainctl/chainctl-docs/chainctl_harness_policies_list/)	 - List an organization's security policies.

