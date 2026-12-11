---
date: 2026-12-10T11:40:57Z
title: "chainctl libraries entitlements create"
slug: chainctl_libraries_entitlements_create
url: /platform/chainctl/chainctl-docs/chainctl_libraries_entitlements_create/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries entitlements create

Create ecosystem library entitlements for an organization.

```
chainctl libraries entitlements create --parent=PARENT --ecosystems=LANGUAGE1,LANGUAGE2,... [--output=json|table] [flags]
```

### Options

```
      --ecosystems strings   The language ecosystems to entitle to the parent org.
      --parent string        The name or id of the org to create an entitlement for.
      --policy string        The policy to apply to the entitlement (chainguard, chainguard_and_upstream). Defaults to chainguard_and_upstream.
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

* [chainctl libraries entitlements](/platform/chainctl/chainctl-docs/chainctl_libraries_entitlements/)	 - Manage entitlements to language ecosystem libraries.

