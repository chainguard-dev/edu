---
date: 2026-12-10T11:40:57Z
title: "chainctl policy binding create"
slug: chainctl_policy_binding_create
url: /platform/chainctl/chainctl-docs/chainctl_policy_binding_create/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy binding create

Create a policy binding.

### Synopsis

Create a binding to activate a policy for an organization.
If the policy is already enabled with the same mode, this is a no-op. To
change the mode of an existing binding, pass --mode explicitly.

--mode is required and controls enforcement behavior:
  ENFORCE  Blocks image pulls that violate the policy.
  DRY_RUN  Records violations without blocking pulls.

Binding to an organization applies the policy to all repos within it.

--resource-type names the resource type to bind the policy to, as a
shorthand (Repo, DotNet, Go, Java, Javascript, Python) or a full type. It
defaults to the policy's own type. When several policies share the --policy
name (one cooldown per resource type, say), it binds the image (Repo) one and
warns; pass --resource-type to pick another.

Use --param=KEY=VALUE (repeatable) to supply parameter values declared by
the policy's schema. For STRING_LIST parameters, items are comma-separated
within a single --param value.

```
chainctl policy binding create --policy POLICY [--parent ORGANIZATION_NAME | ORGANIZATION_ID] --mode MODE [--param KEY=VALUE] [--output=json|table] [flags]
```

### Examples

```

# Enforce a policy on all repos in an organization
chainctl policy binding create --policy=no-eol --parent=engineering --mode=ENFORCE

# Enable a policy in dry-run mode
chainctl policy binding create --policy=no-eol --parent=engineering --mode=DRY_RUN

# Create a binding with interactive organization selection
chainctl policy binding create --policy=no-eol --mode=ENFORCE

# Create a binding with a parameter value
chainctl policy binding create --policy=cooldown --resource-type=Java --parent=engineering --mode=ENFORCE --param=days=14

```

### Options

```
      --mode string            The policy mode (ENFORCE or DRY_RUN).
      --param stringArray      Parameter value as key=value. Repeatable.
      --parent string          The name or id of the organization to scope the binding to.
      --policy string          The name or UIDP of the policy to bind.
      --resource-type string   The resource type to bind the policy to, as a shorthand or a full type. Defaults to the policy's resource type, or to the image (Repo) policy when several share the --policy name.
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

