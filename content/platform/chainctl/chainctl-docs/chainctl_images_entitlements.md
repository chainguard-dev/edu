---
date: 2026-12-11T22:23:17Z
title: "chainctl images entitlements"
slug: chainctl_images_entitlements
url: /platform/chainctl/chainctl-docs/chainctl_images_entitlements/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images entitlements

Manage entitlements to registry repositories.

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

* [chainctl images](/platform/chainctl/chainctl-docs/chainctl_images/)	 - Images related commands for the Chainguard platform.
* [chainctl images entitlements add-image](/platform/chainctl/chainctl-docs/chainctl_images_entitlements_add-image/)	 - Add a catalog image to a Per-Image, Starter or Team organization's registry entitlement.
* [chainctl images entitlements list](/platform/chainctl/chainctl-docs/chainctl_images_entitlements_list/)	 - List registry entitlements of an organization.
* [chainctl images entitlements remove-image](/platform/chainctl/chainctl-docs/chainctl_images_entitlements_remove-image/)	 - Remove a catalog image from an organization's registry entitlement.
* [chainctl images entitlements summary](/platform/chainctl/chainctl-docs/chainctl_images_entitlements_summary/)	 - Show entitlement summary for an organization.
* [chainctl images entitlements swap-image](/platform/chainctl/chainctl-docs/chainctl_images_entitlements_swap-image/)	 - Atomically swap catalog images on an organization's registry entitlement.

