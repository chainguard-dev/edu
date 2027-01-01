---
date: 2026-12-29T20:54:18Z
title: "chainctl checks outputs"
slug: chainctl_checks_outputs
url: /platform/chainctl/chainctl-docs/chainctl_checks_outputs/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl checks outputs

List or download the directories a check published.

### Synopsis

List the directories one attempt at a check published through "outputs:", or download one of them.

REF is a directory (its HEAD), a pull request URL or owner/repo#N, a full 40-character commit SHA, or a Run or WorkflowRun id; the current directory by default. --attempt reads that attempt instead of the current one; "checks attempts" lists them.

--download writes the output's files into a new directory, and fails if that directory exists. The files are whatever the check produced: a symlink that is absolute or leads outside the directory is left out and reported. A download that fails leaves no directory behind.

```
chainctl checks outputs [REF] --check CHECK [--workflow WORKFLOW] [--attempt N] [--download NAME [--dir DIR]] [--sandbox-url URL] [--parent ORGANIZATION_NAME | ORGANIZATION_ID] [--output=json]
```

### Examples

```
  # What did the build publish?
  chainctl checks outputs acme/app#123 --check build

  # Download its "binaries" output into ./binaries
  chainctl checks outputs acme/app#123 --check build --download binaries
```

### Options

```
      --attempt int32        Read this attempt of the check instead of its current one.
      --check string         The check, by name.
      --dir string           With --download, the directory to create for the output's files; it must not exist. By default ./NAME.
      --download string      Download the output of this name.
      --parent string        The organization or folder (name or ID) the Runs are in. Defaults to $CHAINCTL_SANDBOX_GROUP, then the default.group config value (env: CHAINGUARD_DEFAULT_GROUP).
      --sandbox-url string   URL of the sandbox control plane serving the WorkflowRuns API. Overridden by $CHAINCTL_WORKFLOWRUNS_URL. (default "https://workflowruns.chainbox.dev")
      --token string         Bearer token for the sandbox host. Overrides $CHAINCTL_AUTH_TOKEN and the chainctl session. Prefer passing it via the environment to keep it out of shell history.
      --workflow string      The workflow the check is in, when two workflows have a check of that name.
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

