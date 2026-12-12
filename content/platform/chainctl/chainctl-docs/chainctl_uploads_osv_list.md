---
date: 2026-12-11T22:23:17Z
title: "chainctl uploads osv list"
slug: chainctl_uploads_osv_list
url: /platform/chainctl/chainctl-docs/chainctl_uploads_osv_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl uploads osv list

List all CGP vulnerabilities associated with an org's uploads.

```
chainctl uploads osv list --parent ORG [--since TIME] [--ecosystem ECOSYSTEM]... [--package NAME [--version VERSION]] [--patch-status fix-available|no-fix] [--page-token TOKEN] [--limit N]
```

### Examples

```

# List all CGP vulns for an org
chainctl uploads osv list --parent acme.com

# Only CGPs from documents updated in the last hour
chainctl uploads osv list --parent acme.com --since 2006-01-02T15:04:05Z

# Only CGPs affecting lodash 4.17.11 with no fixed version yet
chainctl uploads osv list --parent acme.com --ecosystem npm --package lodash --version 4.17.11 --patch-status no-fix

# Only CGPs affecting a PyPI or npm package
chainctl uploads osv list --parent acme.com --ecosystem PyPI --ecosystem npm

```

### Options

```
      --ecosystem strings     OSV ecosystem, e.g. PyPI, npm, Wolfi. Repeat to match any of several.
      --limit int32           Maximum results to return (0 = server default).
      --package string        Package name within the ecosystem.
      --page-token string     Opaque pagination cursor from a previous response.
      --parent string         Organization (name or UIDP) to scope the query to (required).
      --patch-status string   Filter CGPs by whether a fixed version exists: fix-available|no-fix.
      --since string          Return only CGPs from documents last updated at or after this RFC 3339 timestamp.
      --version string        Version to match (requires --package).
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

* [chainctl uploads osv](/platform/chainctl/chainctl-docs/chainctl_uploads_osv/)	 - Query the Private OSV corpus (Argos members).

