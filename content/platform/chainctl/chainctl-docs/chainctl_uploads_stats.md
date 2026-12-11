---
date: 2026-12-10T11:40:57Z
title: "chainctl uploads stats"
slug: chainctl_uploads_stats
url: /platform/chainctl/chainctl-docs/chainctl_uploads_stats/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl uploads stats

Show aggregate submission, finding, and CGP statistics.

```
chainctl uploads stats [--output=json|table]
```

### Examples

```

# Show stats for all uploads
chainctl uploads stats

# Show stats scoped to a specific organization
chainctl uploads stats --parent acme.com

# Only include uploads created on or after a date
chainctl uploads stats --since 2024-01-01

# Show stats for analyzed findings only
chainctl uploads stats --finding-status analyzed

# Show stats for ready submissions only
chainctl uploads stats --submission-status ready

# Show stats for CGPs with a patch fix available
chainctl uploads stats --patch-status fix-available

# Emit stats as JSON
chainctl uploads stats -o json

```

### Options

```
      --finding-status string      Filter by finding status: pending|analyzed|failed|unspecified.
      --parent string              Restrict to descendants of this organization (name or UIDP).
      --patch-status string        Filter CGP stats by whether a fixed version exists: fix-available|no-fix.
      --since string               Only include uploads created at or after this date (YYYY-MM-DD or RFC3339).
      --submission-status string   Filter by submission status: pending|ready|failed|false_positive.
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

* [chainctl uploads](/platform/chainctl/chainctl-docs/chainctl_uploads/)	 - Athena: client-side-encrypted file uploads and their analysis results.

