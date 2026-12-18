---
date: 2026-12-17T23:35:15Z
title: "chainctl images shields disable"
slug: chainctl_images_shields_disable
url: /platform/chainctl/chainctl-docs/chainctl_images_shields_disable/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images shields disable

Stop new Java exploit shields for an organization.

### Synopsis

Stop new Java exploit shields for an organization: the opposite of init.

It deletes \<org>/shields/java/catalog, the organization's copy of the shield
catalog, and marks \<org>/shields/java so that Chainguard does not make a new
copy, even when the organization holds shield-fetch. No new shield is created
for the organization after that.

The shields the organization already has stay, and are kept current. Pass
--purge to delete them too, with their contents: every repo under
\<org>/shields/java that syncs a published shield. Repos you put there that
sync anything else are never deleted.

A catalog copy the organization made in another folder keeps shields on
beside it. disable names any such copy and leaves it; delete it to stop them.

It asks before deleting anything. Pass --yes to skip the question.

Run init again to turn shields back on. An owner who cannot delete repos, as
in a Starter organization, cannot turn shields off yet; ask Chainguard.

```
chainctl images shields disable [--parent=ORG] [--purge] [--yes]
```

### Options

```
      --parent string        The name or ID of the organization. Defaults to the default.group config value (env: CHAINGUARD_DEFAULT_GROUP).
      --purge[=true|false]   Also delete the shields the organization has, with their contents.
  -y, --yes[=true|false]     Do not ask before deleting.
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

* [chainctl images shields](/platform/chainctl/chainctl-docs/chainctl_images_shields/)	 - Java exploit shields: small Java agents that block one known vulnerability until the patched image is deployed.

