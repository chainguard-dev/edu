---
date: 2026-12-10T11:40:57Z
title: "chainctl skills push"
slug: chainctl_skills_push
url: /platform/chainctl/chainctl-docs/chainctl_skills_push/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl skills push

Package a skill directory and publish it to uploads.cgr.dev.

### Synopsis

Package a skill directory and publish it to uploads.cgr.dev.

Reads SKILL.md from the specified directory (default: current directory),
validates the skill, and pushes an OCI artifact to uploads.cgr.dev/\<org>/\<name>:\<tag>.

```
chainctl skills push [<path>] [flags]
```

### Options

```
      --dry-run[=true|false]   Build and validate without pushing.
  -g, --group string           Org or folder to publish under, e.g. "chainguard" or "chainguard/github" (default: current chainctl context).
  -t, --tag stringArray        Version tag to apply (repeatable, e.g. -t v1.0.0 -t latest). (default [latest])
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

