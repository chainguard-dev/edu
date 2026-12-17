---
date: 2026-12-16T11:16:07Z
title: "chainctl registry repos"
slug: chainctl_registry_repos
url: /platform/chainctl/chainctl-docs/chainctl_registry_repos/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl registry repos

Manage explicitly provisioned private repositories.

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

* [chainctl registry](/platform/chainctl/chainctl-docs/chainctl_registry/)	 - Manage private customer registries and repositories.
* [chainctl registry repos create](/platform/chainctl/chainctl-docs/chainctl_registry_repos_create/)	 - Create a private repository beneath the organization's Registry.
* [chainctl registry repos delete](/platform/chainctl/chainctl-docs/chainctl_registry_repos_delete/)	 - Delete a private repository and its content references.
* [chainctl registry repos describe](/platform/chainctl/chainctl-docs/chainctl_registry_repos_describe/)	 - Describe a private repository by its stable UIDP.
* [chainctl registry repos list](/platform/chainctl/chainctl-docs/chainctl_registry_repos_list/)	 - List an organization's private repositories.

