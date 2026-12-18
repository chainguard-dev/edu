---
date: 2026-12-17T23:35:15Z
title: "chainctl libraries storage"
slug: chainctl_libraries_storage
url: /platform/chainctl/chainctl-docs/chainctl_libraries_storage/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries storage

List, show and delete your organization's uploads in Libraries.

### Synopsis

List the packages your organization uploaded to Libraries and their
versions, show how much storage its uploads use per ecosystem, and delete a
version it uploaded.

Only artifacts your organization uploaded count, and only they can be deleted;
Chainguard-built and mirrored upstream artifacts cannot. Go reports usage
everywhere. Java, Python, JavaScript and .NET report it where the service
reads them, and otherwise "usage" fails with FAILED_PRECONDITION.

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

* [chainctl libraries](/platform/chainctl/chainctl-docs/chainctl_libraries/)	 - Ecosystem library related commands.
* [chainctl libraries storage delete](/platform/chainctl/chainctl-docs/chainctl_libraries_storage_delete/)	 - Delete a version your organization uploaded to Libraries.
* [chainctl libraries storage list](/platform/chainctl/chainctl-docs/chainctl_libraries_storage_list/)	 - List the packages your organization uploaded in one ecosystem.
* [chainctl libraries storage usage](/platform/chainctl/chainctl-docs/chainctl_libraries_storage_usage/)	 - Show storage usage per ecosystem.
* [chainctl libraries storage versions](/platform/chainctl/chainctl-docs/chainctl_libraries_storage_versions/)	 - List the versions of a package your organization uploaded.

