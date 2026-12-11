---
date: 2026-12-10T11:40:57Z
title: "chainctl uploads list"
slug: chainctl_uploads_list
url: /platform/chainctl/chainctl-docs/chainctl_uploads_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl uploads list

List uploads.

### Synopsis

List uploads visible to the caller.

Table output shows id, filename, status, file count, CGP count, and creation time.

JSON output (-o json) marshals the full ArgosDocument per upload, including the
bindings array. Each binding contains the archive-relative filename, its analysis
status, and the CGP IDs attributed to it. Callers with broad UIDP scope will
receive per-file manifest data for every upload returned. Use --limit to cap the
total number of results. Use -o id to retrieve only upload IDs, or "uploads describe \<id>" for single-upload
per-file detail.

```
chainctl uploads list [--parent ORG] [--status STATUS] [--limit N] [--output=id|json|table]
```

### Examples

```

# List all uploads in table form
chainctl uploads list

# Emit full JSON (includes per-file bindings for each upload)
chainctl uploads list -o json

# Return only upload IDs
chainctl uploads list -o id

# Filter to a specific org and status
chainctl uploads list --parent acme.com --status ready

```

### Options

```
      --limit int32     Maximum total results to return (0 = all results).
      --parent string   Restrict to descendants of this organization (name or UIDP).
      --since string    Return only uploads last updated at or after this RFC 3339 timestamp (e.g. 2006-01-02T15:04:05Z).
      --status string   Filter by status: failed|false_positive|pending|ready|unspecified (or the matching STATUS_* enum form).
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

