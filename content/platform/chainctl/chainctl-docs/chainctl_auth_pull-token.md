---
date: 2026-12-10T11:40:57Z
title: "chainctl auth pull-token"
slug: chainctl_auth_pull-token
url: /platform/chainctl/chainctl-docs/chainctl_auth_pull-token/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl auth pull-token

Create a pull token.

### Synopsis

Create a pull token, a long-lived credential for pulling from Chainguard
in environments that cannot sign in.

--repository is the kind of registry the token pulls from: oci, apk, or a
library ecosystem such as javascript or java. --parent is where the token
belongs. A token for an organization pulls from the organization's default
Libraries repository and from every named repository in it. A token for one
Libraries repository, created with --parent ORG/REPO, pulls only from that
repository's URL, never from the default repository or another repository,
and grants no right to change the repository.

```
chainctl auth pull-token [flags]
```

### Options

```
      --description string   Optional description for the pull token.
      --name string          Optional name for the pull token. (default "pull-token")
      --parent string        Name or UIDP of the organization or folder the pull token belongs to. Pass ORG/REPO, such as example.com/prod, for a token that pulls only from one Libraries repository.
      --repository string    Comma-separated repository types to create one pull token for, each one of: oci, apk, python_athena, go_athena, rust_athena, swift_athena, java, python, ruby, php_athena, java_athena, dotnet_athena, swift, javascript, javascript_athena, dotnet, go, ruby_athena, rust, php. "all" selects oci and apk. The token gets one role binding per repository type. This names the kind of registry, not a Libraries repository: pass that in --parent as ORG/REPO. (default "oci")
      --save[=true|false]    Save the OCI registry pull token to the Docker configuration.
      --ttl ns               Time To Live for the validity of the pull token. Valid unit strings range from nanoseconds to hours and are ns, `us`, `ms`, `s`, `m`, and `h`. The maximum depends on the organization's plan: 720h (30 days) for Starter, 168h (7 days) for Team and 8760h (one year) for other plans. (default 720h0m0s)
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
* [chainctl auth pull-token create](/platform/chainctl/chainctl-docs/chainctl_auth_pull-token_create/)	 - Create a pull token.
* [chainctl auth pull-token list](/platform/chainctl/chainctl-docs/chainctl_auth_pull-token_list/)	 - List all pull-tokens

