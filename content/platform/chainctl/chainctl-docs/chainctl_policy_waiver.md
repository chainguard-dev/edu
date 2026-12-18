---
date: 2026-12-17T23:35:15Z
title: "chainctl policy waiver"
slug: chainctl_policy_waiver
url: /platform/chainctl/chainctl-docs/chainctl_policy_waiver/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy waiver

Request policy waivers and follow them.

### Synopsis

A policy waiver asks an approver to let one artifact through the
policies that deny it. Filing a waiver changes nothing on its own: while it
is pending, the artifact stays blocked. Approving it creates, or extends, a
policy override for each policy on the waiver, and the artifact is let
through until those overrides expire. A waiver nobody decides times out
after 7 days.

Requesting a waiver requires the policies.waiver.create capability, which
viewers and above hold. It also lets you list, describe and cancel the
waivers you filed. With policies.waiver.list, which owners hold, you can
read every waiver in the organization.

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
* [chainctl policy waiver cancel](/platform/chainctl/chainctl-docs/chainctl_policy_waiver_cancel/)	 - Cancel a pending policy waiver you filed.
* [chainctl policy waiver create](/platform/chainctl/chainctl-docs/chainctl_policy_waiver_create/)	 - Request a policy waiver.
* [chainctl policy waiver describe](/platform/chainctl/chainctl-docs/chainctl_policy_waiver_describe/)	 - Describe a policy waiver.
* [chainctl policy waiver list](/platform/chainctl/chainctl-docs/chainctl_policy_waiver_list/)	 - List policy waivers.

