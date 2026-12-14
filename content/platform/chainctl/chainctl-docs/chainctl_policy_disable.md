---
date: 2026-12-11T22:23:17Z
title: "chainctl policy disable"
slug: chainctl_policy_disable
url: /platform/chainctl/chainctl-docs/chainctl_policy_disable/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy disable

Disable a policy.

### Synopsis

Disable a policy by deleting its binding.

This is a shortcut for "policies binding delete". When several policies share
the --policy name (one cooldown per resource type, say), pass --resource-type
to pick one.


```
chainctl policy disable --policy POLICY [--resource-type TYPE] [--parent ORG] [flags]
```

### Examples

```

# Disable a policy by name
chainctl policy disable --policy=no-eol --parent=example.com

# Disable the Java policy of a name shared across resource types
chainctl policy disable --policy=cooldown --resource-type=Java --parent=example.com

```

### Options

```
      --parent string          The name or id of the organization (required when deleting by policy).
      --policy string          The name or id of the policy to disable.
      --resource-type string   Resource type used to disambiguate a policy referenced by name (shorthand: Repo, Python, Java, Javascript; or a full type). Ignored when the policy is given by UIDP.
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

* [chainctl policy](/platform/chainctl/chainctl-docs/chainctl_policy/)	 - Manage policies.

