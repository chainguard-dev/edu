---
date: 2026-12-29T20:54:18Z
title: "chainctl harness findings stats"
slug: chainctl_harness_findings_stats
url: /platform/chainctl/chainctl-docs/chainctl_harness_findings_stats/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl harness findings stats

Count security findings by week, by a ruleset's version, or by rule.

### Synopsis

Count the security review's findings, what merged with them, and what labels say
of them. RIGHT and WRONG are labels, not a sample: a few of them say little about
a ruleset.

```
chainctl harness findings stats [--parent ORG] [--by week|version|rule] [--repo OWNER/REPO] [--days N] [flags]
```

### Options

```
      --by string       What each row is about: week, version or rule. (default "week")
      --days int        How many days back to look, up to 180. 0 is 90.
      --parent string   Organization (name or UIDP). Defaults to the default.group config value; with neither, prompts unless you belong to one organization.
      --repo string     Only this repository's, as owner/repo.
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

