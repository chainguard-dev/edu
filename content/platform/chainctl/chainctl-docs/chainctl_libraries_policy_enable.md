---
date: 2026-12-10T11:40:57Z
title: "chainctl libraries policy enable"
slug: chainctl_libraries_policy_enable
url: /platform/chainctl/chainctl-docs/chainctl_libraries_policy_enable/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries policy enable

Enable a Libraries policy for an organization, folder or repository.

### Synopsis

Enable a Libraries policy by creating a binding. If a binding already exists
for the (parent, ecosystem, mode), its mode is updated. The default mode
is ENFORCE.

Deprecated: it is being replaced by "chainctl policy enable --policy=POLICY --mode=MODE --resource-type=ECOSYSTEM --param=KEY=VALUE". ECOSYSTEM is one of DotNet, Go, Java, Javascript, Python. MODE is ENFORCE or DRY_RUN, which replaces PREVIEW. Keep using it until Chainguard announces that your organization has moved to the policies API.

```
chainctl libraries policy enable [POLICY] [--parent ORGANIZATION_NAME | ORGANIZATION_ID | FOLDER_NAME | FOLDER_ID] [--ecosystem ECOSYSTEM] [--mode ENFORCE|PREVIEW] [flags]
```

### Examples

```
  # Enable a policy for Go in the repository prod in example.com. Pass the
  # ID that policy create printed: two repositories can use the same name.
  chainctl libraries policy enable 9b6da6e64b45129eb4e9f9f3ce9b69ca2a550c6b/034e4afcda8c0b07/55b470f08e38b4d2 \
  --parent=example.com/prod --ecosystem=go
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

