---
title: "Migrating a .NET project to Chainguard Libraries"
type: "article"
linktitle: "Migrate to Chainguard"
description: "How to migrate an existing .NET project to pull dependencies from Chainguard Libraries"
date: 2026-09-23T00:00:00+00:00
lastmod: 2026-12-15T15:50:34+00:00
tags: ["Chainguard Libraries", ".NET"]
menu:
  docs:
    parent: dotnet
    identifier: .NET Migration
weight: 56
toc: true
---

Chainguard Libraries for .NET provides a registry of NuGet packages that have been scanned for malware and are subject to configurable policies. Switching an existing project requires only a registry configuration change – no changes to your application code or dependency versions.

This guide walks through migrating an existing .NET project to Chainguard Libraries, covering the two most common setups:

- **Direct access**: Your build tool connects directly to libraries.cgr.dev. This option is faster for initial evaluation and smaller-scale setups.
- **Repository manager**: Your build tool connects to a repository manager, which proxies requests to Chainguard Libraries. This option is recommended for teams and organizations.

To follow along with a ready-made project instead of your own, use the [Chainguard Libraries for .NET demo repository](https://github.com/chainguard-demo/chainguard-libraries-dotnet). It provides an ASP.NET Core banking application that pulls its NuGet dependencies from Chainguard Libraries, along with a `tools` directory of configuration and `chainctl` examples for direct access and repository managers.

## Prerequisites

Before getting started, you need:

- A .NET project with a .csproj file
- The .NET SDK
    - If you are using macOS, install the .NET SDK with Homebrew: `brew install --cask dotnet-sdk`
- `chainctl` installed and authenticated
- An [entitlement to Chainguard Libraries for .NET](#entitlement)
- A [pull token for Chainguard Libraries for .NET](#create-a-pull-token)

### Entitlement

To use Chainguard Libraries for .NET, your organization must be entitled to the .NET ecosystem. To add an entitlement, contact your Chainguard account team.

You do not need to manually enable upstream fallback for .NET; the entitlement for .NET automatically includes Chainguard protections for upstream artifacts.

You can configure a cooldown policy once your organization is entitled to .NET. For example, to create and enforce a policy for a 14-day cooldown:

```bash
chainctl libraries policy create --name=dotnet-cooldown-14d --cooldown-days=14
chainctl libraries policy enable dotnet-cooldown-14d --ecosystem=DOTNET --mode=ENFORCE
```

These commands are for the Enterprise plan. On the Starter and Team plans, use `chainctl policy` with `--resource-type=DotNet`, as described in [Manage policies on the Starter and Team plans](/chainguard/chainguard-repository/library-policies/#manage-policies-on-the-starter-and-team-plans).

It can take up to 30 minutes for configured policies to take effect. Learn more about cooldown and other policies in the [Libraries policies documentation](/chainguard/chainguard-repository/library-policies/).

### Create a pull token

Create a pull token for the .NET repository:

```bash
chainctl auth pull-token --repository=dotnet --ttl=8670h
```

The command returns a username and password. Use these values to authenticate NuGet to Chainguard Libraries.

> **Note**: Do not commit the credentials to source control. Keep `nuget.config` out of the repository when it contains literal credentials, or generate it at build time from secrets stored in your CI/CD system. For shared environments, use a dedicated machine identity or service account instead of a personal token when available.

## Step 1: Configure authentication and registry

Choose the setup that matches your organization. With direct access, your build tool connects to libraries.cgr.dev. With a repository manager, your build tool connects to a proxy that you configure to fetch from Chainguard Libraries.

For example `nuget.config` files and `chainctl` commands covering both setups, see the [`tools` directory in the .NET demo repository](https://github.com/chainguard-demo/chainguard-libraries-dotnet/tree/main/tools).

{{< tabs label="Access method for configuring authentication and registry" >}}

{{% tab title="Direct access" %}}

NuGet reads package sources from `nuget.config` files at the project, solution, user, and machine levels. Before changing the configuration, list the sources currently in use:

```bash
dotnet nuget list source
```

Edit or create a file named `nuget.config` in the project directory, alongside the `.csproj` file. Replace its contents with the following configuration, replacing `[[IDENTITY_ID]]` and `[[PULL_TOKEN]]` with your pull token's username and password:

```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <packageSources>
    <clear />
    <add key="chainguard" value="https://libraries.cgr.dev/dotnet/v3/index.json" />
  </packageSources>
  <packageSourceCredentials>
    <chainguard>
      <add key="Username" value="[[IDENTITY_ID]]" />
      <add key="ClearTextPassword" value="[[PULL_TOKEN]]" />
    </chainguard>
  </packageSourceCredentials>
</configuration>
```

The `<clear />` element removes previously configured package sources, including `nuget.org`. This prevents NuGet from silently falling back to `nuget.org`.

Confirm the active sources:

```bash
dotnet nuget list source
```

The expected output shows Chainguard as enabled:

```output
Registered Sources:
  1.  chainguard [Enabled]
      https://libraries.cgr.dev/dotnet/v3/index.json
```

{{% /tab %}}

{{% tab title="Repository manager" %}}

Before you configure your project, set up your repository manager to proxy Chainguard Libraries for .NET. Follow the [global configuration guide](/chainguard/libraries/dotnet/global-configuration/) to add Chainguard Libraries as an upstream source. Once the repository manager is configured, point your project at its URL instead of libraries.cgr.dev.

From the project directory, create a NuGet configuration file:

```bash
dotnet new nugetconfig
```

Replace its contents with the following configuration, substituting your repository manager URL and replacing `[[REPOSITORY_MANAGER_USERNAME]]` and `[[REPOSITORY_MANAGER_PASSWORD]]` with your repository manager credentials:

```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <packageSources>
    <clear />
    <add key="organization" value="https://repo.example.com/nuget/dotnet" />
  </packageSources>
  <packageSourceCredentials>
    <organization>
      <add key="Username" value="[[REPOSITORY_MANAGER_USERNAME]]" />
      <add key="ClearTextPassword" value="[[REPOSITORY_MANAGER_PASSWORD]]" />
    </organization>
  </packageSourceCredentials>
</configuration>
```

Authenticate with your repository manager credentials, not your Chainguard pull token. The pull token authenticates the repository manager to Chainguard; it does not authenticate individual build tools to the repository manager.

The `<clear />` element removes previously configured package sources, including `nuget.org`. This prevents NuGet from silently falling back to `nuget.org`.

Confirm the active sources:

```bash
dotnet nuget list source
```

The expected output shows your repository manager as enabled:

```output
Registered Sources:
  1.  organization [Enabled]
      https://repo.example.com/nuget/dotnet
```

{{% /tab %}}

{{< /tabs >}}

## Step 2: Clear caches, restore, and build

Because packages have previously been served from upstream, you must clear the NuGet HTTP cache and restore:

```bash
dotnet nuget locals http-cache --clear
dotnet restore --force --no-cache --verbosity normal
```

The output should include requests to the Chainguard endpoint. If you configured access through a repository manager, the output shows your repository manager URL instead. If the URL or credentials are incorrect, `restore` fails instead of using a cached package. Common errors include `NU1301`, `NU1101`, and `HTTP 401` responses.

After restoring, build your project:

```bash
dotnet build
```

## Step 3: Verify your libraries

Inspect the project assets file to confirm that your project is using Chainguard Libraries:

```bash
dotnet nuget list source
```

The expected output includes the Chainguard endpoint:

```output
      "sources": {
        "https://libraries.cgr.dev/dotnet/v3/index.json": {}
```

If you configured access through a repository manager, the `sources` entry shows your repository manager URL instead of `libraries.cgr.dev`, and must not contain `nuget.org`.
