---
date: 2026-12-11T22:23:17Z
title: "chainctl policy check"
slug: chainctl_policy_check
url: /platform/chainctl/chainctl-docs/chainctl_policy_check/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy check

Check an image or library artifact against active policies.

### Synopsis

Evaluate an image or a library artifact against any active policies and
print the result for each.

An image is named by its reference. A library artifact is named by a PURL
that includes its version, and is checked in the organization given by
--parent. Every tier the organization's Libraries entitlement grants is
checked unless --tier names one, which the entitlement must grant.

Exit status is non-zero if any policy returned BLOCKED or ERROR, in any tier
checked and regardless of the policy's mode, so this command is suitable for
use in CI.

```
chainctl policy check IMAGE_REF | PURL [flags]
```

### Examples

```

# Check an image by tag
chainctl policy check cgr.dev/example.com/python:latest

# Check an image by digest
chainctl policy check cgr.dev/example.com/python@sha256:abc...

# Check one version of a library
chainctl policy check pkg:npm/left-pad@1.3.0 --parent example.com

# Check one version of a library in the upstream tier only
chainctl policy check pkg:pypi/requests@2.31.0 --parent example.com --tier upstream

```

### Options

```
      --parent string   The name or id of the organization to check a library artifact in. Refused for an image, which is checked in its repository. Defaults to the default.group config value (env: CHAINGUARD_DEFAULT_GROUP).
      --tier string     Only check a library artifact in this tier: chainguard, upstream or remediated. Defaults to every tier the organization is entitled to. Refused for an image.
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

* [chainctl policy](/platform/chainctl/chainctl-docs/chainctl_policy/)	 - Manage policies.

