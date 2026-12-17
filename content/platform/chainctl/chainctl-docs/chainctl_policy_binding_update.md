---
date: 2026-12-16T11:16:07Z
title: "chainctl policy binding update"
slug: chainctl_policy_binding_update
url: /platform/chainctl/chainctl-docs/chainctl_policy_binding_update/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy binding update

Update a policy binding.

### Synopsis

Update an existing policy binding: change its mode, set a parameter, or
add and remove single values of a list parameter.

Name the binding by its ID as a positional argument, or with --policy and,
if needed, --parent. When several policies share the --policy name (one
blocklist per resource type, say), pass --resource-type to pick one.

--mode sets the enforcement mode. ENFORCE blocks pulls that violate the
policy. DRY_RUN records violations without blocking pulls.

--param=KEY=VALUE (repeatable) replaces a parameter's whole value. For
STRING_LIST parameters, items are comma-separated within a single value.

--add-param=KEY=VALUE and --remove-param=KEY=VALUE (repeatable) add values
to and remove values from a STRING_LIST parameter, leaving its other
values in place. Separate several values with commas. Adding a value
already in the list changes nothing. Removing a value that is not in the
list is an error. PURL values match as the server stores them, so
pkg:npm/%40angular/core names pkg:npm/@angular/core.

Parameters, the mode and resource types that no flag names are kept as
they are. The binding must exist: create one with "chainctl policy enable".

The update reads the binding and writes it back whole, so two updates of
one binding at the same time can lose one of the changes.

```
chainctl policy binding update [BINDING_ID | --policy POLICY [--resource-type TYPE]] [--parent ORG] [--mode MODE] [--param KEY=VALUE] [--add-param KEY=VALUE] [--remove-param KEY=VALUE] [--output=json|table] [flags]
```

### Examples

```
  # Add one package to the Python block list
  chainctl policy binding update --policy=blocklist --resource-type=Python --parent=engineering --add-param=blocked_purls=pkg:pypi/foo
  
  # Remove one package from the Python block list
  chainctl policy binding update --policy=blocklist --resource-type=Python --parent=engineering --remove-param=blocked_purls=pkg:pypi/foo
  
  # Replace the whole block list
  chainctl policy binding update --policy=blocklist --resource-type=Python --parent=engineering --param=blocked_purls=pkg:pypi/foo,pkg:pypi/bar
  
  # Switch a binding to dry-run mode by ID
  chainctl policy binding update <binding-id> --mode=DRY_RUN
```

### Options

```
      --add-param stringArray      Add values to a list parameter, as key=value; separate several values with commas. Repeatable.
      --mode string                The new policy mode (ENFORCE or DRY_RUN).
      --param stringArray          Replace a parameter's whole value, as key=value. Repeatable.
      --parent string              The name or id of the organization (used when updating by policy).
      --policy string              The name or UIDP of the policy whose binding to update.
      --remove-param stringArray   Remove values from a list parameter, as key=value; separate several values with commas. Repeatable.
      --resource-type string       Resource type used to disambiguate a policy referenced by name (shorthand: Repo, Python, Java, Javascript; or a full type). Ignored when the policy is given by UIDP.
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

