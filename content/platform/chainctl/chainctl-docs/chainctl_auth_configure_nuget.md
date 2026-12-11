---
date: 2026-12-10T11:40:57Z
title: "chainctl auth configure nuget"
slug: chainctl_auth_configure_nuget
url: /platform/chainctl/chainctl-docs/chainctl_auth_configure_nuget/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl auth configure nuget

Configure NuGet credentials for Chainguard Libraries for .NET

### Synopsis

Configure NuGet to use Chainguard Libraries for .NET.

By default, this command authenticates using your current Chainguard
session and writes a project-level nuget.config with that session's
token, which expires within the hour. Re-run the command when it does.
In CI, log in first (for example with --identity) and run the command in
the same job.

With --pull-token, it creates a long-lived pull token (30 days unless
--ttl says otherwise) for environments that can't log in to Chainguard
(build servers, CI without OIDC, etc.) and writes it to nuget.config.
Each run creates a new pull token. A Starter organization holds at most
5 unexpired pull tokens, and each run with --pull-token uses one until
it expires; "chainctl auth pull-token list" shows them.

With --repo-name, it points NuGet at a Libraries repository's URL instead
of the organization's default repository. Pass ORG/REPO, or the repository
name alone with --parent. A pull token created with --parent ORG/REPO pulls
only from that repository's URL, never from the default repository or
another repository. Run without --repo-name, the command keeps a repository
URL that is already in nuget.config.

A config created from scratch names the Chainguard feed as its only
source, so a restore cannot fall back to nuget.org. That includes sources
inherited from a parent directory or the user-level config, which a new
file also clears for everything beneath it. An existing config is
amended instead: its own sources and settings are kept, so the feed may
not be the only one, and directives already in the file can stop NuGet
consulting it at all. Either way the command reports whether a
restore would actually reach the feed.

The file configures restore only: the publish endpoint is not a v3
service index, so a source pointing at it would break restore, and
publishing needs its own config.

Credentials are written in cleartext, because NuGet's encrypted
credential store is Windows-only, and the file is readable by its owner
alone on platforms where that is enforceable.

```
chainctl auth configure nuget [flags]
```

### Examples

```
  # Configure NuGet with your current Chainguard session's token, which expires within the hour.
  chainctl auth configure nuget
  
  # Configure NuGet with a long-lived pull token for your organization.
  chainctl auth configure nuget --pull-token --parent=example.com
  
  # Configure NuGet with a pull token that lasts for 24 hours.
  chainctl auth configure nuget --pull-token --parent=example.com --ttl=24h
  
  # Point NuGet at the repository prod of example.com, with a pull token that pulls only from it.
  chainctl auth configure nuget --parent=example.com/prod
  
  # Point NuGet at the repository prod of example.com with your current session's token.
  chainctl auth configure nuget --repo-name=example.com/prod
```

### Options

```
      --headless[=true|false]              Log in without a browser on this machine: open the printed URL on another device, then approve the login.
      --identity string                    The unique ID of the identity to assume when logging in.
      --identity-provider string           The unique ID of the customer managed identity provider to authenticate with. Mutually exclusive with --org-name.
      --identity-token string              Use an explicit passed identity token or token path.
      --name string                        Optional name for the pull token. (default "pull-token")
      --org-name string                    Organization to use for authentication. If configured the organization's custom identity provider will be used. Mutually exclusive with --identity-provider.
      --parent string                      Name or UIDP of the organization the pull token belongs to. Pass ORG/REPO, such as example.com/prod, for a token that pulls only from one Libraries repository.
      --pull-token[=true|false]            Whether to create a pull token for NuGet authentication. Setting --parent, --ttl or --name implies it.
      --repo-name string                   The Libraries repository to point NuGet at, instead of the organization's default repository: ORG/REPO, such as example.com/prod, or the repository name alone with --parent.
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

