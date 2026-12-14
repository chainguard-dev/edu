---
date: 2026-12-11T22:23:17Z
title: "chainctl images tags list"
slug: chainctl_images_tags_list
url: /platform/chainctl/chainctl-docs/chainctl_images_tags_list/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images tags list

List tags from repositories using --parent, --public, or --repo flags.

```
chainctl images tags list [--repo=REPO_NAME] [--public | --parent=PARENT_NAME|PARENT_ID] [--updated-within=DURATION] [--show-dates] [--show-epochs] [--show-referrers] [--show-vcs-snapshots] [--active-only] [--output=id|json|table]
```

### Options

```
      --active-only[=true|false]          Whether to only show active tags.
      --all[=true|false]                  Return all tags that match the digest of the specified image reference.
      --parent string                     The name or id of the parent location to list image repos. Defaults to the default.group config value (env: CHAINGUARD_DEFAULT_GROUP).
      --public[=true|false]               List repos from the public Chainguard registry.
      --recursive[=true|false]            Search repositories recursively through all descendants instead of just children
      --repo string                       Search for a specific repo by name.
      --show-dates[=true|false]           Whether to show date tags of the form latest-{date}.
      --show-epochs[=true|false]          Whether to show epoch tags of the form 1.2.3-r4.
      --show-referrers[=true|false]       Whether to show referrer tags of the form sha256-deadbeef.{sig,sbom,att}.
      --show-vcs-snapshots[=true|false]   Whether to show VCS snapshot tags of the form 1.2.3_git20260914.
      --updated-within duration           The duration within which an image must have been updated (0 disables the filter).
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

* [chainctl images tags](/platform/chainctl/chainctl-docs/chainctl_images_tags/)	 - Tags related commands for images.

