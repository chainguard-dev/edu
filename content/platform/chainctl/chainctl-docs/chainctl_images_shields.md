---
date: 2026-12-17T23:35:15Z
title: "chainctl images shields"
slug: chainctl_images_shields
url: /platform/chainctl/chainctl-docs/chainctl_images_shields/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images shields

Java exploit shields: small Java agents that block one known vulnerability until the patched image is deployed.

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
* [chainctl images shields disable](/platform/chainctl/chainctl-docs/chainctl_images_shields_disable/)	 - Stop new Java exploit shields for an organization.
* [chainctl images shields init](/platform/chainctl/chainctl-docs/chainctl_images_shields_init/)	 - Turn Java exploit shields on for an organization, once.
* [chainctl images shields list](/platform/chainctl/chainctl-docs/chainctl_images_shields_list/)	 - List the shields that apply to an image.

