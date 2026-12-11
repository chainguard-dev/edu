---
date: 2026-12-10T11:40:57Z
title: "chainctl guardener github migrate get"
slug: chainctl_guardener_github_migrate_get
url: /platform/chainctl/chainctl-docs/chainctl_guardener_github_migrate_get/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl guardener github migrate get

Show the state of a migration operation.

### Synopsis

Show the state of a migration operation returned by "migrate create".

OPERATION is the operation name (operations/migrate/{group}/{id}). The owning
group is derived from the name unless --parent is given. Pass --wait to poll
until the operation completes.

Each feature requires its own migration permission on the owning group; denied
features are reported separately. Actions migration uses guardener.actions.migrate,
and image migration uses guardener.images.migrate.

```
chainctl guardener github migrate get OPERATION [flags]
```

### Options

```
      --parent string       Name or UIDP of the owning group. Derived from the operation name if omitted.
      --timeout duration    How long to poll when --wait is set. (default 10m0s)
      --wait[=true|false]   Poll until the migration operation completes.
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

* [chainctl guardener github migrate](/platform/chainctl/chainctl-docs/chainctl_guardener_github_migrate/)	 - Migrate the Actions and images enabled by a repository's configuration.

