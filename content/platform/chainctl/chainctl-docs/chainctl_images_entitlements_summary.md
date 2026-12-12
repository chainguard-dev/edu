---
date: 2026-12-11T22:23:17Z
title: "chainctl images entitlements summary"
slug: chainctl_images_entitlements_summary
url: /platform/chainctl/chainctl-docs/chainctl_images_entitlements_summary/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images entitlements summary

Show entitlement summary for an organization.

```
chainctl images entitlements summary [--parent=PARENT] [--removed-images] [flags]
```

### Options

```
      --parent string                 The name or id of the org to view the entitlements summary for.
      --removed-images[=true|false]   Report the images removed under each unexpired entitlement instead of the live summary. CHARGED shows whether a removal was charged against the swap quota, not whether it still counts in the current 30-day window.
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

* [chainctl images entitlements](/platform/chainctl/chainctl-docs/chainctl_images_entitlements/)	 - Manage entitlements to registry repositories.

