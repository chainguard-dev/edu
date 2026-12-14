---
date: 2026-12-11T22:23:17Z
title: "chainctl develop doctor"
slug: chainctl_develop_doctor
url: /platform/chainctl/chainctl-docs/chainctl_develop_doctor/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl develop doctor

Check what your first development session needs.

### Synopsis

Check, for the group and the checkout in the working directory, what a
development session needs: Workspaces turned on and its terms accepted, the
GitHub App installed where the checkout's repositories need it, your GitHub,
Claude and Google logins, and the checkout's environment file. Each line says
ok, missing or unknown, and the command that fixes a missing one. It also
shows how many sessions you have running, and your plan's session limits per
organization and per user.

doctor only reads: it changes nothing and opens no browser. It exits 1 when a
required check is missing, and 0 otherwise.

```
chainctl develop doctor [--output=json|table]
```

### Examples

```
  # Check the group and the checkout in the working directory
  chainctl develop doctor

  # Check another group, as JSON
  chainctl develop doctor --parent acme.com -o json
```

### Options inherited from parent commands

```
      --api string                     The url of the Chainguard platform API. (default "https://console-api.enforce.dev")
      --audience string                The Chainguard token audience to request. (default "https://console-api.enforce.dev")
      --config string                  A specific chainctl config file. Uses CHAINCTL_CONFIG environment variable if a file is not passed explicitly.
      --console string                 The url of the Chainguard platform Console. (default "https://console.chainguard.dev")
      --force-color[=true|false]       Force color output even when stdout is not a TTY.
  -h, --help[=true|false]              Help for chainctl
      --issuer string                  The url of the Chainguard STS endpoint. (default "https://issuer.enforce.dev")
      --log-level string               Set the log level (debug, info) (default "ERROR")
      --non-interactive[=true|false]   Disable prompts; fail if a session or group choice is ambiguous.
  -o, --output string                  Output format. One of: [csv, env, go-template, id, json, markdown, none, table, terse, tree, wide]
      --parent string                  Organization or folder name/ID (defaults to $CHAINCTL_SANDBOX_GROUP, then default.group).
  -v, --v int                          Set the log verbosity level.
```

### SEE ALSO

* [chainctl develop](/platform/chainctl/chainctl-docs/chainctl_develop/)	 - Open or resume a cloud development session.

