---
date: 2026-12-16T11:16:07Z
title: "chainctl auth goauth"
slug: chainctl_auth_goauth
url: /platform/chainctl/chainctl-docs/chainctl_auth_goauth/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl auth goauth

GOAUTH credential helper for Chainguard Libraries for Go.

### Synopsis

GOAUTH credential helper for Chainguard Libraries for Go.

The go command runs this command to authenticate its requests to Chainguard
Libraries for Go, so no long-lived pull token needs to be stored in ~/.netrc.
It prints your current Chainguard session's token for the libraries registry
in the format described by "go help goauth", refreshing the token first when
it is about to expire.

Credentials are only ever printed for the Chainguard Libraries registry host,
spelled exactly as chainctl names it in GOPROXY. GOAUTH is consulted for every
HTTPS host the go command fetches from, and every other host gets no
credentials from this command. When the go command's GOPROXY does not name the
registry, this command prints nothing and does not touch your session.

When you have no session, the go command's first call starts the usual
chainctl login, with its messages on your terminal, as long as GOPROXY names
the Chainguard Libraries registry and the go command was started from a
terminal. Calls the go command makes to retry a failed request never start a
login, so parallel fetches cannot open several browsers. That login cannot
show the identity provider chooser: if you sign in with an organization's
identity provider, run "chainctl auth login" first, or set
default.org-name or default.identity-provider in the chainctl config.

Without a terminal, when the CI environment variable is set, or when
CHAINCTL_GOAUTH_NO_LOGIN is true, this command never starts a login: log in
first, in CI with an assumable identity (for example with --identity). Set
CHAINCTL_GOAUTH_NO_LOGIN=true for programs that run the go command in the
background from a terminal, such as gopls in a terminal editor.

```
chainctl auth goauth [URL] [flags]
```

### Examples

```
  # Use your Chainguard session for Chainguard Libraries for Go.
  go env -w GOPROXY=https://libraries.cgr.dev/go
  go env -w GOAUTH='chainctl auth goauth;netrc'
  
  # Print the credentials the go command would receive.
  chainctl auth goauth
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

