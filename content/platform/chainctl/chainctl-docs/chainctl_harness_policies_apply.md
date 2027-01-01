---
date: 2026-12-29T20:54:18Z
title: "chainctl harness policies apply"
slug: chainctl_harness_policies_apply
url: /platform/chainctl/chainctl-docs/chainctl_harness_policies_apply/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl harness policies apply

Create a security policy from a file, or change the one of its name.

### Synopsis

Create a security policy, or replace the one of the same name. The file is YAML:

  name: company
  repos: [acme/*]
  exclude: [acme/sandbox]
  block_at: high                      # high, medium or low
  rulesets:
    chainguard/default: comment       # shadow, comment or block

A ruleset is chainguard/default, or owner/repo//folder for one of your own in a
GitHub repository linked to the organization. owner/repo//folder@branch tries a
branch, in shadow only.

shadow records what a ruleset finds and shows nobody. comment posts findings and
says what would block. block fails the pull request's "Chainguard Security
Policy" check on a finding at block_at or above.

A change reaches pull requests that are already open too, which can take a while
in a large organization. "chainctl harness policies history" says when all of
them are queued for a check.

```
chainctl harness policies apply --file FILE [--parent ORG] [--yes] [flags]
```

### Examples

```

# Print a policy, edit it, and put it back
chainctl harness policies describe company > company.yaml
chainctl harness policies apply --file company.yaml
```

### Options

```
  -f, --file string        The policy's file, or - for standard input.
      --parent string      Organization (name or UIDP). Defaults to the default.group config value; with neither, prompts unless you belong to one organization.
      --yes[=true|false]   Write it without asking to confirm.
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

* [chainctl harness policies](/platform/chainctl/chainctl-docs/chainctl_harness_policies/)	 - Set which repositories the security review of pull requests covers, and what it blocks.

