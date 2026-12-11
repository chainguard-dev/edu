---
date: 2026-12-10T11:40:57Z
title: "chainctl libraries policy disable"
slug: chainctl_libraries_policy_disable
url: /platform/chainctl/chainctl-docs/chainctl_libraries_policy_disable/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries policy disable

Disable a Libraries policy for an organization, folder or repository.

### Synopsis

Disable a Libraries policy by deleting its binding. If --mode is omitted, both
the ENFORCE and PREVIEW bindings for the (parent, ecosystem) are deleted.

Deprecated: it is being replaced by "chainctl policy binding delete BINDING_ID", "chainctl policy enable --policy=cooldown --mode=ENFORCE --resource-type=ECOSYSTEM --param=days=7". ECOSYSTEM is one of DotNet, Go, Java, Javascript, Python. Deleting a cooldown binding leaves no cooldown, where this command falls back to the 7-day default; to keep it, enable cooldown with days=7 instead. Keep using it until Chainguard announces that your organization has moved to the policies API.

```
chainctl libraries policy disable [POLICY] [--parent ORGANIZATION_NAME | ORGANIZATION_ID | FOLDER_NAME | FOLDER_ID] [--ecosystem ECOSYSTEM] [--mode ENFORCE|PREVIEW] [flags]
```

### Options

```
      --ecosystem string   The ecosystem the binding applies to (DOTNET, GO, JAVA, JAVASCRIPT, PYTHON).
      --mode string        The binding mode (ENFORCE or PREVIEW).
      --parent string      The name, path or id of the organization, folder or repository to scope the binding to. Name a repository with ORG/REPO.
      --policy string      The name or UIDP of the policy. Provide this or the positional argument, not both.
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

