---
date: 2026-12-11T22:23:17Z
title: "chainctl libraries policy binding update"
slug: chainctl_libraries_policy_binding_update
url: /platform/chainctl/chainctl-docs/chainctl_libraries_policy_binding_update/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries policy binding update

Update a Libraries policy binding.

### Synopsis

Update the mode of an existing Libraries policy binding.

Deprecated: it is being replaced by "chainctl policy binding create --policy=POLICY --mode=MODE --resource-type=ECOSYSTEM --param=KEY=VALUE". ECOSYSTEM is one of DotNet, Go, Java, Javascript, Python. MODE is ENFORCE or DRY_RUN, which replaces PREVIEW. Keep using it until Chainguard announces that your organization has moved to the policies API.

```
chainctl libraries policy binding update BINDING_ID --mode ENFORCE|PREVIEW [flags]
```

### Options

```
      --mode string   The binding mode (ENFORCE or PREVIEW).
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

