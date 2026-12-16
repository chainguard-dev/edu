---
date: 2026-12-15T11:05:13Z
title: "chainctl registry repos list"
slug: chainctl_registry_repos_list
url: /platform/chainctl/chainctl-docs/chainctl_registry_repos_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl registry repos list

List an organization's private repositories.

```
chainctl registry repos list --parent ORGANIZATION_NAME | ORGANIZATION_ID [flags]
```

### Options

```
      --parent string   The organization (name or root UIDP) whose private repositories to list. Defaults to the default.group config value (env: CHAINGUARD_DEFAULT_GROUP).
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

