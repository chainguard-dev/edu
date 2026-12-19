---
date: 2026-12-18T12:03:24Z
title: "chainctl images shields init"
slug: chainctl_images_shields_init
url: /platform/chainctl/chainctl-docs/chainctl_images_shields_init/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images shields init

Turn Java exploit shields on for an organization, once.

### Synopsis

Turn Java exploit shields on for an organization. Run it once: the
organization then holds every published Java exploit shield, and every new
one. The shields take no image slot.

It creates \<org>/shields/java/catalog, a copy of the shield catalog that
stays in sync. Chainguard creates each shield beside it within about 15
minutes, and keeps them current.

It also adds the shield-fetch image, which checks a shield's signature and
writes the JVM option to load it. Today shield-fetch takes one image slot,
like any other image. Pass --no-shield-fetch to leave it out.

Turn shields off with chainctl images shields disable. Running init again
changes nothing once shields are on.

An owner who can create folders and repos turns shields on at once. One who
cannot, as in a Starter organization, asks for them by this command adding
shield-fetch: the catalog and the shields then appear within about 30
minutes.

```
chainctl images shields init [--parent=ORG] [--no-shield-fetch]
```

### Options

```
      --no-shield-fetch[=true|false]   Do not add the shield-fetch image.
      --parent string                  The name or ID of the organization. Defaults to the default.group config value (env: CHAINGUARD_DEFAULT_GROUP).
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

* [chainctl images shields](/platform/chainctl/chainctl-docs/chainctl_images_shields/)	 - Java exploit shields: small Java agents that block one known vulnerability until the patched image is deployed.

