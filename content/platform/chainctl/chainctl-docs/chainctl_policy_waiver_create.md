---
date: 2026-12-29T20:54:18Z
title: "chainctl policy waiver create"
slug: chainctl_policy_waiver_create
url: /platform/chainctl/chainctl-docs/chainctl_policy_waiver_create/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy waiver create

Request a policy waiver.

### Synopsis

Ask an approver to let one artifact through the policies that deny it.

--artifact-id names one version. For an image, it is the digest the
registry denied: sha256: followed by 64 lowercase hex characters,
\<repo>@\<digest>, or \<repo>:\<tag>@\<digest>, of which only the digest is
kept. For a library package, it is a PURL with a version, such as
pkg:npm/left-pad@1.3.0. A tag without a digest, or a PURL without a
version, is refused.

--policy names a policy that denies the artifact, and can be repeated. An
image can leave it out: the server fills in the policies that denied the
image in enforced mode in the last 7 days. A library package must name its
policies.

Once approved, the overrides apply across the whole organization, not
only in the repository where the image was denied.

--category and --reason are required. In an interactive terminal, create
asks for whichever is missing; elsewhere, such as in CI, it fails and names
them. --duration says how long the overrides should last once approved, in
whole days (7d) or as a duration in whole seconds (36h), at most 90 days,
and defaults to 7 days.

An organization has at most one open waiver for an artifact, and you can
have at most 20 pending waivers in an organization.

```
chainctl policy waiver create --artifact-id ARTIFACT [--policy POLICY]... [--category CATEGORY] [--reason REASON] [--parent ORG] [--output=json|table] [flags]
```

### Examples

```
  # Request a waiver for the image digest a pull was denied for
  chainctl policy waiver create --parent=engineering \
  --artifact-id=sha256:<64-hex-digest> \
  --category=false-positive --reason="scanner misreads the base layer" --ticket=CHG-1234
  
  # Name the policy, and ask for 30 days
  chainctl policy waiver create --parent=engineering \
  --artifact-id=sha256:<64-hex-digest> --policy=no-eol --duration=30d \
  --category=accepted-risk --reason="EOL base, migration planned for Q1"
  
  # Request a waiver for one npm package version
  chainctl policy waiver create --parent=engineering \
  --artifact-id=pkg:npm/left-pad@1.3.0 --policy=cooldown \
  --category=emergency-fix --reason="the hotfix needs this release"
```

### Options

```
      --artifact-id string   The artifact to let through, naming one version: the image digest the registry denied (sha256:<64 hex>, <repo>@<digest> or <repo>:<tag>@<digest>), or a version-pinned PURL such as pkg:npm/left-pad@1.3.0.
      --category string      Why you need the waiver: false-positive, compensating-control, emergency-fix, accepted-risk or other. Prompted for when omitted in an interactive terminal.
      --duration string      How long the overrides should last once approved, in whole days (7d) or as a duration in whole seconds (36h), at most 90d. Defaults to 7 days.
      --parent string        The name or id of the organization to file the waiver in. Defaults to the default.group config value (env: CHAINGUARD_DEFAULT_GROUP).
      --policy strings       The name or UIDP of a policy that denies the artifact. Repeatable. Optional for an image, whose policies the server fills in from its recent denials; required for a library package.
      --reason string        Your justification for the waiver. Prompted for when omitted in an interactive terminal.
      --ticket string        An optional reference to your ticket, such as CHG-1234.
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

* [chainctl policy waiver](/platform/chainctl/chainctl-docs/chainctl_policy_waiver/)	 - Request policy waivers, follow them, and decide them.

