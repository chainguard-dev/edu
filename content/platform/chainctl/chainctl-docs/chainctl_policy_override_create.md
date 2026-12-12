---
date: 2026-12-11T22:23:17Z
title: "chainctl policy override create"
slug: chainctl_policy_override_create
url: /platform/chainctl/chainctl-docs/chainctl_policy_override_create/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy override create

Create a policy override.

### Synopsis

Create an override that waives a policy for one specific artifact.

The override flips the policy's result to ALLOWED for the artifact
identified by --artifact-id, under the policy named by --policy. Which
form the artifact takes follows from the policy's resource type: an image
digest for a Repo policy, written as sha256: followed by exactly 64
lowercase hex characters, or a PURL for a library policy, such as
pkg:npm/left-pad@1.3.0. An image policy also accepts \<repo>@\<digest>, the
form a policy decision's artifact ID takes, and the override stores only
the digest. A malformed value is rejected locally before any
API call, as is a digest aimed at a library policy or a PURL aimed at an
image policy. A --reason is required to record why the waiver was
granted.

An override names exactly one artifact. A multi-arch pull by tag is
checked on the index digest, then on the per-platform child digest the
client picks. An override on the index digest also covers every
manifest the index lists, one level down: its platform images, and any
attestation manifests its builder added. So it unblocks a pull by tag on
any platform. To waive one platform alone, override the child digest that
"chainctl policy check" reports; an override on a child digest does not
cover its index or the other platforms. Index coverage applies while no
more than 1000 overrides are in effect for the repository, counting
those on its folders and organization; past that, override each
platform's child digest too. A library override matches either one
exact version, when the PURL carries one, or every version of the
package, when it does not.

Because a policy is identified by its name and resource type together,
the same name can exist for images and for each library ecosystem. Pass
--resource-type to say which one you mean.

Set how long the override lasts with --duration, in whole days (7d) or as
a duration (36h) of at least a minute. Without --duration the override
never expires; --permanent asks for that explicitly. An override stops
applying as soon as it expires, and pulls are checked as if it did not
exist. It is kept rather than deleted:
"chainctl policy override list --include-expired" shows it.

Creating an override requires the policies.override.create capability,
a separate capability typically held by organization owners.

```
chainctl policy override create --policy POLICY --artifact-id ARTIFACT --reason REASON [--parent ORG] [--output=json|table] [flags]
```

### Examples

```
  # Waive the no-eol policy for a specific image digest
  chainctl policy override create --policy=no-eol --parent=engineering \
  --artifact-id=sha256:<64-hex-digest> --reason="approved exception, ticket OPS-42"
  
  # Waive it for one week, until the fixed release ships
  chainctl policy override create --policy=no-eol --parent=engineering \
  --artifact-id=sha256:<64-hex-digest> --reason="awaiting fixed release, OPS-42" \
  --duration=7d
  
  # Waive it using the artifact ID copied from a policy decision
  chainctl policy override create --policy=no-eol --parent=engineering \
  --artifact-id=<repo>@sha256:<64-hex-digest> --reason="approved exception, ticket OPS-42"
  
  # Waive the cooldown gate for one npm package version
  chainctl policy override create --policy=cooldown --resource-type=Javascript \
  --parent=engineering --artifact-id=pkg:npm/left-pad@1.3.0 \
  --reason="hotfix dependency, approved by SEC, OPS-42"
  
  # Waive the malware gate for one PyPI package version
  chainctl policy override create --policy=malware --resource-type=Python \
  --parent=engineering --artifact-id=pkg:pypi/acme-telemetry@1.4.2 \
  --reason="scanner false positive confirmed by SEC, OPS-42"
```

### Options

```
      --artifact-id string       The artifact to waive: an image digest for a Repo policy, as sha256: followed by exactly 64 lowercase hex characters, or a PURL for a library policy, e.g. pkg:npm/left-pad@1.3.0. For a multi-arch image, an override on the index digest also covers the platform images it lists, within the limit this command's help describes; to waive one platform alone, use the per-platform child digest that "chainctl policy check" reports.
      --duration string          How long the override lasts, in whole days (7d) or as a duration (36h), at least a minute. It stops applying as soon as it expires. Without --duration, the override never expires.
      --parent string            The name or id of the organization to scope the override to.
      --permanent[=true|false]   Create an override that never expires.
      --policy string            The name or UIDP of the policy to override.
      --reason string            The justification for the override.
      --resource-type string     Resource type used to disambiguate a policy referenced by name (shorthand: Repo, Python, Java, Javascript; or a full type). Ignored when the policy is given by UIDP.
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

* [chainctl policy override](/platform/chainctl/chainctl-docs/chainctl_policy_override/)	 - Manage policy overrides.

