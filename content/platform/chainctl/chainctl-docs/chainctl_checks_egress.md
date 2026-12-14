---
date: 2026-12-11T22:23:17Z
title: "chainctl checks egress"
slug: chainctl_checks_egress
url: /platform/chainctl/chainctl-docs/chainctl_checks_egress/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl checks egress

Show the network destinations a check's guest tried to reach.

### Synopsis

Print a check's egress record: every DNS name the check's guest looked up and every TCP destination it connected to, with the verdict the job's egress policy gave each (allow, deny, or destroy, a refusal that ended the guest), and the requests the host's proxy forwarded for it, with the kind of credential the proxy attached.

REF is a directory (its HEAD), a pull request URL or owner/repo#N, a full 40-character commit SHA, or a Run or WorkflowRun id; the current directory by default. With --check, that check's record; without it, every check that has one, each introduced by a line naming it. --denied prints only the refused lookups and connections.

The microVM host records egress beside enforcement and the record is observational: it is set once the check finishes, and only for its current attempt. A record marked truncated dropped observations at a cap, so the guest reached more than it lists. Names in it are chosen by the guest, so each is sanitized. With -o json each check's record is printed as the API returns it, with the allowlist drafted from it.

```
chainctl checks egress [REF] --check CHECK [--workflow WORKFLOW] [--denied] [--sandbox-url URL] [--parent ORGANIZATION_NAME | ORGANIZATION_ID] [--output=json|table]
```

### Examples

```
  # Did the check reach iamcredentials.googleapis.com?
  chainctl checks egress acme/app#123 --check deploy

  # Only what the policy refused, for every check of this checkout's Run
  chainctl checks egress --denied
```

### Options

```
      --check string          The check, by name.
      --denied[=true|false]   Print only the lookups and connections the policy refused.
      --parent string         The organization or folder (name or ID) the Runs are in. Defaults to $CHAINCTL_SANDBOX_GROUP, then the default.group config value (env: CHAINGUARD_DEFAULT_GROUP).
      --sandbox-url string    URL of the sandbox control plane serving the WorkflowRuns API. Overridden by $CHAINCTL_WORKFLOWRUNS_URL. (default "https://workflowruns.chainbox.dev")
      --token string          Bearer token for the sandbox host. Overrides $CHAINCTL_AUTH_TOKEN and the chainctl session. Prefer passing it via the environment to keep it out of shell history.
      --workflow string       The workflow the check is in, when two workflows have a check of that name.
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

