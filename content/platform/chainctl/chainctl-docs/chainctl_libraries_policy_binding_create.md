---
date: 2026-12-10T11:40:57Z
title: "chainctl libraries policy binding create"
slug: chainctl_libraries_policy_binding_create
url: /platform/chainctl/chainctl-docs/chainctl_libraries_policy_binding_create/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries policy binding create

Create a Libraries policy binding.

### Synopsis

Create a binding to activate a Libraries policy for a (parent, ecosystem) pair. The default mode is ENFORCE.

Deprecated: it is being replaced by "chainctl policy binding create --policy=POLICY --mode=MODE --resource-type=ECOSYSTEM". ECOSYSTEM is one of DotNet, Go, Java, Javascript, Python. MODE is ENFORCE or DRY_RUN, which replaces PREVIEW. Keep using it until Chainguard announces that your organization has moved to the policies API.

```
chainctl libraries policy binding create --policy POLICY [--parent ORGANIZATION_NAME | ORGANIZATION_ID | FOLDER_NAME | FOLDER_ID] [--ecosystem ECOSYSTEM] [--mode ENFORCE|PREVIEW] [flags]
```

### Examples

```
  # Bind a policy to Go in the repository prod in example.com. Pass the
  # ID that policy create printed: two repositories can use the same name.
  chainctl libraries policy binding create --policy=9b6da6e64b45129eb4e9f9f3ce9b69ca2a550c6b/034e4afcda8c0b07/55b470f08e38b4d2 \
  --parent=example.com/prod --ecosystem=go
```

### Options

```
      --ecosystem string   The ecosystem the binding applies to (DOTNET, GO, JAVA, JAVASCRIPT, PYTHON).
      --mode string        The binding mode (ENFORCE or PREVIEW). Defaults to ENFORCE.
      --parent string      The name, path or id of the organization, folder or repository to scope the binding to. Name a repository with ORG/REPO.
      --policy string      The name or UIDP of the policy to bind.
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

