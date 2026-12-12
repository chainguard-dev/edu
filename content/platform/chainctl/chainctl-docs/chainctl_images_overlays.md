---
date: 2026-12-11T22:23:17Z
title: "chainctl images overlays"
slug: chainctl_images_overlays
url: /platform/chainctl/chainctl-docs/chainctl_images_overlays/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images overlays

Manage Custom Assembly overlays and the repos they are attached to.

### Synopsis

Manage tag-based Custom Assembly overlays.

An overlay is a reusable image customization (packages, environment
variables, annotations, accounts, and certificates) owned by an
organization. Attaching an overlay to a repo — or, with --all-repos, to
every repo under an organization or folder, including repos created
later — creates a binding that selects which tags the overlay applies
to:

- --all-tags: every tag.
- --tag-variant: a tag variant, such as dev.
- --exact-tag: specific tags.

When bindings of different kinds match the same tag, they layer in the
order ALL, then VARIANT, then EXACT, with later layers taking
precedence. All-repos bindings layer by scope depth — the organization
first, then each nested folder, deeper folders taking precedence — and
a repo's own bindings layer above every all-repos binding. Bindings of
the same kind may coexist in one scope only when their overlays do not
conflict.

The Guarded Entrypoint keys layer per key: fail_mode, command_override, and
truststore come from the most specific binding that sets them, and a binding
that leaves one unset uses a broader binding's value (an empty
command_override counts as set and cancels a broader one); guarded_entrypoint
is on when any matching binding sets it, but an overlay that sets fail_mode,
preflight, command_override, or truststore must still set guarded_entrypoint:
true itself; preflight checks from every matching binding are combined,
broader bindings first. A binding is rejected when it is created if its
overlay sets a different fail_mode, command_override, or truststore than a
binding it co-matches in the same layer: two --all-tags bindings, two
--tag-variant bindings for one variant, or two --exact-tag bindings sharing a
tag.

guarded_components turns the sync of a repo's memory-safe sibling on or
off for the whole repo, not for tags, so an overlay that sets it can be
attached only with --all-tags. The most specific setting
wins: the repo's own binding, then the deepest folder, then the
organization. So an overlay with enabled: false attached to one repo turns
the sync off for that repo when an organization-wide binding turns it on.
Two bindings in the same scope can't set different values.

Chainguard rebuilds the matching images after an overlay or binding
changes. These rebuilds run only for organizations enrolled in tag-based
Custom Assembly. Contact your Chainguard account team to enroll.

### Examples

```
  # Create an overlay that adds packages
  chainctl images overlays create my-overlay --parent my-org --package curl --package jq

  # Attach it to every tag of a repo
  chainctl images overlays attach --overlay my-overlay --repo python --parent my-org --all-tags

  # List overlays and their bindings
  chainctl images overlays list --parent my-org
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

* [chainctl images](/platform/chainctl/chainctl-docs/chainctl_images/)	 - Images related commands for the Chainguard platform.
* [chainctl images overlays attach](/platform/chainctl/chainctl-docs/chainctl_images_overlays_attach/)	 - Attach Custom Assembly overlays to a repo or to every repo in an organization.
* [chainctl images overlays create](/platform/chainctl/chainctl-docs/chainctl_images_overlays_create/)	 - Create a Custom Assembly overlay.
* [chainctl images overlays delete](/platform/chainctl/chainctl-docs/chainctl_images_overlays_delete/)	 - Delete a Custom Assembly overlay.
* [chainctl images overlays detach](/platform/chainctl/chainctl-docs/chainctl_images_overlays_detach/)	 - Detach a Custom Assembly overlay from a repo.
* [chainctl images overlays diff](/platform/chainctl/chainctl-docs/chainctl_images_overlays_diff/)	 - Show the configuration change between two revisions of a Custom Assembly overlay.
* [chainctl images overlays history](/platform/chainctl/chainctl-docs/chainctl_images_overlays_history/)	 - Show a Custom Assembly overlay's revisions.
* [chainctl images overlays list](/platform/chainctl/chainctl-docs/chainctl_images_overlays_list/)	 - List Custom Assembly overlays and their bindings.
* [chainctl images overlays rollback](/platform/chainctl/chainctl-docs/chainctl_images_overlays_rollback/)	 - Restore an earlier configuration of a Custom Assembly overlay.
* [chainctl images overlays update](/platform/chainctl/chainctl-docs/chainctl_images_overlays_update/)	 - Update a Custom Assembly overlay's name or configuration.
* [chainctl images overlays update-binding](/platform/chainctl/chainctl-docs/chainctl_images_overlays_update-binding/)	 - Change which tags a Custom Assembly overlay binding applies to.

