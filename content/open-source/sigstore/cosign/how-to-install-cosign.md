---
title: "How to install Cosign"
linktitle: "Install"
type: "article"
lead: "Details for installing Cosign across operating systems to sign software artifacts"
description: "Details for installing Cosign across operating systems"
date: 2022-07-13T08:49:31+00:00
lastmod: 2026-12-10T00:00:00+00:00
draft: false
tags: ["Cosign", "Procedural"]
images: []
menu:
  docs:
    parent: "cosign"
weight: 20
toc: true
---

[Cosign](https://docs.sigstore.dev/cosign/) is the Sigstore project's command-line tool for signing and verifying software artifacts. Chainguard signs every Chainguard Container and its attestations with Cosign, so Cosign is the tool you use to confirm that a container image came from Chainguard and hasn't changed since. You can also use it to sign the container images you build.

This guide covers several ways to get Cosign. Choose the one that matches how you manage software on your machine. For the latest options, refer to the [Cosign installation documentation](https://docs.sigstore.dev/cosign/system_config/installation/) from the Sigstore project.

## Run Cosign from a Chainguard Container

Chainguard publishes Cosign as a container image, `cgr.dev/chainguard/cosign`. If you have Docker installed, you can run Cosign without installing it:

```sh
docker run --rm cgr.dev/chainguard/cosign version
```

The output ends with version details, including a `GitVersion` line with the Cosign release.

To run any other Cosign command, pass it the same arguments you'd pass to an installed `cosign`. For example, the following command verifies the signature on the `go` Chainguard Container:

```sh
docker run --rm cgr.dev/chainguard/cosign verify \
  --certificate-oidc-issuer=https://token.actions.githubusercontent.com \
  --certificate-identity=https://github.com/chainguard-images/images/.github/workflows/release.yaml@refs/heads/main \
  cgr.dev/chainguard/go
```

The container can't read files on your machine unless you mount them, so for commands that use local files, such as a key pair or a signature bundle, install Cosign with one of the following methods instead.

## Install Cosign with Homebrew or Linuxbrew

Those who are running macOS locally may be familiar with Homebrew as a package manager. There is also a [Linuxbrew](https://docs.brew.sh/Homebrew-on-Linux) version for those running a Linux distribution. If you are using macOS and would like to use a package manager, you can review the [official documentation to install Homebrew](https://brew.sh/) to your machine.

To install Cosign with Homebrew, run the following command:

```sh
brew install cosign
```

To update Cosign in the future, you can run `brew upgrade cosign` to get the newest version.

## Install Cosign with Linux package managers

A number of Linux package managers support Cosign, including Wolfi, Arch Linux, Alpine Linux, and Nix.

You can check to ensure that Cosign is successfully installed using the `cosign version` command following installation. When you run the command, you should receive output that indicates the version you have installed.

### Wolfi

If you are using Wolfi or a Chainguard Container that includes `apk`, such as `wolfi-base`, you can add Cosign with `apk`:

```sh
apk add cosign
```

### Arch Linux

To install Cosign on Arch Linux, use the `pacman` package manager:

```sh
pacman -S cosign
```

### Alpine Linux

If you are using Alpine Linux or an Alpine Linux image, you can add Cosign with `apk`:

```sh
apk add cosign
```

### NixOS

For NixOS, you can install Cosign with the following command:

```sh
nix-env -iA nixpkgs.cosign
```

And for NixOS Linux, you can install Cosign using `nixos.cosign` with the `nix-env` package manager:

```sh
nix-env -iA nixos.cosign
```

### `dpkg` and `rpm`

The [releases page](https://github.com/sigstore/cosign/releases) also has `.deb` and `.rpm` packages for manual download and installation.

Both examples in this section assume you've found the latest version of Cosign and set it to an environment variable named `LATEST_VERSION`:

```sh
LATEST_VERSION=$(curl https://api.github.com/repos/sigstore/cosign/releases/latest | grep tag_name | cut -d : -f2 | tr -d "v\", ")
```

For Ubuntu and Debian distributions, download and install the latest `.deb` package:

```sh
curl -O -L "https://github.com/sigstore/cosign/releases/latest/download/cosign_${LATEST_VERSION}_amd64.deb"
sudo dpkg -i cosign_${LATEST_VERSION}_amd64.deb
```

For CentOS and Fedora, download the latest `.rpm` package from the releases page and install Cosign with:

```sh
curl -O -L "https://github.com/sigstore/cosign/releases/latest/download/cosign-${LATEST_VERSION}-1.x86_64.rpm"
sudo rpm -ivh cosign-${LATEST_VERSION}-1.x86_64.rpm
```

## Install Cosign with Go

You can install Cosign using the Go package manager. Installing with Go works across different operating systems and distributions. First, check that you have Go installed on your machine, and ensure that it is Go version `1.27` or later:

```sh
go version
```

```output
go version go1.27.4 linux/amd64
```

If you run into an error or don't receive output like the above, install Go before you install Cosign with Go. Go to the official Go website to download the appropriate version of Go for your machine.

With Go installed, you are ready to install Cosign using the following command:

```sh
go install github.com/sigstore/cosign/v3/cmd/cosign@latest
```

This installation places the resulting binary at `$GOPATH/bin/cosign`.

### Install a Cosign release with Go

You can install Cosign with Go directly from the [Cosign GitHub releases page](https://github.com/sigstore/cosign/releases).

At the time of writing, the newest release is [v3.1.6](https://github.com/sigstore/cosign/releases/tag/v3.1.6). You can download this version with the following command:

```sh
go install github.com/sigstore/cosign/v3/cmd/cosign@v3.1.6
```

This installation places the resulting binary at `$GOPATH/bin/cosign`. Check the [Cosign GitHub releases page](https://github.com/sigstore/cosign/releases) for additional releases.

## Install Cosign with the Cosign binary

Installing Cosign via its binary offers you greater control over your installation, but this method also requires you to manage your installation yourself. To install the binary, check for the most updated version in the open source GitHub repository for Cosign under the [releases page](https://github.com/sigstore/cosign/releases).

You can use the `curl` command to install the most recent binary:

```sh
curl -O -L "https://github.com/sigstore/cosign/releases/latest/download/cosign-linux-amd64"
```

Next, move the Cosign binary to your bin folder:

```sh
sudo mv cosign-linux-amd64 /usr/local/bin/cosign
```

Finally, update permissions so that Cosign can execute within your filesystem:

```sh
sudo chmod +x /usr/local/bin/cosign
```

If you install the binary, you need to keep Cosign up to date yourself. You can switch to a package manager later to handle updates.

## Next steps

With Cosign installed, you can [verify a Chainguard Container](/open-source/sigstore/cosign/an-introduction-to-cosign/#verify-a-chainguard-container-with-cosign) and its attestations. For the full set of signing identities and attestation types that Chainguard uses, refer to [Verifying Chainguard Containers and metadata signatures with Cosign](/chainguard/containers/security-and-compliance/verifying-chainguard-images-and-metadata-signatures-with-cosign/).

*An earlier version of this material was published in the [Cosign chapter](https://learning.edx.org/course/course-v1:LinuxFoundationX+LFS182x+2T2022/block-v1:LinuxFoundationX+LFS182x+2T2022+type@sequential+block@204b98f35bca48c194d1868e0356bef1/block-v1:LinuxFoundationX+LFS182x+2T2022+type@vertical+block@2f0ad9cb8f124a39ab555ac8bf1a114c) of the Linux Foundation [Sigstore course](https://learning.edx.org/course/course-v1:LinuxFoundationX+LFS182x+2T2022/home).*
