---
date: 2026-12-29T20:54:18Z
title: "chainctl policy waiver approve"
slug: chainctl_policy_waiver_approve
url: /platform/chainctl/chainctl-docs/chainctl_policy_waiver_approve/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy waiver approve

Approve a pending policy waiver.

### Synopsis

Approve every policy on a pending waiver. For each policy, the approval
creates a policy override that lets the waiver's artifact through until it
expires, or extends the override that already waives the policy for the
artifact. The overrides are written under the organization, so they let
the artifact through in every repository of the organization, not only the
one where it was denied.

--reason is required, and becomes the reason on each override the approval
creates. --duration sets how long the overrides last from now, in whole
days (7d) or as a duration in whole seconds (36h), at most 90 days. It can
be shorter or longer than the requester asked for, and defaults to what
they asked for. An approval never shortens an override that already lasts
longer, and never gives an expiry to one that has none.

Approving requires the policies.override.create capability, which owners
hold. An approval that extends an override also requires
policies.override.update. You can't approve a waiver you filed, and a
waiver that timed out can no longer be decided. If a policy on the waiver
was deleted while it was pending, the waiver can only be denied or
cancelled.

"chainctl policy waiver list --status=pending" lists the waivers waiting
for a decision.

```
chainctl policy waiver approve WAIVER_ID --reason REASON [--duration DURATION] [--ticket TICKET] [--output=json|table] [flags]
```

### Examples

```
  # Approve a waiver for the duration the requester asked for
  chainctl policy waiver approve <waiver-id> --reason="security confirmed the false positive"
  
  # Approve it for 3 days, with your change ticket
  chainctl policy waiver approve <waiver-id> --reason="hotfix window" --duration=3d --ticket=CHG-1234
```

### Options

```
      --duration string   How long the overrides last from now, in whole days (7d) or as a duration in whole seconds (36h), at most 90d. Defaults to the duration the requester asked for.
      --reason string     Why you approve the waiver. It is also the reason on each override the approval creates.
      --ticket string     An optional reference to your ticket for the approval, such as CHG-1234.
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

