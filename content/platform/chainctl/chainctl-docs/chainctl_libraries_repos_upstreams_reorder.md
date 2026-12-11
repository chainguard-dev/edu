---
date: 2026-12-10T11:40:57Z
title: "chainctl libraries repos upstreams reorder"
slug: chainctl_libraries_repos_upstreams_reorder
url: /platform/chainctl/chainctl-docs/chainctl_libraries_repos_upstreams_reorder/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries repos upstreams reorder

Set the order of the upstream registries of a Libraries repository.

### Synopsis

Set the order in which a repository tries its upstream registries for an
ecosystem. List every upstream registry in the ecosystem's list once, first
tried first.

```
chainctl libraries repos upstreams reorder NAME... --parent ORG/REPO --ecosystem ECOSYSTEM [--output=json|table] [flags]
```

### Examples

```
  # Set the order of the JavaScript upstream registries of the repository prod.
  # JavaScript has one upstream registry, npmjs, so this keeps its order.
  chainctl libraries repos upstreams reorder npmjs --parent=example.com/prod --ecosystem=javascript
  
  # Set the order of the Go upstream registries of the repository prod.
  # Go has one upstream registry, proxy-golang, so this keeps its order.
  chainctl libraries repos upstreams reorder proxy-golang --parent=example.com/prod --ecosystem=go
  
  # Try google-maven before maven-central for Java packages of the repository prod
  chainctl libraries repos upstreams reorder google-maven maven-central gradle-plugins \
  confluent jboss-releases --parent=example.com/prod --ecosystem=java
  
  # Set the order of the .NET upstream registries of the repository prod.
  # .NET has one upstream registry, nuget, so this keeps its order.
  chainctl libraries repos upstreams reorder nuget --parent=example.com/prod --ecosystem=dotnet
  
  # Set the order of the Python upstream registries of the repository prod.
  # Python has one upstream registry, pypi, so this keeps its order.
  chainctl libraries repos upstreams reorder pypi --parent=example.com/prod --ecosystem=python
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

