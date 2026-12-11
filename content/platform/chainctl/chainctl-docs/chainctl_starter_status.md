---
date: 2026-12-10T11:40:57Z
title: "chainctl starter status"
slug: chainctl_starter_status
url: /platform/chainctl/chainctl-docs/chainctl_starter_status/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl starter status

Show Chainguard Starter organization status, quota, and image readiness.

### Synopsis

Show the status of your Chainguard Starter organization.

Reports the registry path, the Chainguard Libraries host, account
provisioning status, image quota usage, and per-image readiness —
INITIALIZING until the catalog syncer has both created the repo and
mirrored at least one tag, READY afterwards.

The registry path names an organization by its domain, or by its ID when
it has no verified domain, as for a personal email address. The
Chainguard Libraries host is a separate address, the one a package
manager pulls from.

Use this command to check whether a newly-added image is pullable yet,
or to confirm your starter org has finished provisioning before
running 'chainctl starter add-images'.

```
chainctl starter status [flags]
```

### Options

```
      --parent string   The name, path or ID of the Starter, Team or customer organization, when your account is bound to more than one.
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

* [chainctl starter](/platform/chainctl/chainctl-docs/chainctl_starter/)	 - Manage Chainguard Starter organizations

