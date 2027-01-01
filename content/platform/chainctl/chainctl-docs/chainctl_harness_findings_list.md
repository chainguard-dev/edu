---
date: 2026-12-29T20:54:18Z
title: "chainctl harness findings list"
slug: chainctl_harness_findings_list
url: /platform/chainctl/chainctl-docs/chainctl_harness_findings_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl harness findings list

List what the security review found, newest first.

```
chainctl harness findings list [--parent ORG] [--repo OWNER/REPO] [--pull-request N] [--ruleset NAME] [--min-severity SEVERITY] [--outcome OUTCOME] [--merged] [--unmatched] [--unlabeled] [--days N] [--limit N] [flags]
```

### Examples

```

# High findings that merged anyway
chainctl harness findings list --min-severity high --merged

# What a ruleset in shadow finds that the one in force does not
chainctl harness findings list --outcome shadow --unmatched

# What the ruleset in force finds that one in shadow would no longer
chainctl harness findings list --outcome posted --unmatched
```

### Options

```
      --days int                 How many days back to look, up to 180. 0 is 30.
      --limit int                The most findings to list. (default 50)
      --merged[=true|false]      Only those a pull request merged with.
      --min-severity string      Only those this bad or worse: low, medium or high.
      --outcome string           Only those that were posted, off-diff, shadow or filtered. Without it, filtered ones are left out.
      --parent string            Organization (name or UIDP). Defaults to the default.group config value; with neither, prompts unless you belong to one organization.
      --pull-request int         Only this pull request's. Needs --repo.
      --repo string              Only this repository's, as owner/repo.
      --ruleset string           Only this ruleset's, as a policy names it.
      --unlabeled[=true|false]   Only those with no label.
      --unmatched[=true|false]   Only those another ruleset did not raise on the same commit.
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

