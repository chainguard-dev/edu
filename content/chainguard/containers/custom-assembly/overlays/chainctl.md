---
title: "Manage Custom Assembly Overlays with chainctl"
linktitle: "Manage overlays with chainctl"
type: "article"
description: "How to use chainctl to create overlays and bind them to specific tags of a repository, or to every repository in an organization or folder."
date: 2026-09-28T16:33:22+00:00
lastmod: 2026-12-10T21:32:02+00:00
draft: false
tags: ["Chainguard Containers", "Procedural", "Custom Assembly", "chainctl"]
images: []
aliases: ["/chainguard/containers/custom-assembly/tag-based-custom-assembly-chainctl/", "/chainguard/containers/custom-assembly/tag-based-custom-assembly/chainctl/"]
menu:
  docs:
    parent: "custom-assembly-overlays"
weight: 10
toc: true
---

{{< beta feature="Custom Assembly Overlays" >}}

This guide shows how to use `chainctl` to apply Custom Assembly customizations to some of a repository's tags, or to every repository in your organization or a folder. You create an overlay that holds the customizations, then bind it with a tag selector.

For an explanation of overlays, bindings, and tag selectors, refer to [Overview of Custom Assembly Overlays](/chainguard/containers/custom-assembly/overlays/overview/).

## Prerequisites

Before you start, you need the following:

* [`chainctl`](/platform/chainctl-usage/how-to-install-chainctl/) version 0.2.389 or later. Run `chainctl update` to update it.
* A role with the `registry.overlays.edit` capability, such as the built-in `editor` or `owner` role.
* A repository in your organization with no standard Custom Assembly customization. A repository can't use both. To move a repository from standard Custom Assembly, contact your Chainguard account team.

The examples in this guide use the following environment variables. Set them to match your organization and repository:

```shell
export ORGANIZATION=example.com
export REPO=python
```

The examples add Python packages to the `python` repository, but the same commands work for any repository.

## Add a package to specific tags

This example adds `py3.13-typer` to the Python 3.13 tags only, so the other Python versions keep building.

1. Create an overlay that adds the package:

    ```shell
    chainctl images overlays create typer --parent $ORGANIZATION --package py3.13-typer
    ```

    ```output
    created overlay: typer (45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/1f4fcff90a5f0a02)
    ```

    To add more than one package, repeat `--package` or separate the names with commas.

1. Bind the overlay to the tags that should receive it. Pass `--exact-tag` once for each tag:

    ```shell
    chainctl images overlays attach \
      --overlay typer \
      --repo $REPO \
      --parent $ORGANIZATION \
      --exact-tag 3.13 --exact-tag 3.13-dev
    ```

    ```output
    attached overlay "typer" to repo 45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/7c3e5a1b2d4f6e80 (binding 45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/7c3e5a1b2d4f6e80/9b8a7c6d5e4f3a21, selector EXACT [3.13 3.13-dev])
    ```

Every `attach` command takes exactly one tag selector: `--exact-tag` for specific tags, `--tag-variant` for every tag of a variant, or `--all-tags` for every tag. The next sections show the other two selectors.

> **Note**: Before `chainctl` 0.2.389, these flags were named `--tag`, `--variant`, and `--all`. The old names still work, but they're deprecated: use the new names.

Chainguard starts rebuilding `3.13` and `3.13-dev` with the overlay applied. It customizes only the tags you list, even if other tags such as `3.13.7` or `3.13.7-r0` point to the same image. To keep those tags identical, list them too.

To check on the builds, refer to [Check the results](#check-the-results).

## Add packages to every `-dev` tag

To bind an overlay to every tag ending in `-dev`, use `--tag-variant dev` instead of `--exact-tag`. The following commands create an overlay with two debugging tools and bind it to the repository's `-dev` tags:

```shell
chainctl images overlays create debug-tools --parent $ORGANIZATION --package strace,gdb

chainctl images overlays attach \
  --overlay debug-tools \
  --repo $REPO \
  --parent $ORGANIZATION \
  --tag-variant dev
```

The binding also applies to `-dev` tags published after you create it, so new versions get `strace` and `gdb` without any further changes.

## Add a package to every tag

To bind an overlay to every tag in a repository, use `--all-tags`. The following commands create an overlay that adds `curl` and bind it to every tag:

```shell
chainctl images overlays create curl --parent $ORGANIZATION --package curl

chainctl images overlays attach \
  --overlay curl \
  --repo $REPO \
  --parent $ORGANIZATION \
  --all-tags
```

As with a variant binding, an all binding also applies to tags published after you create it.

## Add the matching package version to every tag

Some packages include a language version in their name, so no single package name works on every tag. The `{{major}}` and `{{minor}}` placeholders solve this: Chainguard replaces them with each tag's version when it builds the tag. The following commands add the `cryptography` package that matches each tag's Python version:

```shell
chainctl images overlays create cryptography --parent $ORGANIZATION \
  --package 'py{{major}}.{{minor}}-cryptography'

chainctl images overlays attach \
  --overlay cryptography \
  --repo $REPO \
  --parent $ORGANIZATION \
  --all-tags
```

The `3.12` tags receive `py3.12-cryptography`, the `3.14` tags receive `py3.14-cryptography`, and so on. Quote the package name so that your shell doesn't interpret the braces. For details on how Chainguard fills in the placeholders, refer to [Version templates in package names](/chainguard/containers/custom-assembly/overlays/overview/#version-templates-in-package-names).

## Add other customizations

The `--package` flag sets only packages. To set environment variables, annotations, certificates, user accounts, or runtime repositories, write the overlay as a YAML file and pass it with `-f`. The file uses the same format as [`chainctl images repos build apply`](/chainguard/containers/custom-assembly/custom-assembly-chainctl/#applying-packages-non-interactively).

The following commands write an overlay that adds an internal certificate authority and an environment variable, then create the overlay from the file, replacing `[[CERTIFICATE_CONTENTS]]` with the contents of your certificate:

```shell
cat > internal-ca.yaml <<EOF
certificates:
  additional:
    - name: internal-ca
      content: |
        -----BEGIN CERTIFICATE-----
        [[CERTIFICATE_CONTENTS]]
        -----END CERTIFICATE-----
environment:
  REQUESTS_CA_BUNDLE: /etc/ssl/certs/ca-certificates.crt
EOF

chainctl images overlays create internal-ca --parent $ORGANIZATION -f internal-ca.yaml
```

If you pass both `-f` and `--package`, `chainctl` uses the file and ignores `--package`.

For certificates, runtime repositories, and runtime keys, you can skip the YAML file and pass files or URLs directly with the following flags. They merge into whatever `--package` or `-f` defines:

* `--with-certificates`: a comma-separated list of files to read custom certificates from.
* `--with-runtime-repositories`: a comma-separated list of runtime APK repository URLs to write to `/etc/apk/repositories` in the image.
* `--with-runtime-keys`: a comma-separated list of files to read APK signing public keys from. Each file becomes a key in `/etc/apk/keys` named after the file's basename, which must match the filename referenced by the repository's `APKINDEX` signature (`.SIGN.RSA256.[[NAME]]`).

For example, the following command creates an overlay that carries certificates from a PEM bundle, with no YAML file:

```shell
chainctl images overlays create internal-ca --parent $ORGANIZATION --with-certificates ca-bundle.pem
```

An overlay belongs to your organization, so you can bind it to many repositories. The following loop binds `internal-ca` to every tag of three repositories:

```shell
for repo in python node go; do
  chainctl images overlays attach --overlay internal-ca --repo $repo --parent $ORGANIZATION --all-tags
done
```

Each repository gets its own binding, and each binding starts a rebuild of that repository. To cover every repository without naming them, use an [all-repos binding](#apply-an-overlay-to-every-repository) instead.

To attach several overlays in one command, separate their names with commas. Each overlay gets its own binding with the same selector:

```shell
chainctl images overlays attach --overlay internal-ca,cryptography --repo $REPO --parent $ORGANIZATION --all-tags
```

## Turn on Guarded Components

An overlay can also turn on experimental `-theseus` images, which replace core open source components with memory-safe Guarded Components. Set `guarded_components` in the overlay file:

```yaml
guarded_components:
  enabled: true
```

Attach an overlay that sets `guarded_components` with `--all-tags`, because the setting applies to a whole repository. Unlike build customizations, an all-repos binding that sets `guarded_components` also covers repositories that use standard Custom Assembly. For the prerequisites and the full procedure, refer to [Test Guarded Components with experimental -theseus images](/chainguard/containers/guarded-components/).

## Apply an overlay to every repository

To apply an overlay to every repository in your organization, pass `--all-repos` instead of `--repo`:

```shell
chainctl images overlays attach \
  --overlay internal-ca \
  --all-repos \
  --parent $ORGANIZATION \
  --all-tags
```

The binding also covers repositories created after you run the command, so new repositories get the customization automatically. As with any binding, choose the tags with `--all-tags`, `--tag-variant`, or `--exact-tag`.

To cover one folder instead of the whole organization, name the folder in `--parent`:

```shell
chainctl images overlays attach \
  --overlay hardening \
  --all-repos \
  --parent $ORGANIZATION/golden-images \
  --all-tags
```

An overlay can have one all-repos binding per organization or folder. The binding's scope is fixed: to move it, detach it and attach a new one. Repositories that use standard Custom Assembly keep their standard customization and don't receive all-repos bindings, except for [`guarded_components`](#turn-on-guarded-components). For how all-repos bindings at several scopes combine with a repository's own bindings, refer to [How overlapping bindings combine](/chainguard/containers/custom-assembly/overlays/overview/#how-overlapping-bindings-combine).

You can bind several overlays to one repository with the same kind of selector, as long as they don't set the same field to different values. For example, you can bind both `internal-ca` and `cryptography` to the `python` repository with `--all-tags`. If two overlays conflict, `attach` fails. For example, binding a second overlay that sets `REQUESTS_CA_BUNDLE` to a different value returns an error that names the existing binding and the conflicting field:

```output
Error: attaching overlay: rpc error: code = FailedPrecondition desc = Precondition failed: overlay config does not merge commutatively with co-matching binding(s): binding "45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/7c3e5a1b2d4f6e80/b7d24dbd7193c219" (overlay "internal-ca", selector ALL) on fields [environment["REQUESTS_CA_BUNDLE"]]
```

To resolve the conflict, change one of the overlays so that they agree, or bind them with selectors that don't match the same tags.

## List overlays and bindings

To list your organization's overlays, their customizations, and the bindings for each overlay, run the following command:

```shell
chainctl images overlays list --parent $ORGANIZATION
```

```output
overlay: debug-tools (id: 45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/2a3b4c5d6e7f8091)
  packages: strace, gdb
  bindings:
    - repo: python (id: 45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/7c3e5a1b2d4f6e80)
      selector: VARIANT(DEV)
      id:   45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/7c3e5a1b2d4f6e80/4d5e6f708192a3b4
overlay: typer (id: 45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/1f4fcff90a5f0a02)
  packages: py3.13-typer
  bindings:
    - repo: python (id: 45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/7c3e5a1b2d4f6e80)
      selector: EXACT [3.13 3.13-dev]
      id:   45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/7c3e5a1b2d4f6e80/9b8a7c6d5e4f3a21
```

Each binding's `id` is its binding ID. You need it to change or remove the binding. To get output you can process with tools such as `jq`, add `-o json`.

## Change an overlay

To change an overlay's customizations, run `update` with the overlay's name or ID. The packages or file you pass replace the overlay's existing customizations completely, so include everything the overlay should contain.

> **Note**: `--package` replaces the whole overlay, not only its packages. If you created the overlay from a file, for example with certificates or environment variables, running `update` with `--package` removes those customizations. To keep them, update the file and pass it with `-f`. The `--with-certificates`, `--with-runtime-repositories`, and `--with-runtime-keys` flags behave differently: passed on their own, they merge into the overlay's existing customizations instead of replacing them.

The following command replaces the packages in the `typer` overlay:

```shell
chainctl images overlays update typer --package py3.13-typer,py3.13-rich
```

```output
updated overlay: typer (45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/1f4fcff90a5f0a02)
```

To change other customizations, pass a YAML file with `-f`:

```shell
chainctl images overlays update internal-ca -f internal-ca.yaml
```

To rename an overlay, pass `--name`:

```shell
chainctl images overlays update debug-tools --name dev-debug-tools
```

Bindings refer to overlays by ID, so renaming an overlay doesn't affect its bindings.

Chainguard rebuilds the matching tags in every repository the overlay is bound to. Each change is kept as a new revision, which you can review or roll back. For more information, refer to [See an overlay's history](#see-an-overlays-history).

## Change which tags a binding applies to

To change a binding's tag selector, run `update-binding` with the binding's ID. Set `BINDING_ID` to the `id` shown for the binding in `chainctl images overlays list`:

```shell
export BINDING_ID=45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/7c3e5a1b2d4f6e80/9b8a7c6d5e4f3a21
```

The following command replaces the binding's selector, adding `3.13.7` to the tags it applies to:

```shell
chainctl images overlays update-binding $BINDING_ID --exact-tag 3.13 --exact-tag 3.13-dev --exact-tag 3.13.7
```

```output
updated overlay binding 45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/7c3e5a1b2d4f6e80/9b8a7c6d5e4f3a21 (selector EXACT [3.13 3.13-dev 3.13.7])
```

Chainguard rebuilds the affected tags. Newly matched tags receive the overlay, and tags that no longer match are rebuilt without it. Any other matching overlays still apply.

The selector is the only part of a binding you can change. To bind a different overlay, or to move a binding to another repository, remove the binding and create a new one.

## See an overlay's history

Every change to an overlay's name or configuration is kept as a numbered revision, with who made it and when. Revisions are never edited or deleted. To list an overlay's revisions, newest first, run `history` with the overlay's name or ID:

```shell
chainctl images overlays history typer
```

```output
overlay: typer (id: 45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/1f4fcff90a5f0a02)
  3 (current)  2026-12-09T14:00:00Z  jane@example.com  +packages: py3.13-rich; -packages: py3.13-click
  2  2026-12-08T10:00:00Z  sam@example.com  +packages: py3.13-click
  1  2026-12-07T09:00:00Z  sam@example.com  created
```

Each line summarizes what changed from the revision before it. `(current)` marks the revision your images are built from. To get every revision with its full configuration, add `-o json`.

To see a change in full, run `diff` with a revision number. With one revision, `diff` compares it with the current revision. The output is a unified diff of the YAML that `update -f` accepts:

```shell
chainctl images overlays diff typer 1
```

```output
changes: +packages: py3.13-rich
--- revision 1
+++ revision 3
@@ -1,4 +1,5 @@
 contents:
   packages:
   - py3.13-typer
+  - py3.13-rich
```

To compare two earlier revisions, pass both numbers, for example `chainctl images overlays diff typer 2 3`.

## Roll back an overlay

To restore an earlier configuration, run `rollback` with the overlay's name or ID and the revision to restore. The command shows the change and the repositories it rebuilds, then asks for confirmation. To skip the prompt, add `--yes`:

```shell
chainctl images overlays rollback typer 2
```

```output
changes: +packages: py3.13-click; -packages: py3.13-rich
--- revision 3
+++ revision 2
@@ -1,5 +1,5 @@
 contents:
   packages:
   - py3.13-typer
-  - py3.13-rich
+  - py3.13-click
rebuilds: 1 repo
Overlay typer will get revision 2's configuration as revision 4. If the organization requires approvals, it is proposed instead.
Do you want to continue? [y,N]: y
overlay typer is now at revision 4, with revision 2's configuration; rebuilding 1 repo
```

A rollback doesn't rewrite history. It adds a new revision with the earlier configuration, and the overlay keeps its current name. Chainguard rebuilds the matching tags in every repository the overlay is bound to.

If someone changes the overlay after `rollback` reads it, the rollback fails instead of overwriting their change. Run the command again to see the new difference.

## Approve overlay changes

An organization can require a second person to approve every change to an overlay's name or configuration. With approvals on, `update` and `rollback` don't change the overlay. Instead, they propose a new revision, and your images keep building from the current one until someone else approves it. To turn approvals on for your organization, contact your Chainguard account team.

When a change is proposed, `update` and `rollback` say so:

```output
proposed revision 4 of overlay typer; it is waiting for approval: chainctl images overlays approve typer 4
```

To list the changes that are waiting for approval in your organization, run `pending`:

```shell
chainctl images overlays pending --parent $ORGANIZATION
```

```output
typer  revision 4  2026-12-10T11:00:00Z  sam@example.com  +packages: py3.13-shellingham
```

`history` also shows a proposal, marked `[proposed]`, above the current revision.

To approve a proposal, run `approve` with the overlay and the revision number. The command shows the change and the repositories it rebuilds, then asks for confirmation. Add `--reason` to record a note with the approval, and `--yes` to skip the prompt:

```shell
chainctl images overlays approve typer 4
```

```output
changes: +packages: py3.13-shellingham
--- revision 3
+++ revision 4
@@ -2,4 +2,5 @@
   packages:
   - py3.13-typer
   - py3.13-rich
+  - py3.13-shellingham
rebuilds: 1 repo
Revision 4 of overlay typer, proposed by sam@example.com, will go live.
Do you want to continue? [y,N]: y
revision 4 of overlay typer is approved and live
```

Chainguard then rebuilds the matching tags with the approved configuration.

To reject a proposal, run `reject`. The reason is recorded in the overlay's history:

```shell
chainctl images overlays reject typer 4 --reason "wrong package"
```

```output
revision 4 of overlay typer is rejected
```

Keep the following in mind when you work with approvals:

* You can't approve or reject your own proposal. Someone else has to.
* An overlay has at most one open proposal. A new proposal replaces the open one, which `history` then marks `[superseded]`. To fix a mistake in your own proposal, propose again.
* Approvals cover changes to an existing overlay's name and configuration. Creating an overlay, and attaching, detaching, or changing bindings, don't need approval.
* Approving needs the `registry.overlays.approve` capability. Among the built-in roles, only `owner` has it, so editors can propose changes but can't approve them.

## Remove a customization

To remove an overlay from a repository, run `detach` with the binding ID:

```shell
chainctl images overlays detach $BINDING_ID
```

```output
detached overlay binding 45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/7c3e5a1b2d4f6e80/9b8a7c6d5e4f3a21
```

Chainguard rebuilds the tags that the binding matched without the detached overlay. Any other matching overlays still apply.

To delete an overlay, detach all of its bindings first. Then run `delete` with the overlay's name or ID:

```shell
chainctl images overlays delete typer
```

```output
deleted overlay 45a0c3X4MPL3977f03X4MPL3ac06a63X4MPL3595/1f4fcff90a5f0a02
```

If the overlay is still bound to a repository, `delete` fails and lists the bindings to detach. If more than one overlay you can access has the same name, pass the overlay's ID instead, shown next to its name in `chainctl images overlays list`.

## Check the results

Bindings and overlay updates start builds automatically. To list the builds for a repository and the tags each build produced, run the following command:

```shell
chainctl images repos build list --repo $REPO --parent $ORGANIZATION
```

The following command shows a build's logs, including the configuration Chainguard built it with. Select a build when prompted:

```shell
chainctl images repos build logs --repo $REPO --parent $ORGANIZATION
```

If a package can't be installed on a tag, that tag's build fails and the logs name the package. The failure doesn't affect other tags. For more on these commands, refer to [Retrieving information about Custom Assembly containers](/chainguard/containers/custom-assembly/custom-assembly-chainctl/#retrieving-information-about-custom-assembly-containers).

## Learn more

* [Overview of Custom Assembly Overlays](/chainguard/containers/custom-assembly/overlays/overview/)
* [Manage Custom Assembly Overlays with Terraform](/chainguard/containers/custom-assembly/overlays/terraform/)
* [Using chainctl to manage Custom Assembly resources](/chainguard/containers/custom-assembly/custom-assembly-chainctl/)
