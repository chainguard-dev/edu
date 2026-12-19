---
date: 2026-12-18T12:03:24Z
title: "chainctl registry repos create"
slug: chainctl_registry_repos_create
url: /platform/chainctl/chainctl-docs/chainctl_registry_repos_create/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl registry repos create

Create a private repository beneath the organization's Registry.

```
chainctl registry repos create NAME --parent ORGANIZATION_NAME | ORGANIZATION_ID [--description TEXT] [flags]
```

### Examples

```
chainctl registry repos create team/api --parent my-org
```

### Options

```
  -d, --description string   Human-readable repository description.
      --parent string        The organization (name or root UIDP) owning the Registry. Defaults to the default.group config value (env: CHAINGUARD_DEFAULT_GROUP).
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

* [chainctl registry repos](/platform/chainctl/chainctl-docs/chainctl_registry_repos/)	 - Manage explicitly provisioned private repositories.

