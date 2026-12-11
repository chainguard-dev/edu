---
date: 2026-12-10T11:40:57Z
title: "chainctl policy binding delete"
slug: chainctl_policy_binding_delete
url: /platform/chainctl/chainctl-docs/chainctl_policy_binding_delete/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy binding delete

Delete a policy binding.

### Synopsis

Delete a policy binding to deactivate a policy for its bound scope.

Removing a binding disables the policy — image pulls will no longer be
checked against it.

You can pass a binding ID directly as a positional argument, or use
--policy to specify the policy name and --parent to identify the
organization if needed. When several policies share the --policy name (one
cooldown per resource type, say), pass --resource-type to pick one.

```
chainctl policy binding delete [BINDING_ID | --policy POLICY [--resource-type TYPE]] [--parent ORG] [flags]
```

### Examples

```
  # Delete a binding by ID
  chainctl policy binding delete <binding-id>
  
  # Delete a binding by policy name
  chainctl policy binding delete --policy=no-eol --parent=engineering
  
  # Delete the Java binding of a policy name shared across resource types
  chainctl policy binding delete --policy=cooldown --resource-type=Java --parent=engineering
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

* [chainctl policy binding](/platform/chainctl/chainctl-docs/chainctl_policy_binding/)	 - Manage policy bindings.

