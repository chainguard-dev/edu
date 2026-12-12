---
date: 2026-12-11T22:23:17Z
title: "chainctl checks reviews"
slug: chainctl_checks_reviews
url: /platform/chainctl/chainctl-docs/chainctl_checks_reviews/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl checks reviews

Show what Checks' code reviewers stored about a pull request.

### Synopsis

Show a pull request's code review as Checks' reviewers stored it: each reviewer's pass at the head, the review threads with the finding each was opened with, and the rest of the discussion, people's comments and reviews included. REF is a pull request URL or owner/repo#N.

The discussion is the reviewers' last read of it from GitHub, refreshed on the pull request's comment and review events, so it can trail GitHub; the output says when it was read. Unresolved threads are listed first. A pull request whose owner is not linked to the organization, or that no reviewer has read, is not found.

Comments are the repository's and GitHub's text, shown one line each. With --output json the review is printed as the API returns it, every comment whole.

```
chainctl checks reviews REF [--sandbox-url URL] [--parent ORGANIZATION_NAME | ORGANIZATION_ID] [--output=json]
```

### Examples

```
  # A pull request's review
  chainctl checks reviews chainguard-dev/mono#1234

  # The whole review, for a script or an agent
  chainctl checks reviews https://github.com/chainguard-dev/mono/pull/1234 -o json
```

### Options

```
      --parent string        The organization or folder (name or ID) the Runs are in. Defaults to $CHAINCTL_SANDBOX_GROUP, then the default.group config value (env: CHAINGUARD_DEFAULT_GROUP).
      --sandbox-url string   URL of the sandbox control plane serving the WorkflowRuns API. Overridden by $CHAINCTL_WORKFLOWRUNS_URL. (default "https://workflowruns.chainbox.dev")
      --token string         Bearer token for the sandbox host. Overrides $CHAINCTL_AUTH_TOKEN and the chainctl session. Prefer passing it via the environment to keep it out of shell history.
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

* [chainctl checks](/platform/chainctl/chainctl-docs/chainctl_checks/)	 - Inspect and manage a repository's Checks on the Chainguard sandbox plane.

