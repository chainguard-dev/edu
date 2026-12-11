---
date: 2026-12-10T11:40:57Z
title: "chainctl uploads osv"
slug: chainctl_uploads_osv
url: /platform/chainctl/chainctl-docs/chainctl_uploads_osv/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl uploads osv

Query the Private OSV corpus (Argos members).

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
* [chainctl uploads osv dump](/platform/chainctl/chainctl-docs/chainctl_uploads_osv_dump/)	 - Download the OSV corpus archive.
* [chainctl uploads osv get](/platform/chainctl/chainctl-docs/chainctl_uploads_osv_get/)	 - Fetch a single OSV record by CGP ID.
* [chainctl uploads osv list](/platform/chainctl/chainctl-docs/chainctl_uploads_osv_list/)	 - List all CGP vulnerabilities associated with an org's uploads.
* [chainctl uploads osv query](/platform/chainctl/chainctl-docs/chainctl_uploads_osv_query/)	 - Query OSV records affecting a package.
* [chainctl uploads osv querybatch](/platform/chainctl/chainctl-docs/chainctl_uploads_osv_querybatch/)	 - Run a batch of OSV queries from a JSON file.

