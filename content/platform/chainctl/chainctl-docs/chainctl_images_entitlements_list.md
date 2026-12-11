---
date: 2026-12-10T11:40:57Z
title: "chainctl images entitlements list"
slug: chainctl_images_entitlements_list
url: /platform/chainctl/chainctl-docs/chainctl_images_entitlements_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images entitlements list

List registry entitlements of an organization.

```
chainctl images entitlements list --parent=PARENT [--all] [--removed-images] [--output=json|table|wide] [flags]
```

### Options

```
  -a, --all[=true|false]              Include expired entitlements in the output.
      --parent string                 The name or id of the org to list registry entitlements for.
      --removed-images[=true|false]   List the images removed from the entitlements instead of their live images, each with its removal time and whether the removal was charged against the swap budget. Requires -o wide or -o json.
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

