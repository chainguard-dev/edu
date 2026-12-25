---
date: 2026-12-18T12:03:24Z
title: "chainctl policy override list"
slug: chainctl_policy_override_list
url: /platform/chainctl/chainctl-docs/chainctl_policy_override_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy override list

List policy overrides.

### Synopsis

List active policy overrides to see which artifacts have been
waived, for which policy, and until when.

Overrides are scoped to one organization: pass --parent, or omit it to
use your configured default group, or (with no default configured) the
single organization you can access — you are prompted when several are
available. Each override shows its ID, the policy it waives, the
targeted artifact, the reason, who created it and when, and when it
expires: a time, "expired", or "never".

Expired overrides are left out unless you pass --include-expired. Pass
--expiring-within to list only the overrides that expire within that
long, such as the ones to renew this week.

Revoked overrides are left out unless you pass --include-revoked, which
also shows who revoked each one, when, and the --reason given to
"chainctl policy override delete". A revoked override that has also
expired needs --include-expired as well. An older API that does not list
revoked overrides ignores --include-revoked and lists only the overrides
that have not been revoked.

```
chainctl policy override list [--parent ORGANIZATION_NAME | ORGANIZATION_ID] [--output=json|table] [flags]
```

### Examples

```
  # List overrides for your default (or only) organization
  chainctl policy override list
  
  # List overrides for a specific organization
  chainctl policy override list --parent=engineering
  
  # List the overrides that expire in the next 7 days
  chainctl policy override list --expiring-within=7d
  
  # List every override, including expired ones
  chainctl policy override list --include-expired
  
  # List overrides, including revoked ones and why they were revoked
  chainctl policy override list --include-revoked
```

### Options

```
      --expiring-within string         Only list overrides that expire within this long, in whole days (7d) or as a duration (36h). Overrides that never expire are left out.
      --include-expired[=true|false]   Also list overrides that have already expired.
      --include-revoked[=true|false]   Also list overrides that have been revoked, with who revoked each one, when, and why. A revoked override that has also expired needs --include-expired too. An older API that does not list revoked overrides ignores this flag.
      --parent string                  The name or id of the organization to list overrides for.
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

* [chainctl policy override](/platform/chainctl/chainctl-docs/chainctl_policy_override/)	 - Manage policy overrides.

