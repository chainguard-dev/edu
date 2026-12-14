---
date: 2026-12-11T22:23:17Z
title: "chainctl libraries policy delete"
slug: chainctl_libraries_policy_delete
url: /platform/chainctl/chainctl-docs/chainctl_libraries_policy_delete/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries policy delete

Delete a custom Libraries policy.

### Synopsis

Delete a custom Libraries policy.

Deprecated: it is being replaced by "chainctl policy binding delete BINDING_ID", "chainctl policy override delete OVERRIDE_ID", "chainctl policy enable --policy=cooldown --mode=ENFORCE --resource-type=ECOSYSTEM --param=days=7". ECOSYSTEM is one of DotNet, Go, Java, Javascript, Python. Deleting a cooldown binding leaves no cooldown, where this command falls back to the 7-day default; to keep it, enable cooldown with days=7 instead. Keep using it until Chainguard announces that your organization has moved to the policies API.

```
chainctl libraries policy delete POLICY [--parent ORGANIZATION_NAME | ORGANIZATION_ID] [flags]
```

### Options

```
      --parent string   The name or id of the organization that owns the policy. Defaults to the default.group config value (env: CHAINGUARD_DEFAULT_GROUP).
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

* [chainctl libraries policy](/platform/chainctl/chainctl-docs/chainctl_libraries_policy/)	 - Manage Libraries policies.

