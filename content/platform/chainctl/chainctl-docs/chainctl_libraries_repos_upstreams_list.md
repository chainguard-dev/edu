---
date: 2026-12-18T12:03:24Z
title: "chainctl libraries repos upstreams list"
slug: chainctl_libraries_repos_upstreams_list
url: /platform/chainctl/chainctl-docs/chainctl_libraries_repos_upstreams_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries repos upstreams list

List the upstream registries of a Libraries repository.

### Synopsis

List a repository's upstream registries for an ecosystem in the order they are tried, and whether upstream fallback is on. The default repository's list is read-only.

```
chainctl libraries repos upstreams list --parent ORG/REPO --ecosystem ECOSYSTEM [--output=json|table] [flags]
```

### Examples

```
  # List the Java upstream registries of the default repository of example.com
  chainctl libraries repos upstreams list --parent=example.com --ecosystem=java
  
  # List the npm upstream registries of the repository prod in example.com
  chainctl libraries repos upstreams list --parent=example.com/prod --ecosystem=javascript
  
  # List the Go upstream registries of the repository prod in example.com
  chainctl libraries repos upstreams list --parent=example.com/prod --ecosystem=go
  
  # List the Java upstream registries of the repository prod in example.com
  chainctl libraries repos upstreams list --parent=example.com/prod --ecosystem=java
  
  # List the .NET upstream registries of the repository prod in example.com
  chainctl libraries repos upstreams list --parent=example.com/prod --ecosystem=dotnet
  
  # List the Python upstream registries of the repository prod in example.com
  chainctl libraries repos upstreams list --parent=example.com/prod --ecosystem=python
```

### Options

```
      --ecosystem string   The ecosystem of the upstream list (dotnet, go, java, javascript, python).
      --parent string      The repository, as ORG/REPO: the name or UIDP of the organization, then the repository name.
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

* [chainctl libraries repos upstreams](/platform/chainctl/chainctl-docs/chainctl_libraries_repos_upstreams/)	 - Manage the upstream registries of a Libraries repository.

