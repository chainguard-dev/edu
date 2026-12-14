---
date: 2026-12-11T22:23:17Z
title: "chainctl develop codex"
slug: chainctl_develop_codex
url: /platform/chainctl/chainctl-docs/chainctl_develop_codex/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl develop codex

Manage the Codex login used by your development sessions.

### Options inherited from parent commands

```
      --api string                     The url of the Chainguard platform API. (default "https://console-api.enforce.dev")
      --audience string                The Chainguard token audience to request. (default "https://console-api.enforce.dev")
      --config string                  A specific chainctl config file. Uses CHAINCTL_CONFIG environment variable if a file is not passed explicitly.
      --console string                 The url of the Chainguard platform Console. (default "https://console.chainguard.dev")
      --force-color[=true|false]       Force color output even when stdout is not a TTY.
  -h, --help[=true|false]              Help for chainctl
      --issuer string                  The url of the Chainguard STS endpoint. (default "https://issuer.enforce.dev")
      --log-level string               Set the log level (debug, info) (default "ERROR")
      --non-interactive[=true|false]   Disable prompts; fail if a session or group choice is ambiguous.
  -o, --output string                  Output format. One of: [csv, env, go-template, id, json, markdown, none, table, terse, tree, wide]
      --parent string                  Organization or folder name/ID (defaults to $CHAINCTL_SANDBOX_GROUP, then default.group).
  -v, --v int                          Set the log verbosity level.
```

### SEE ALSO

* [chainctl develop](/platform/chainctl/chainctl-docs/chainctl_develop/)	 - Open or resume a cloud development session.
* [chainctl develop codex login](/platform/chainctl/chainctl-docs/chainctl_develop_codex_login/)	 - Log in to ChatGPT for Codex in your sessions.
* [chainctl develop codex logout](/platform/chainctl/chainctl-docs/chainctl_develop_codex_logout/)	 - Forget your Codex login and clear it from sessions.
* [chainctl develop codex status](/platform/chainctl/chainctl-docs/chainctl_develop_codex_status/)	 - Show the Codex login held for your sessions.

