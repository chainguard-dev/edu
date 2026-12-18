---
date: 2026-12-17T23:35:15Z
title: "chainctl policy override delete"
slug: chainctl_policy_override_delete
url: /platform/chainctl/chainctl-docs/chainctl_policy_override_delete/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl policy override delete

Delete a policy override.

### Synopsis

Delete a policy override to revoke a waiver.

Deletion happens immediately and is not confirmed: there is no prompt
and no --force flag, so the override stops applying as soon as you run
the command. Once revoked, the targeted artifact is again subject to the
policy's result.

Pass the override's full ID (a UIDP) as the positional argument; it is
globally unique, so no --parent is needed. Use
"chainctl policy override list" to find it.

A --reason is optional, and records why the waiver was revoked. It can
be at most 1024 bytes; the API refuses a longer one. The revoked
override keeps the reason, along with who revoked it and when:
"chainctl policy override list --include-revoked" shows them. An older
API that does not record revoke reasons still revokes the override, but
drops the reason without an error.

```
chainctl policy override delete OVERRIDE_ID [--reason REASON] [flags]
```

### Examples

```
  # Delete an override by ID
  chainctl policy override delete <override-id>
  
  # Delete an override and record why it was revoked
  chainctl policy override delete <override-id> \
  --reason="fixed release shipped, ticket OPS-42"
```

### Options

```
      --reason string   Why the override is revoked, at most 1024 bytes. Optional. The revoked override keeps it, along with who revoked it and when. An older API that does not record revoke reasons still revokes the override, but drops the reason without an error.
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

