---
date: 2026-12-11T22:23:17Z
title: "chainctl libraries go upload"
slug: chainctl_libraries_go_upload
url: /platform/chainctl/chainctl-docs/chainctl_libraries_go_upload/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries go upload

Upload a Go module version from a source directory.

### Synopsis

Upload a Go module to Chainguard Libraries for Go.

The command packages the module at --source into a GOPROXY module zip
(the same layout 'go mod download' produces), validates it locally, and
uploads it to \<ecosystems-url>/go/\<module>/@v/\<version>.zip. The version
lands in your organization's own registry, which only your organization
can resolve, alongside the shared catalog. The registry derives the .mod
and .info files from the zip. The source directory must contain a go.mod
whose module directive matches --module-path; VCS metadata (.git and
friends), nested modules, and irregular files are excluded automatically.

Uploads are immutable: once a (module, version) exists it cannot be
replaced, so publish a new version instead. --version must be a canonical
semantic version such as v1.2.3, and its major version must agree with
the module path (a /v2 module publishes v2.x.y). Versions whose
prerelease is cgr, cgp or cgb, or starts with one of them followed by "."
(in any case, such as v1.2.3-cgr.1 or v1.2.3-CGP), are reserved for
Chainguard-remediated builds and are refused.

Authentication requires a token minted for the registry host that carries
the Go push capability (CAP_LIBRARIES_GO_CREATE) in exactly one
organization. The built-in "owner", "repository.publisher" and
"libraries.go.push" roles grant it; the role must be bound at the
organization itself, not at a sub-group or folder. The organization must
also be enrolled in the private uploads beta, and an owner must accept
the terms with 'chainctl repository accept-terms --parent \<org>'.
Credentials are resolved in this order:
  1. --token
  2. $CHAINCTL_AUTH_TOKEN, if its audience includes the registry host
  3. a token minted from the chainctl session for the registry host, as
     created by 'chainctl auth login --audience \<host>' (a browser login is
     opened when no usable session exists), scoped to one organization
     when the session can publish to one. A session token that holds
     roles in that organization only is sent as it is

The organization of a session token is --parent, a name or ID. Without
--parent it is the one organization where the session holds the push
capabilities; when it holds them in several, chainctl prompts for one, or
fails naming them when there is no terminal to prompt on. That holds even
when only one of them is entitled to Go libraries. A name, or the prompt,
looks the organization up through the Chainguard API. --parent cannot narrow a
supplied token, so it is refused with --token or a usable
$CHAINCTL_AUTH_TOKEN; mint one with
'chainctl auth token --audience \<host> --scope \<organization ID>'.

If a token was minted before the push capability was granted it still
carries the old capability set; refresh it with
'chainctl auth login --audience \<host>'. A token chainctl scoped to the
organization is cached until it nears expiry; clear it with
'chainctl auth logout --audience \<host>' and log in again.

Consumers resolve uploaded versions with GOPROXY=\<ecosystems-url>/go.
Versions published this way never appear in sum.golang.org, and the
registry serves no checksum database, so consumers must exclude the module
from checksum-database lookups with GONOSUMDB (for example
GONOSUMDB=example.com/team). Do not use GOPRIVATE: it also sets GONOPROXY,
so the go command skips GOPROXY and fetches the module from its VCS host
directly.

```
chainctl libraries go upload [flags]
```

### Examples

```
  # Publish v1.4.0 of a module from its checkout
  chainctl libraries go upload \
      --module-path example.com/team/lib \
      --version v1.4.0 \
      --source ./lib

  # Publish to one of several organizations the session can publish to
  chainctl libraries go upload --parent my-org \
      --module-path example.com/team/lib --version v1.4.0 --source ./lib

  # Build and validate the module zip without uploading
  chainctl libraries go upload --module-path example.com/team/lib --version v1.4.0 --source ./lib --dry-run

  # Publish to another environment's registry: the registry and the token
  # follow the issuer
  chainctl libraries go upload \
      --issuer https://issuer.chainops.dev \
      --module-path example.com/team/lib --version v1.4.0 --source ./lib
```

### Options

```
      --dry-run[=true|false]    Build and validate the module zip and report its size and go.sum hash without uploading.
      --ecosystems-url string   URL of the Chainguard Libraries registry. Defaults to the registry of the environment chainctl is configured for (https://libraries.cgr.dev in production); required when that is a dev or unrecognized environment. The /go registry path is appended automatically.
      --module-path string      Module path to publish (the go.mod module directive), e.g. example.com/team/lib. Required.
      --parent string           Organization (name or ID) to publish to. If unset, the organization is inferred when the chainctl session can publish to exactly one, and prompted for when it can publish to several. Cannot be combined with --token or a usable $CHAINCTL_AUTH_TOKEN.
      --source string           Directory containing the module source, including its go.mod. Required.
      --token string            Bearer token for the registry host. Overrides $CHAINCTL_AUTH_TOKEN and the chainctl session. Prefer passing it via the environment to keep it out of shell history.
      --version string          Canonical semantic version to publish, e.g. v1.4.0. Required.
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

* [chainctl libraries go](/platform/chainctl/chainctl-docs/chainctl_libraries_go/)	 - Go module registry commands.

