---
date: 2026-12-11T22:23:17Z
title: "chainctl policy decision list"
slug: chainctl_policy_decision_list
url: /platform/chainctl/chainctl-docs/chainctl_policy_decision_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy decision list

List policy decisions.

### Synopsis

List recorded policy decisions to see which artifacts (container
images as \<repo>@\<digest>, or library package PURLs) a policy allowed
or blocked at pull time. Older container decisions show only the
digest.

Each decision shows the repository, the artifact ID, the resource type,
the policy that evaluated it, the mode, the outcome, when it was pulled,
and roughly how many times it was pulled that day.

Decisions are scoped to one organization: pass --parent, or omit it to
use your configured default group, or (with no default configured) the
single organization you can access — you are prompted when several are
available. Within that scope, filter by --repo for a single repository,
by --policy for a single policy, by --resource-type for one resource
type, by --mode or --result for a subset of outcomes, and by --since for
a time window. --artifact-id takes a PURL the way a blocklist entry does:
pkg:pypi/requests@2.32.3 selects that version, and pkg:pypi/requests every
version of requests. Any other value matches any part of an artifact ID,
ignoring case, so --artifact-id=requests also matches
pkg:pypi/requests-oauthlib.

Decisions are listed most recent first. By default the 20 most recent
are shown; use --limit (1-100) to change how many are returned.

For a multi-arch image the ARTIFACT ID column may show the index digest
or a per-platform child digest. An override on the index digest also
covers the platform images the index lists, so it unblocks a pull by tag
on any of them, within the limit "chainctl policy override create
--help" describes; override a child digest to waive one platform alone.
The table view shortens the digest in a container artifact ID but leaves
package PURLs whole; -o json returns the full value.

Use --show-decision-details to print each decision as an expanded
block, grouped by artifact. Every verdict is rendered, so a full digest
passed to --artifact-id shows the full decision picture for one artifact.

Use --show-artifact-ids to print the unique full artifact IDs from the
result set, one per line.

With -o json the output is an object with an "items" array (one entry
per decision) and a string "totalCount"; read .items[] rather than
treating the output as a top-level array. Each item's "pullCount" is a
string too, and is absent when the pulls were not counted.

```
chainctl policy decision list [--parent ORG] [--repo REPO] [--artifact-id ARTIFACT] [--policy POLICY] [--resource-type TYPE] [--mode MODE] [--result RESULT] [--since Nd] [--limit N] [--show-decision-details] [--show-artifact-ids] [--output=json|table] [flags]
```

### Examples

```
  # List decisions for your default (or only) organization
  chainctl policy decision list
  
  # List decisions for a specific organization
  chainctl policy decision list --parent=engineering
  
  # List what the cooldown policy would have blocked in the last day
  chainctl policy decision list --parent=engineering --policy=cooldown --result=BLOCKED --since=1d
  
  # List only the decisions for Python packages
  chainctl policy decision list --parent=engineering --resource-type=Python
  
  # List all decisions recorded for a single repository
  chainctl policy decision list --parent=engineering --repo=nginx
  
  # Show the 50 most recent decisions
  chainctl policy decision list --parent=engineering --limit=50
  
  # Print each decision as an expanded block with per-policy reasons
  chainctl policy decision list --show-decision-details
  
  # List the unique full artifact IDs from the result set
  chainctl policy decision list --show-artifact-ids
  
  # List decisions for every version of a package
  chainctl policy decision list --artifact-id=pkg:pypi/requests
  
  # Show every policy's verdict and reasons for a single artifact
  chainctl policy decision list --artifact-id=sha256:<full-digest> --show-decision-details
  
  # List decisions as JSON for scripting; the payload is an object, so read .items[]
  chainctl policy decision list --parent=engineering -o json | jq '.items[]'
  
  # List pull counts as numbers, skipping decisions with no count
  chainctl policy decision list -o json | jq '.items[] | select(.pullCount) | .pullCount |= tonumber'
```

### Options

```
      --artifact-id string                   Only show decisions for this artifact, ignoring case. A PURL with a version (pkg:npm/left-pad@1.3.0) selects that version, and a PURL without one (pkg:npm/left-pad) selects every version of the package, as in a blocklist. Any other text matches any part of an artifact ID, such as part of an image digest (sha256:abc12).
      --limit int                            Maximum number of decisions to return, most recent first (1-100). (default 20)
      --mode string                          Only show decisions evaluated in this mode (ENFORCE or DRY_RUN; the POLICY_MODE_ prefixed value from -o json is also accepted).
      --parent string                        The name or id of the organization to list decisions for.
      --policy string                        Only show decisions for this policy (name or UIDP).
      --repo string                          Only show decisions for this repository.
      --resource-type string                 Only show decisions for this resource type (shorthand: Repo, Python, Java, Javascript; or a full type). Also picks which policy a --policy name refers to.
      --result string                        Only show decisions with this outcome (ALLOWED, BLOCKED, or ERROR; DENIED and the RESULT_ prefixed value from -o json are also accepted).
      --show-artifact-ids[=true|false]       Print the unique full artifact IDs from the result set, one per line.
      --show-decision-details[=true|false]   Print each decision as an expanded block that lists every reason line-by-line.
      --since string                         Only show decisions pulled within a window given as a positive whole number of days followed by d, e.g. 7d.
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

* [chainctl policy decision](/platform/chainctl/chainctl-docs/chainctl_policy_decision/)	 - Inspect policy decisions.

