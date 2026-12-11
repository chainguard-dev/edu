---
date: 2026-12-10T11:40:57Z
title: "chainctl skills uninstall"
slug: chainctl_skills_uninstall
url: /platform/chainctl/chainctl-docs/chainctl_skills_uninstall/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl skills uninstall

Remove a skill from agent directories on the local machine.

### Synopsis

Remove a skill from agent directories on the local machine.

\<name> is the skill name (no org or tag needed — operates on local files only).

By default uninstall removes the project-local copy. If a global copy also
exists, it is left in place and a warning is printed; re-run with --global to
remove it.

uninstall is a local-only operation and does not modify the registry.

```
chainctl skills uninstall <name> [flags]
```

### Options

```
  -a, --agent stringArray     Remove from specific agents only (default: all installed locations).
      --global[=true|false]   Remove from global directories instead of project-local.
  -y, --yes[=true|false]      Automatic yes to prompts; assume "yes" as answer to all prompts and run non-interactively.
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

* [chainctl skills](/platform/chainctl/chainctl-docs/chainctl_skills/)	 - Skills registry related commands.

