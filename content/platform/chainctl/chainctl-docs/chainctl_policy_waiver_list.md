---
date: 2026-12-29T20:54:18Z
title: "chainctl policy waiver list"
slug: chainctl_policy_waiver_list
url: /platform/chainctl/chainctl-docs/chainctl_policy_waiver_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy waiver list

List policy waivers.

### Synopsis

List the waivers you can read: the ones you filed, and every waiver in the
organizations where you hold policies.waiver.list.

Each waiver shows its ID, state, artifact, policies, reason category, who
requested it and when, and, once approved, when its overrides expire: the
soonest, when they differ. Pass --status to list only waivers in some
states, and --mine to list only the ones you filed.

--output json prints each waiver as the API returns it, for export. The
requester is createdBy, and each policy carries its approver as decidedBy
and its override's expiry as overrideExpiresAt, null when the override never
expires. The expiry is left out when the override no longer exists or can't
be read.

```
chainctl policy waiver list [--status STATUS]... [--mine] [--output=json|table] [flags]
```

### Examples

```
  # List the waivers you can read
  chainctl policy waiver list
  
  # List your pending waivers
  chainctl policy waiver list --mine --status=pending
  
  # List the waivers waiting for an approver's decision
  chainctl policy waiver list --status=pending
  
  # Export approved waivers as JSON
  chainctl policy waiver list --status=approved -o json
```

### Options

```
      --mine[=true|false]   Only list the waivers you filed.
      --status strings      Only list waivers in these states: pending, approved, denied, cancelled or timed-out. Repeatable.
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

