---
date: 2026-12-29T20:54:18Z
title: "chainctl harness findings label"
slug: chainctl_harness_findings_label
url: /platform/chainctl/chainctl-docs/chainctl_harness_findings_label/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl harness findings label

Say whether a security finding was right, or that a review missed a problem.

### Synopsis

Record your judgment of a finding, or of a whole review. TARGET is a finding's ID
from "chainctl harness findings list" or, for missed and none-missed,
owner/repo#N. VERDICT is one of:

  true-positive   the review was right to raise the finding
  false-positive  the review should not have raised it
  missed          the review missed a problem
  none-missed     you checked the change, and the review missed nothing

false-positive needs a --reason. missed needs --path, --line, --severity and a
--reason. The latest label stands. A label changes nothing on the pull request.

You need a linked GitHub account ("chainctl develop github login"), and can't
label a review of your own pull request.

```
chainctl harness findings label TARGET VERDICT [--parent ORG] [--reason TEXT] [--path PATH --line N --severity high|medium|low] [flags]
```

### Options

```
      --line int32        The line a missed problem is on, in the change's version of the file.
      --parent string     Organization (name or UIDP). Defaults to the default.group config value; with neither, prompts unless you belong to one organization.
      --path string       The file a missed problem is in, from the root of the repository.
      --reason string     Why, in a sentence or two.
      --severity string   How bad a missed problem is: high, medium or low.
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

* [chainctl harness findings](/platform/chainctl/chainctl-docs/chainctl_harness_findings/)	 - Read what the security review of pull requests found, and say whether it was right.

