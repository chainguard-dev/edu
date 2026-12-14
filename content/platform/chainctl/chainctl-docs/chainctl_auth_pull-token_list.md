---
date: 2026-12-11T22:23:17Z
title: "chainctl auth pull-token list"
slug: chainctl_auth_pull-token_list
url: /platform/chainctl/chainctl-docs/chainctl_auth_pull-token_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl auth pull-token list

List all pull-tokens

```
chainctl auth pull-token list [--parent=PARENT] [--expired=true|false] [--repository={oci|apk|swift|javascript_athena|go_athena|php|python|java_athena|dotnet_athena|go|rust|rust_athena|python_athena|php_athena|swift_athena|java|javascript|dotnet|ruby|ruby_athena}] [flags]
```

### Examples

```
  # List all pull tokens.
  chainctl auth pull-token list
  
  # List all pull tokens associated with the Java library ecosystem.
  chainctl auth pull-token list --repository=java
  
  # List expired pull tokens.
  chainctl auth pull-token list --expired
  
  # List pull tokens associated to a particular organization.
  chainctl auth pull-token list --parent=my-org
  
  # List all expired APK pull tokens.
  chainctl auth pull-token list --repository=apk --expired
```

### Options

```
      --expired[=true|false]   If true return only expired pull tokens.
      --parent string          The IAM organization or folder with which the pull-token identity is associated.
      --repository string      The repository type to list pull tokens for. Must be one of: oci, apk, swift, javascript_athena, go_athena, php, python, java_athena, dotnet_athena, go, rust, rust_athena, python_athena, php_athena, swift_athena, java, javascript, dotnet, ruby, ruby_athena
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

* [chainctl auth pull-token](/platform/chainctl/chainctl-docs/chainctl_auth_pull-token/)	 - Create a pull token.

