---
title: "Global configuration"
linktitle: "Global configuration"
description: "Configuring Chainguard Libraries for .NET in your organization"
type: "article"
date: 2026-09-23T00:00:00+00:00
lastmod: 2026-12-03T00:00:00+00:00
draft: false
tags: ["Chainguard Libraries", ".NET"]
images: []
menu:
  docs:
    parent: "dotnet"
    identifier: ".NET Global Configuration"
weight: 52
toc: true
---

.NET package consumption in a large organization is typically managed by a repository manager. The repository manager acts as a single point of access for developers and development tools to retrieve NuGet packages.

This page describes how to configure [JFrog Artifactory](https://jfrog.com/artifactory/) and [Sonatype Nexus Repository](https://www.sonatype.com/products/sonatype-nexus-repository) to proxy Chainguard Libraries for .NET. The instructions use Chainguard Repository's built-in upstream fallback, which is the recommended configuration.

With upstream fallback enabled, configure Artifactory with a single remote repository that points to the Chainguard NuGet v3 service index: `https://libraries.cgr.dev/dotnet/v3/index.json`.

Chainguard Repository handles upstream fallback and policy enforcement. Artifactory handles local caching, access control, and the endpoint used by your NuGet clients. Do not add a direct `nuget.org` remote to a virtual repository or repository group used by your builds unless you intentionally want to manage fallback yourself.

## Prerequisites

Before you begin, you need:

- An [entitlement to Chainguard Libraries for .NET](/chainguard/libraries/dotnet/migration/#entitlement)
- Administrator access to your repository manager instance
- A [pull token for Chainguard Libraries for .NET](/chainguard/libraries/dotnet/migration/#create-a-pull-token)

## JFrog Artifactory

JFrog Artifactory supports NuGet remote repositories for proxying packages and virtual repositories for combining repositories behind a single endpoint.

The following configuration uses the recommended upstream-fallback approach. NuGet clients can restore directly from the Chainguard remote repository. A virtual repository is optional, and you need one only to serve your own internal NuGet repositories and Chainguard Libraries from a single endpoint.

A remote repository that points directly to nuget.org bypasses Chainguard Repository protections. If a virtual repository includes a nuget.org remote, Artifactory can serve an unprotected package from it without an obvious build error.

### Initial configuration

Use the following steps to add Chainguard Libraries for .NET as an Artifactory remote repository:

1. Sign in to Artifactory as a user with administrator privileges.
1. Click **Administration** in the top navigation bar.
1. In the left navigation, click **Repositories**.
1. Click **Create a Repository**, then choose **Remote**.
1. Configure the remote repository with the following values:
    - **Package type**: NuGet
    - **Repository key**: `dotnet-chainguard`
    - **URL**: `https://libraries.cgr.dev/dotnet/v3/index.json`
    - **Username**: the username returned by `chainctl`
    - **Password**: the password returned by `chainctl`
1. In the **NuGet Settings** section of the **Basic** tab, configure the following:
    - **NuGet v3 Feed URL**: `https://libraries.cgr.dev/dotnet/v3/index.json`. This field defaults to `https://api.nuget.org/v3/index.json`. NuGet v3 clients, including `dotnet restore`, resolve packages through this URL, so if you leave the default, Artifactory serves packages from nuget.org even though the **URL** field points to Chainguard.
    - **NuGet Download Context Path** and **NuGet Feed Context Path**: leave the defaults. Artifactory uses these paths only for the NuGet v2 API, which Chainguard Libraries does not serve.
1. Open the **Advanced configuration** tab and configure the following:
    - In the **Network** section, confirm that **Lenient Host Authentication** is unchecked. This prevents Artifactory from forwarding credentials across a redirect.
    - Optionally select **Enable Cookie Management**. JFrog recommends this for remote repositories that use redirects.
    - In the **Others** section, select **Bypass HEAD Requests** so that Artifactory retrieves package files with GET requests instead of probing with HEAD requests first.
    - In the **Others** section, uncheck **Block Mismatching Mime Types**.
    - Select **Disable URL Normalization** so that Artifactory does not rewrite a pre-signed redirect URL.
1. Click **Create Remote Repository**.

These settings are required because Chainguard Libraries stores artifacts behind redirects to pre-signed URLs. Without them, Artifactory may rewrite the redirect, forward credentials to the redirected host, or cache the redirect response instead of the NuGet package.

### Optional: create a virtual repository

Skip this section if your builds use only Chainguard Libraries for .NET. Point NuGet clients at the `dotnet-chainguard` remote repository instead.

Create a virtual repository if you want NuGet clients to restore your own internal NuGet packages and Chainguard Libraries from a single endpoint:

1. Click **Create a Repository**, then choose **Virtual**.
1. Configure the virtual repository with the following values:
    - **Package type**: NuGet
    - **Repository Key**: `dotnet-all`
    - **Repositories**: add `dotnet-chainguard` and your approved internal NuGet repositories
1. Click **Create Virtual Repository**.

{{< alert context="warning" >}}
Do not add a remote repository for nuget.org to `dotnet-all`. Chainguard Repository already falls back to nuget.org for packages that Chainguard has not built, and applies your organization's policies to those packages. A nuget.org remote in the virtual repository lets Artifactory serve packages that bypass Chainguard Repository protections. `dotnet-chainguard` must be the only external upstream in `dotnet-all`.
{{< /alert >}}

### Validate the remote repository

Validate the Artifactory remote before configuring developer workstations or CI/CD systems. The Artifactory **Test** button is not a reliable indicator of a working Chainguard configuration; a remote can pass the test but still be misconfigured for package retrieval.

- Confirm that both the remote repository **URL** and the **NuGet v3 Feed URL** are `https://libraries.cgr.dev/dotnet/v3/index.json`.
- Confirm that the remote uses the current .NET pull-token username and password. Confirm that the token is not expired and was copied correctly.
- Confirm that the [Advanced configuration settings](#initial-configuration) are applied.
- If you need to change the settings of an existing remote repository, create a new remote repository with a new repository key. Artifactory can keep using a remote's earlier settings after you update the remote, clear its cache, or delete it and recreate it with the same repository key. For example, a remote that first used `https://api.nuget.org/v3/index.json` as its **NuGet v3 Feed URL** can continue to serve packages from nuget.org after you change that setting.
- Create or use a test .NET project that references a package available from Chainguard Libraries.
- Configure the test project to use the Artifactory repository your builds will use: `dotnet-chainguard`, or `dotnet-all` if you created a virtual repository. Then clear the NuGet HTTP cache:

```bash
 dotnet nuget locals all --clear
 ```

- Force a network restore:

 ```bash
 dotnet restore --force --no-cache --verbosity normal
```

- Inspect `obj/project.assets.json`. The `sources` entry must contain the Artifactory repository URL, and must not contain `nuget.org`.
- In Artifactory, confirm that the package is present in the `dotnet-chainguard` remote cache.
- Confirm that Artifactory downloaded the package from Chainguard. Query the Artifactory storage API for the cached `.nupkg` file and check the `remoteUrl` field. The URL must start with `https://libraries.cgr.dev/dotnet/`:

 ```bash
 curl -u [[USER]]:[[TOKEN]] \
   https://[[ARTIFACTORY_HOST]]/artifactory/api/storage/dotnet-chainguard-cache/newtonsoft.json.13.0.4.nupkg
 ```

### Configure build tools

After validation, configure each workstation and build server that restores .NET dependencies, including CI/CD infrastructure, to use the Artifactory repository: `dotnet-chainguard`, or `dotnet-all` if you created a virtual repository.

In Artifactory, select the repository and use **Set Me Up** or **Generate Settings** to obtain the URL and authentication instructions for your Artifactory version. The URL commonly has the following form: `https://[[ARTIFACTORY_HOST]]/artifactory/api/nuget/v3/dotnet-chainguard/index.json`, with `dotnet-all` in place of `dotnet-chainguard` if you use the virtual repository.

See [Configuring your build tool](/chainguard/libraries/dotnet/build-configuration/#repository-manager) for more information.

<a id="nexus"></a>

## Sonatype Nexus Repository

[Sonatype Nexus
Repository](https://www.sonatype.com/products/sonatype-nexus-repository) allows
for merging multiple remote repositories as a repository group. The following
instructions are based on the [Nexus documentation for
NuGet](https://help.sonatype.com/en/nuget-repositories.html).

The recommended approach is to rely on Chainguard Repository's [upstream
fallback](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls),
configuring a single proxy repository pointed at the Chainguard NuGet v3 service
index rather than adding a separate nuget.org proxy. A proxy that points
directly to nuget.org can bypass Chainguard Repository protections.

### Initial configuration

The following steps create a proxy repository for Chainguard Libraries for .NET
and a repository group that exposes it to your build tools.

First, log in to Sonatype Nexus as a user with administrator privileges and
access the **Server administration** and configuration section with the gear
icon in the top navigation bar.

Next, configure a proxy repository for the Chainguard Libraries for .NET
repository:

1. Select **Repository - Repositories** in the left hand navigation.
1. Click **Create repository**.
1. Select the **nuget (proxy)** recipe.
1. Configure the following:
    - **Name**: `dotnet-chainguard`
    - **Protocol Version**: `NuGet V3`
    - **Proxy - Remote storage**: Add the URL
   `https://libraries.cgr.dev/dotnet/v3/index.json`.
    - **HTTP - Authentication**: Select `Username` as the Authentication type,
   and provide the [username and password values as retrieved with
   chainctl](/chainguard/libraries/introduction/access/).
1. Click **Create repository**.

Create a repository group, or add to an existing repository group:

1. Select **Repository - Repositories** in the left hand navigation.
1. Click **Create repository**.
1. Select the **nuget (group)** recipe.
1. Configure the following:
    - **Name**: `dotnet-all`
    - Under **Group - Member repositories**, move the new repository
   `dotnet-chainguard` to the right to include it in the group. Position
   `dotnet-chainguard` at the top of the list using the arrow controls.

In a typical configuration, the Chainguard repository is placed first so that
packages are retrieved through Chainguard when available. If you are manually
managing fallback, you can configure an additional nuget.org proxy repository
and add it to the group after `dotnet-chainguard`.

### Build tool access

NuGet v3 clients access a Nexus group through its service index, which commonly
has the form `https://repo.example.com/repository/dotnet-all/index.json` (with
`repo.example.com` replaced with the hostname of your repository manager).

See [Configuring your build
tool](/chainguard/libraries/dotnet/build-configuration/#repository-manager) for
information on setting the package source and authenticating to your repository
manager.
