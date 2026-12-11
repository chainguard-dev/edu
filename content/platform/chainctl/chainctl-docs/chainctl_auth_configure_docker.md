---
date: 2026-12-10T11:40:57Z
title: "chainctl auth configure docker"
slug: chainctl_auth_configure_docker
url: /platform/chainctl/chainctl-docs/chainctl_auth_configure_docker/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl auth configure docker

Configure a Docker credential helper

```
chainctl auth configure docker [flags]
```

### Options

```
      --headless[=true|false]              Log in without a browser on this machine: open the printed URL on another device, then approve the login.
      --identity string                    The unique ID of the identity to assume when logging in.
      --identity-provider string           The unique ID of the customer managed identity provider to authenticate with. Mutually exclusive with --org-name.
      --identity-token string              Use an explicit passed identity token or token path.
      --images[=true|false]                Also configure the experimental customer images registry
      --name string                        Optional name for the pull token (default "pull-token")
      --org-name string                    Organization to use for authentication. If configured the organization's custom identity provider will be used. Mutually exclusive with --identity-provider.
      --parent string                      The IAM organization or folder with which the pull-token identity is associated.
      --pull-token[=true|false]            Whether to register a pull token that can pull images
      --registered[=true|false]            Also configure the registered registry in platform.registered-registry
      --save[=true|false]                  If true with --pull-token, save the pull token to the Docker config
      --social-login string                Which of the default identity providers to use for authentication. Must be one of: email, google, github, gitlab
      --sts-http1-downgrade[=true|false]   Downgrade STS requests to HTTP/1.x
      --ttl ns                             Time To Live for the validity of the pull token. Valid unit strings range from nanoseconds to hours and are ns, `us`, `ms`, `s`, `m`, and `h`. The maximum depends on the organization's plan: 720h (30 days) for Starter, 168h (7 days) for Team and 8760h (one year) for other plans. (default 720h0m0s)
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

* [chainctl auth configure](/platform/chainctl/chainctl-docs/chainctl_auth_configure/)	 - Configure a local tool to authenticate to Chainguard.

