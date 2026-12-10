---
title: "Test Guarded Components with experimental -theseus images"
linktitle: "Guarded Components"
type: "article"
description: "How to turn on experimental -theseus images, which replace core open source components with memory-safe Guarded Components, for one repository or your whole organization."
date: 2026-12-09T00:00:00+00:00
lastmod: 2026-12-10T14:43:53+00:00
draft: false
tags: ["Chainguard Containers", "Procedural", "Custom Assembly", "chainctl"]
images: []
weight: 75
toc: true
---

{{< beta feature="Custom Assembly Overlays" >}}

A *Guarded Component* is a replacement for a core open source component, built so that a whole class of bugs, such as memory-safety bugs, can't occur in it. Guarded Components come from Chainguard Project Theseus, an effort to rebuild core open source components one at a time, in the open.

Chainguard ships Guarded Components in experimental `-theseus` images. Each `-theseus` image is the standard image with every applicable Guarded Component swapped in. For example, `nginx-theseus` uses cg-pcre2 in place of PCRE2, and `redis-theseus` uses challoc in place of jemalloc.

{{< note >}}
`-theseus` images are experimental. Run them in test or staging environments, not production.
{{< /note >}}

`-theseus` images are free, but your organization needs an entitlement for the matching standard image: to get `nginx-theseus`, you need `nginx`. You get `-theseus` images only by opting in with Custom Assembly, as this page describes.

The following Guarded Components are available in `-theseus` images:

| Guarded Component | Replaces | Source |
| --- | --- | --- |
| challoc | glibc malloc, jemalloc, tcmalloc, mimalloc | [challoc](https://github.com/chainguard-project-theseus/challoc) |
| cg-pcre2 | PCRE2 | [cg-pcre2](https://github.com/chainguard-project-theseus/cg-pcre2) |

<!-- TODO(ask): confirm the cg-pcre2 repository is public at launch. -->

For the full list of components, refer to the [Chainguard Project Theseus repositories](https://github.com/chainguard-project-theseus).

## How the opt-in works

You turn on `-theseus` images with a Custom Assembly overlay that sets `guarded_components`. When you attach the overlay to a repository, Chainguard syncs that repository's `-theseus` sibling into your organization. For example, attaching the overlay to `nginx` adds `nginx-theseus`. The sibling's name is always the repository's name with `-theseus` appended, such as `redis-theseus` or `mariadb-operator-theseus`.

A `-theseus` image doesn't always carry every tag or variant of the standard image. For example, a sibling may have only recent versions, or only some variants. Check the sibling's tags in the [Chainguard Containers Directory](https://images.chainguard.dev/) before you switch a workload to it.

The sync usually takes a few minutes. The `-theseus` repository appears in your organization first, and its tags follow shortly after.

Only some images have a `-theseus` sibling so far. If you turn on the setting for a repository that doesn't have one, nothing happens. When Chainguard starts building a sibling for that image, it syncs into your organization automatically.

The setting applies to a whole repository, not to individual tags, so you attach the overlay with `--all-tags`. When several bindings set `guarded_components`, the most specific one wins: the repository's own binding, then the deepest folder, then the organization.

## Prerequisites

Before you start, you need the following:

* Custom Assembly turned on for your organization. `guarded_components` doesn't work without it. To turn it on, contact your Chainguard account team.
* An entitlement for each standard image whose `-theseus` sibling you want, such as `nginx` for `nginx-theseus`.
* [`chainctl`](/platform/chainctl-usage/how-to-install-chainctl/) version 0.2.424 or later. Run `chainctl update` to update it.
* A role with the `registry.overlays.edit` capability, such as the built-in `editor` or `owner` role.

The examples on this page use the following environment variable. Set it to your organization's name:

```shell
export ORGANIZATION=example.com
```

## Create the overlay

1. Create a file named `guarded.yaml` with the following contents:

   ```yaml
   guarded_components:
     enabled: true
   ```

2. Create an overlay from the file:

   ```shell
   chainctl images overlays create guarded \
     --parent $ORGANIZATION \
     --file guarded.yaml
   ```

Creating the overlay doesn't change any image. The overlay takes effect when you attach it.

## Turn on -theseus images for one repository

To add the `-theseus` sibling of one repository, attach the overlay to that repository. Repeat the command for each repository you want:

```shell
chainctl images overlays attach \
  --overlay guarded \
  --repo nginx \
  --parent $ORGANIZATION \
  --all-tags
```

## Turn on -theseus images for every repository

To add the `-theseus` sibling of every repository that has one, attach the overlay with `--all-repos`:

```shell
chainctl images overlays attach \
  --overlay guarded \
  --all-repos \
  --parent $ORGANIZATION \
  --all-tags
```

The binding also covers repositories you add later. Repositories without a `-theseus` sibling are skipped until Chainguard builds one. To cover one folder instead of the whole organization, name the folder in `--parent`.

## Exclude a repository

To keep a repository's `-theseus` sibling out while the organization turns them on, attach an overlay that sets `enabled: false` to that repository.

1. Create a file named `guarded-off.yaml`:

   ```yaml
   guarded_components:
     enabled: false
   ```

2. Create the overlay and attach it to the repository:

   ```shell
   chainctl images overlays create guarded-off \
     --parent $ORGANIZATION \
     --file guarded-off.yaml

   chainctl images overlays attach \
     --overlay guarded-off \
     --repo redis \
     --parent $ORGANIZATION \
     --all-tags
   ```

## Repositories that use standard Custom Assembly

A repository that uses standard Custom Assembly can have a `-theseus` sibling too, but the overlay rules differ for it:

* You can't attach an overlay to that repository on its own. As with any overlay, `attach --repo` is refused for a repository with standard Custom Assembly.
* An `--all-repos` binding that sets `guarded_components` does cover it. The [overlays docs](/chainguard/containers/custom-assembly/overlays/chainctl/#apply-an-overlay-to-every-repository) say all-repos bindings skip these repositories, but that applies to build customizations such as packages, not to `guarded_components`.
* To set it for that repository alone, add `guarded_components` to the repository's standard Custom Assembly configuration, next to its packages. That setting takes precedence over any overlay, so `enabled: false` there also keeps the repository out of an org-wide binding.

For example, a configuration file for `chainctl images repos build apply` might look like the following:

```yaml
contents:
  packages:
    - curl
guarded_components:
  enabled: true
```

For how to edit and apply that configuration, refer to [Using chainctl to manage Custom Assembly resources](/chainguard/containers/custom-assembly/custom-assembly-chainctl/).

<!-- TODO(test): confirm guarded_components is accepted in a standard Custom Assembly build.yaml with this layout. -->

## Pull a -theseus image

After the sync finishes, the `-theseus` repository appears in your organization:

```shell
chainctl images repos list --parent $ORGANIZATION | grep theseus
```

Pull it from the Chainguard Registry as you would any other image:

```shell
docker pull cgr.dev/$ORGANIZATION/nginx-theseus:latest
```

If the repository is listed but the pull fails with `MANIFEST_UNKNOWN`, the tags haven't finished syncing. Wait a few minutes and try again.

## Check which Guarded Components an image uses

Each image's SBOM lists its packages, and a Guarded Component replaces a package in the standard image. Drop-in rewrites such as cg-pcre2 use a `cg-` prefix, and new designs such as challoc keep their own names. The following command downloads the SBOM for one platform and lists the cg-pcre2 packages:

```shell
cosign download attestation \
  --platform linux/amd64 \
  --predicate-type=https://spdx.dev/Document \
  cgr.dev/$ORGANIZATION/nginx-theseus:latest \
  | jq -r '.payload // .dsseEnvelope.payload' | base64 -d \
  | jq -r '.predicate.packages[] | "\(.name) \(.versionInfo)"' | grep '^cg-pcre2' | sort -u
```

In `nginx-theseus`, the output shows the cg-pcre2 source, its build file, and the `cg-pcre2-libpcre2-8-0` package, which replaces `libpcre2-8-0` from the standard `nginx` image. The version and commit values change as new builds land:

```output
cg-pcre2 6b766be1972c778117d1bad033313f81fd4adfc0
cg-pcre2-libpcre2-8-0 0.1.0-r0
cg-pcre2.yaml cb59427a036d27044c499935fa2c67c376a52ab8
```

The `--platform` flag matters because `latest` points to a multi-platform image index, and the index's own SBOM lists only the per-platform images. For an image that uses challoc, such as `redis-theseus`, replace `grep '^cg-pcre2'` with `grep '^challoc'`.

To find how a `-theseus` image differs from the standard image, read the **Compatibility Notes** section of the image's page in the [Chainguard Containers Directory](https://images.chainguard.dev/).

## Turn off -theseus images

To stop syncing, detach the overlay by deleting its binding. The `attach` command prints the binding's UID, and the following command lists the bindings under each overlay:

```shell
chainctl images overlays list --parent $ORGANIZATION
```

Then detach the binding. Detaching keeps the overlay, so you can attach it again later:

```shell
chainctl images overlays detach <binding-uid>
```

Detaching doesn't remove the `-theseus` repository. It stays in your organization with the tags it already has, even after you delete the overlay.

<!-- TODO(ask): after detaching, does the -theseus repository keep getting new builds, or does it stop updating? Should customers delete it with chainctl images repos delete? -->

## Troubleshooting

If `guarded_components` isn't available for your organization, the `chainctl images overlays create` command fails with the following error:

```output
Error: creating overlay: rpc error: code = PermissionDenied desc = config.guarded_components is not available for your org yet
```

<!-- TODO(ask): confirm whether customers can still get this error after the launch rollout, and what they should do if they do. Contacting the account team is a guess. -->

To get `guarded_components` turned on, contact your Chainguard account team.

## Report a problem

If a `-theseus` image breaks or behaves differently from the standard image, open an issue in [chainguard-project-theseus/feedback](https://github.com/chainguard-project-theseus/feedback/issues).

## Learn more

* [Overview of Custom Assembly Overlays](/chainguard/containers/custom-assembly/overlays/overview/)
* [Manage Custom Assembly Overlays with chainctl](/chainguard/containers/custom-assembly/overlays/chainctl/)

<!-- TODO(ask): add the cg-pcre2 launch blog link once it's published. -->
