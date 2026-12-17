---
date: 2026-12-16T11:16:07Z
title: "chainctl libraries storage list"
slug: chainctl_libraries_storage_list
url: /platform/chainctl/chainctl-docs/chainctl_libraries_storage_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries storage list

List the packages your organization uploaded in one ecosystem.

### Synopsis

List the packages your organization uploaded to Chainguard Libraries in one
ecosystem, with the number of live versions of each. A package whose versions
are all deleted is not listed. Chainguard-built and mirrored upstream
artifacts are not listed.

ECOSYSTEM is one of go, java, python, javascript or dotnet. Each name is
printed in the form "libraries storage delete" takes it: the server's normal
form, so a Python or NuGet name can differ in case or punctuation from how it
was pushed.

Listing needs the ecosystem's list capability, for example
libraries.python.list, bound at the organization itself. The built-in pull
and owner roles hold it.

For storage usage per ecosystem, use "chainctl libraries storage usage".

```
chainctl libraries storage list --ecosystem ECOSYSTEM [--parent ORG] [--output=json|table] [flags]
```

### Examples

```
  # List the Python packages example.com uploaded
  chainctl libraries storage list --ecosystem=python --parent=example.com
  
  # List the npm packages as JSON
  chainctl libraries storage list --ecosystem=javascript --parent=example.com -o json
```

### Options

```
      --ecosystem string   The ecosystem to list: go, java, python, javascript or dotnet.
      --parent string      Name or UIDP of the organization whose uploaded packages to list.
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

* [chainctl libraries storage](/platform/chainctl/chainctl-docs/chainctl_libraries_storage/)	 - List, show and delete your organization's uploads in Libraries.

