---
aliases:
- /chainguard/chainctl-usage/getting-started-with-chainctl/
title: "Get started with chainctl"
lead: "Chainguard's chainctl CLI enables more secure management of container images and IAM resources through command-line operations for DevOps and security workflows."
description: "Get started with chainctl basics including authentication, organization management, and essential commands for Chainguard's container security platform"
type: "article"
date: 2025-03-03T08:49:15+00:00
lastmod: 2026-12-14T14:51:27+00:00
draft: false
tags: ["chainctl", "Getting Started"]
images: []
weight: 80
---

Chainguard's `chainctl` provides command-line access to manage container images, identity resources, and security configurations across your organization. This guide covers essential commands to begin using `chainctl` effectively in your security and DevOps workflows. For comprehensive command documentation, refer to the [chainctl reference](/platform/chainctl/).

## Authenticate and check auth status

To use `chainctl`, the first thing you must do is [authenticate with the Chainguard platform](/chainguard/containers/registry/authenticating/). Do so with:

```shell
chainctl auth login
```

This will present a list of identity providers for you to select from. Use the one that is tied to your Chainguard Account. Once you select the one you wish to use, such as Google, `chainctl` will open a browser window for you to log in with your credentials. Upon successful login, you will have the option to save this identity provider as your default for future logins. Then a token will be exchanged and you will be able to use `chainctl`.

{{< blurb/chainctl-auth >}}

To check your authentication status at any time, enter:

```shell
chainctl auth status
```

This will list your identity and other attributes tied to your account, including your account's assigned roles and capabilities.

To create a pull token, use:

```shell
chainctl auth pull-token
```

One important flag you can pass to this command is the `--repository` flag, which allows you to specify the repository type to create the pull token for. For example, specifying `--repository=apk` binds the pull-token identity to the `apk.pull` role, allowing the identity to download packages from the private APK repository of the parent organization.

To configure a Docker credential helper, which will use a token to pull images when using Docker, use:

```shell
chainctl auth configure-docker
```

If you connect through a decrypting proxy, you may need to enable HTTP/2 support.

{{< blurb/noproxy >}}

## Update chainctl to the latest release

To see which `chainctl` version you have installed, use:

```shell
chainctl version
```

To update your `chainctl` installation, use:

```shell
chainctl update
```

Because this replaces the installed binary, you need write access to the directory where `chainctl` lives. On Linux and macOS, updating a system-wide install such as `/usr/local/bin` requires administrative privileges (for example, with `sudo`). The command also verifies the downloaded binary's signature in-process before installing it; refer to [Updating chainctl](/platform/chainctl-usage/how-to-install-chainctl/#updating-chainctl) for details.

## Configure chainctl

`chainctl` comes with a default configuration, but there are aspects of it that can be adjusted. Examples include setting the registry location that will be used when one is not mentioned in an issued command. To edit the current configuration, use:

```shell
chainctl config edit
```

If you make a mistake and can't recall the original settings, reset the configuration to default settings with:

```shell
chainctl config reset
```

Learn more at [How to manage chainctl configuration](/platform/chainctl-usage/manage-chainctl-config/).

## List available images

To see which container images are available to your account, use:

```shell
chainctl images list
```

Be warned, that list may take a while to generate and is likely to scroll past quickly in your command line terminal.

## Compare two image versions

Let's say you want to compare two versions of an image for the same package. You need to know the URL for your repo, the image name, and the two versions you want to compare. For versions, you can use release numbers like `8.12.0` or you can use `latest` or `latest-dev`. The `chainctl images diff` command uses Grype to scan both images for vulnerabilities, so [install Grype](https://github.com/anchore/grype#installation) before you run it.

Use this, where we show the repo used by our Chainguard Developer Education team and where both instances of `[[IMAGE_NAME]]` are the same. Replace `[[IMAGE_NAME]]` with the image's name:

```shell
chainctl images diff cgr.dev/chainguard.edu/[[IMAGE_NAME]]:latest cgr.dev/chainguard.edu/[[IMAGE_NAME]]:latest-dev
```

If a requested image or release being requested is not available in the repo you are using, this will return a `Forbidden` error, just like if you tried to pull an image you did not have access to or from a repository your account is not authorized to use.

Learn more at [How to compare Chainguard Containers with chainctl](/platform/chainctl-usage/comparing-images/).

## List available package versions

If you want to get details about the various package versions available that can be used in images, use the following command, replacing `[[PACKAGE_NAME]]` with the package's name:

```shell
chainctl packages versions list [[PACKAGE_NAME]]
```

This will list all the versions that Chainguard has built and the end-of-life date for each version that has one assigned. It will also list older package versions that are no longer available.

## Output formats

Commands may have a default format for output, but that doesn't mean you have to stick with it. There is an option available to tell `chainctl` the output format to use, like this. Replace `[[COMMAND]]` with a `chainctl` command and `[[FORMAT]]` with an output format:

```shell
chainctl [[COMMAND]] -o [[FORMAT]]
```

The `-o` is followed by one of the following strings: `csv`, `id`, `json`, `none`, `table`, `terse`, `tree`, or `wide`.

Not all output formats make sense for all commands, so test thoroughly before you use any specific format in automation.
