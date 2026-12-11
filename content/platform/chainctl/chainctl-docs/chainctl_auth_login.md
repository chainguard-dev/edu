---
date: 2026-12-10T11:40:57Z
title: "chainctl auth login"
slug: chainctl_auth_login
url: /platform/chainctl/chainctl-docs/chainctl_auth_login/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl auth login

Login to the Chainguard platform.

```
chainctl auth login [--invite-code=INVITE_CODE] [--identity-token=PATH_TO_TOKEN] [--identity=IDENTITY_ID] [--identity-provider=IDP_ID] [--org-name=ORG_NAME] [--audience=AUDIENCE]... [--social-login={email|google|github|gitlab}] [--headless] [--prefer-ambient-credentials] [--output=id|json|none|table]
```

### Examples

```
  # Default auth login flow:
  chainctl auth login
  
  # Headless login using --org-name
  chainctl auth login --headless --org-name my-org
  
  # Register by accepting an invite to an existing location
  chainctl auth login --invite-code eyJncnAiOiI5MzA...
```

### Options

```
      --audience stringArray                      The Chainguard token audience to request. Can be specified multiple times. An interactive login for a platform audience (API, registry, apk, images, libraries, skills, uploads, the hosted sandbox sessions and workflow runs, and Facts analytics) mints one refresh token covering all of them, so a single login serves every platform audience; any other audience is minted on its own. When the cached session lacks any platform audience, the login signs in again rather than renewing it. Defaults to the comma-separated list in $CHAINCTL_AUDIENCES when set.
      --headless[=true|false]                     Log in without a browser on this machine: open the printed URL on another device, then approve the login.
      --identity string                           The unique ID of the identity to assume when logging in.
      --identity-provider string                  The unique ID of the customer managed identity provider to authenticate with. Mutually exclusive with --org-name.
      --identity-token string                     Use an explicit passed identity token or token path.
      --invite-code string                        Registration invite code.
      --open-url[=true|false]                     In --headless mode, also open the device-flow URL in a browser after printing it. Overrides auth.headless.open-url when set explicitly.
      --org-name string                           Organization to use for authentication. If configured the organization's custom identity provider will be used. Mutually exclusive with --identity-provider.
      --prefer-ambient-credentials[=true|false]   Auth with ambient credentials, if present, before using a supplied identity token.
      --social-login string                       Which of the default identity providers to use for authentication. Must be one of: email, google, github, gitlab
      --sts-http1-downgrade[=true|false]          Downgrade STS requests to HTTP/1.x
```

### Options inherited from parent commands

```
      --api string                 The url of the Chainguard platform API. (default "https://console-api.enforce.dev")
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

