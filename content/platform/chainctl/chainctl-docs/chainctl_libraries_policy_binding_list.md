---
date: 2026-12-11T22:23:17Z
title: "chainctl libraries policy binding list"
slug: chainctl_libraries_policy_binding_list
url: /platform/chainctl/chainctl-docs/chainctl_libraries_policy_binding_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries policy binding list

List Libraries policy bindings.

### Synopsis

List the Libraries policy bindings on an organization, folder or repository to see which policies are enabled there and in which mode. Use --recursive to also list the bindings on every folder and repository under it.

Deprecated: it is being replaced by "chainctl policy binding list". Keep using it until Chainguard announces that your organization has moved to the policies API.

```
chainctl libraries policy binding list [--parent ORGANIZATION_NAME | ORGANIZATION_ID | FOLDER_NAME | FOLDER_ID] [--output=json|table] [flags]
```

### Examples

```
  # List the policy bindings of the repository prod in example.com
  chainctl libraries policy binding list --parent=example.com/prod
```

### Options

```
      --parent string            The name, path or id of the organization, folder or repository to list bindings for.
      --recursive[=true|false]   Also list the bindings on every folder and repository under --parent.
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

* [chainctl libraries policy binding](/platform/chainctl/chainctl-docs/chainctl_libraries_policy_binding/)	 - Manage Libraries policy bindings.

