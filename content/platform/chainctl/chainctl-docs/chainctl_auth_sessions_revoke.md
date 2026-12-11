---
date: 2026-12-10T11:40:57Z
title: "chainctl auth sessions revoke"
slug: chainctl_auth_sessions_revoke
url: /platform/chainctl/chainctl-docs/chainctl_auth_sessions_revoke/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl auth sessions revoke

Revoke one of your sign-in sessions, or all of them.

### Synopsis

Revoke one of your sign-in sessions, or all of them. With --all, the session this chainctl holds is revoked too and its local tokens are deleted.

```
chainctl auth sessions revoke UID|--all [flags]
```

### Options

```
      --all[=true|false]   Revoke every session, then delete the local tokens.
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

* [chainctl auth sessions](/platform/chainctl/chainctl-docs/chainctl_auth_sessions/)	 - List and revoke your sign-in sessions.

