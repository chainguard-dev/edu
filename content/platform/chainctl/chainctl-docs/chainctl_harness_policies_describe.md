---
date: 2026-12-29T20:54:18Z
title: "chainctl harness policies describe"
slug: chainctl_harness_policies_describe
url: /platform/chainctl/chainctl-docs/chainctl_harness_policies_describe/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl harness policies describe

Print one security policy, as a file for policies apply.

```
chainctl harness policies describe NAME [--parent ORG] [flags]
```

### Options

```
      --parent string   Organization (name or UIDP). Defaults to the default.group config value; with neither, prompts unless you belong to one organization.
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

* [chainctl harness policies](/platform/chainctl/chainctl-docs/chainctl_harness_policies/)	 - Set which repositories the security review of pull requests covers, and what it blocks.

