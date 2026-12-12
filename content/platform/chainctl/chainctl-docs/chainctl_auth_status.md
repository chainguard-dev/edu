---
date: 2026-12-11T22:23:17Z
title: "chainctl auth status"
slug: chainctl_auth_status
url: /platform/chainctl/chainctl-docs/chainctl_auth_status/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl auth status

Inspect the local Chainguard Token.

### Synopsis

Inspect the local Chainguard Token.

Exits 0 when the token is valid and 1 when it is missing, expired, or invalid and cannot be renewed, or when the platform cannot be reached. With --quick, the token is checked locally without contacting the platform.

```
chainctl auth status [--output=json|table|terse] [flags]
```

### Options

```
      --headless[=true|false]      Log in without a browser on this machine: open the printed URL on another device, then approve the login.
      --identity string            The unique ID of the identity to assume when logging in.
      --identity-provider string   The unique ID of the customer managed identity provider to authenticate with. Mutually exclusive with --org-name.
      --identity-token string      Use an explicit passed identity token or token path.
      --org-name string            Organization to use for authentication. If configured the organization's custom identity provider will be used. Mutually exclusive with --identity-provider.
      --quick[=true|false]         Whether to perform quick offline token checks (vs. calling the Validate API).
      --social-login string        Which of the default identity providers to use for authentication. Must be one of: email, google, github, gitlab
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

* [chainctl auth](/platform/chainctl/chainctl-docs/chainctl_auth/)	 - Auth related commands for the Chainguard platform.

