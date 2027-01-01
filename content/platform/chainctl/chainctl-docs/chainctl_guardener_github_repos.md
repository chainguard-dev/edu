---
date: 2026-12-29T20:54:18Z
title: "chainctl guardener github repos"
slug: chainctl_guardener_github_repos
url: /platform/chainctl/chainctl-docs/chainctl_guardener_github_repos/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl guardener github repos

List the repositories a linked GitHub installation can reach.

### Synopsis

List the repositories a linked GitHub installation can reach.

The listing is read from GitHub as the installation, so it is the repository
selection the account made for the guardener GitHub App as GitHub reports it
now, rather than what guardener has stored. Archived repositories are left out.

Pass --installation either the organization login, as "github status" reports
it, or the installation ID. A value that is all digits is read as an ID, so an
organization whose login is all digits is named by its installation ID.

One page is listed at a time. When more repositories remain, the command that
lists the next page is printed; pass --all to list every repository instead.

Requires the guardener.association.list capability on the group.

```
chainctl guardener github repos [flags]
```

### Options

```
      --all[=true|false]      List every repository instead of one page.
      --installation string   GitHub organization login, or installation ID, of the linked installation whose repositories to list. An all-digit value is read as an ID.
      --limit int             The most repositories to list in one page, at most 100. (default 30)
  -o, --output string         Output format: table or json. (default "table")
      --page-token string     Continue from the page token printed by an earlier listing.
      --parent string         Name or UIDP of the Chainguard group the installation is linked to. Defaults to the default.group config value (env: CHAINGUARD_DEFAULT_GROUP). Prompts interactively if neither is set.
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
  -v, --v int                      Set the log verbosity level.
```

### SEE ALSO

* [chainctl guardener github](/platform/chainctl/chainctl-docs/chainctl_guardener_github/)	 - Link and unlink a GitHub organization to a Chainguard group.

