---
date: 2026-12-10T11:40:57Z
title: "chainctl develop sync"
slug: chainctl_develop_sync
url: /platform/chainctl/chainctl-docs/chainctl_develop_sync/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl develop sync

Send local changes to a development session.

### Synopsis

Send a session the local edits and commits made since this machine last synced it, so its workspace matches the directory it was opened on.

Without an argument the session is the current directory's, as "chainctl develop" finds it; a session name, short id, or directory names another. The directory goes as a delta over the commit the session was started on, the way the first attach sends it: commits, and tracked and untracked files that are not ignored. Ignored files in the session, such as build output, are kept. When the session already has the directory's state, nothing is sent.

Work done inside the session is never replaced silently. When the session's workspace has commits or file changes this machine did not send, or this machine has no record of syncing the session, sync refuses: commit and push the session's work and pull it here first, or pass --force to replace it with this directory's state.

A Git repository nested in the directory is read with its own hooks, filters and remotes turned off, which needs git 2.45 or later. When sync cannot check a nested repository for changes (an older git, or a path git quotes), it refuses without --force.

A session whose directory was sent whole, with no history or no GitHub origin, has no commit to send changes over, and sync refuses it.

```
chainctl develop sync [SESSION|DIR] [--force]
```

### Examples

```
  # Send the current directory's changes to its session
  chainctl develop sync

  # Replace changes made in the session with this directory's state
  chainctl develop sync mono/quiet-harbor --force
```

### Options

```
      --force[=true|false]   Replace changes made in the session with this directory's state.
```

### Options inherited from parent commands

```
      --api string                     The url of the Chainguard platform API. (default "https://console-api.enforce.dev")
      --audience string                The Chainguard token audience to request. (default "https://console-api.enforce.dev")
      --config string                  A specific chainctl config file. Uses CHAINCTL_CONFIG environment variable if a file is not passed explicitly.
      --console string                 The url of the Chainguard platform Console. (default "https://console.chainguard.dev")
      --force-color[=true|false]       Force color output even when stdout is not a TTY.
  -h, --help[=true|false]              Help for chainctl
      --issuer string                  The url of the Chainguard STS endpoint. (default "https://issuer.enforce.dev")
      --log-level string               Set the log level (debug, info) (default "ERROR")
      --non-interactive[=true|false]   Disable prompts; fail if a session or group choice is ambiguous.
  -o, --output string                  Output format. One of: [csv, env, go-template, id, json, markdown, none, table, terse, tree, wide]
      --parent string                  Organization or folder name/ID (defaults to $CHAINCTL_SANDBOX_GROUP, then default.group).
  -v, --v int                          Set the log verbosity level.
```

### SEE ALSO

* [chainctl develop](/platform/chainctl/chainctl-docs/chainctl_develop/)	 - Open or resume a cloud development session.

