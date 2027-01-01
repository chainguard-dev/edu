---
date: 2026-12-29T20:54:18Z
title: "chainctl libraries repos upstreams enable"
slug: chainctl_libraries_repos_upstreams_enable
url: /platform/chainctl/chainctl-docs/chainctl_libraries_repos_upstreams_enable/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries repos upstreams enable

Enable upstream registries of a Libraries repository.

### Synopsis

Enable one or more upstream registries in a repository's list for an
ecosystem, so the repository tries each in its place in the order. The change
takes effect within about a minute.

The upstream registries are enabled one at a time, in the order given. If one
fails, the command stops, and the ones before it stay enabled.

```
chainctl libraries repos upstreams enable NAME... --parent ORG/REPO --ecosystem ECOSYSTEM [flags]
```

### Examples

```
  # Enable npmjs for the repository prod in example.com
  chainctl libraries repos upstreams enable npmjs --parent=example.com/prod --ecosystem=javascript
  
  # Enable proxy-golang for the repository prod in example.com
  chainctl libraries repos upstreams enable proxy-golang --parent=example.com/prod --ecosystem=go
  
  # Enable nuget for the repository prod in example.com
  chainctl libraries repos upstreams enable nuget --parent=example.com/prod --ecosystem=dotnet
  
  # Enable pypi for the repository prod in example.com
  chainctl libraries repos upstreams enable pypi --parent=example.com/prod --ecosystem=python
  
  # Enable several Java upstream registries for the repository prod in example.com
  chainctl libraries repos upstreams enable confluent jboss-releases --parent=example.com/prod --ecosystem=java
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

