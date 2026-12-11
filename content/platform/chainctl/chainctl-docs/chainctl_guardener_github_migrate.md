---
date: 2026-12-10T11:40:57Z
title: "chainctl guardener github migrate"
slug: chainctl_guardener_github_migrate
url: /platform/chainctl/chainctl-docs/chainctl_guardener_github_migrate/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl guardener github migrate

Migrate the Actions and images enabled by a repository's configuration.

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

* [chainctl guardener github](/platform/chainctl/chainctl-docs/chainctl_guardener_github/)	 - Link and unlink a GitHub organization to a Chainguard group.
* [chainctl guardener github migrate create](/platform/chainctl/chainctl-docs/chainctl_guardener_github_migrate_create/)	 - Enqueue the repository's configured Actions and image migrations.
* [chainctl guardener github migrate get](/platform/chainctl/chainctl-docs/chainctl_guardener_github_migrate_get/)	 - Show the state of a migration operation.
* [chainctl guardener github migrate list](/platform/chainctl/chainctl-docs/chainctl_guardener_github_migrate_list/)	 - List a group's migration operations.

