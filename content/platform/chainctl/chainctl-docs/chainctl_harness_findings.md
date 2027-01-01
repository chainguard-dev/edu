---
date: 2026-12-29T20:54:18Z
title: "chainctl harness findings"
slug: chainctl_harness_findings
url: /platform/chainctl/chainctl-docs/chainctl_harness_findings/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl harness findings

Read what the security review of pull requests found, and say whether it was right.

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

* [chainctl harness](/platform/chainctl/chainctl-docs/chainctl_harness/)	 - Set what the security review of pull requests covers, and read what it found.
* [chainctl harness findings label](/platform/chainctl/chainctl-docs/chainctl_harness_findings_label/)	 - Say whether a security finding was right, or that a review missed a problem.
* [chainctl harness findings list](/platform/chainctl/chainctl-docs/chainctl_harness_findings_list/)	 - List what the security review found, newest first.
* [chainctl harness findings stats](/platform/chainctl/chainctl-docs/chainctl_harness_findings_stats/)	 - Count security findings by week, by a ruleset's version, or by rule.

