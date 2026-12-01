---
title: "Strong-named assemblies on .NET Framework"
linktitle: ".NET Framework strong names"
description: "Chainguard Libraries for .NET does not support .NET Framework. Learn where .NET Framework rejects public-signed assemblies, and how to get the affected packages from upstream"
type: "article"
date: 2026-12-01T00:00:00+00:00
lastmod: 2026-12-01T00:00:00+00:00
draft: false
tags: ["Chainguard Libraries", ".NET", "NuGet"]
menu:
  docs:
    parent: "dotnet"
    identifier: ".NET Framework Strong Names"
weight: 54
toc: true
---

Chainguard Libraries for .NET supports .NET and .NET Core, with .NET 5 and later as the target. .NET Framework is not supported.

A .NET Framework application can still pick up assemblies that Chainguard built. Many packages include .NET Framework assemblies alongside their .NET assemblies, and Chainguard builds those when those assemblies build on Linux. NuGet also gives a .NET Framework project a package's .NET Standard assemblies when the package has no .NET Framework assemblies. This page explains why some of those assemblies fail to load on .NET Framework.

When Chainguard builds a package from source and the upstream project keeps its strong-name private key private, the Chainguard build is *public-signed*. The assembly carries the upstream public key, so its identity, including the public key token, matches the upstream assembly. The signature block, however, is empty, because only the upstream project holds the private key. When the upstream project publishes its key pair, the Chainguard build is fully signed and this page does not apply.

.NET and .NET Core never validate strong-name signatures, so a public-signed assembly loads like any other assembly, on every operating system. Microsoft supports public-signed assemblies for production use on these runtimes, as described on its [Public Signing](https://github.com/dotnet/runtime/blob/main/docs/project/public-signing.md) page. That support covers loading a public-signed assembly. It does not cover the API or contents of a privately built assembly, so it is not a statement that Microsoft supports Chainguard's builds. What matters is the runtime that loads the assembly, not the package folder it came from: a `netstandard2.0` assembly that a .NET Framework application loads is subject to the .NET Framework behavior below.

## Get affected dependencies from upstream

For a .NET Framework application, get the packages that contain public-signed assemblies from upstream. The upstream assemblies are fully signed and have the same identity as the Chainguard builds, so references and binding redirects keep working.

Neither setup on the [global configuration](/chainguard/libraries/dotnet/global-configuration/) page does this on its own. With the recommended setup, Chainguard's upstream fallback serves a package from nuget.org only when Chainguard does not have it. With manual fallback, the repository group serves Chainguard's copy first, because the nuget.org proxy comes after `dotnet-chainguard` in the same group.

To get the upstream assemblies, set up the nuget.org proxy in your repository manager as a separate repository that is not a member of the group your builds use. Add it to `nuget.config` as its own package source. Then use NuGet [package source mapping](https://learn.microsoft.com/nuget/consume-packages/package-source-mapping) to send each affected package to that source and everything else to the group:

```xml
<configuration>
  <packageSources>
    <clear />
    <add key="organization" value="https://repo.example.com/nuget/dotnet" />
    <add key="nuget-org-proxy" value="https://repo.example.com/nuget/nuget-org" />
  </packageSources>
  <packageSourceMapping>
    <packageSource key="organization">
      <package pattern="*" />
    </packageSource>
    <packageSource key="nuget-org-proxy">
      <package pattern="Newtonsoft.Json" />
    </packageSource>
  </packageSourceMapping>
</configuration>
```

Replace both URLs with the endpoints of your repository manager. An exact package ID takes precedence over `*`, so NuGet restores Newtonsoft.Json from `nuget-org-proxy` and every other package from `organization`. Add one `<package pattern="..." />` entry for each affected package. Packages retrieved from nuget.org do not get Chainguard Repository protections.

Package source mapping requires NuGet 6.0 or later: Visual Studio 2022, the .NET SDK 6.0.100, or `nuget.exe` 6.0.0. It applies to `packages.config` projects as well as `PackageReference` projects. Older tooling, such as Visual Studio 2019 or an older `nuget.exe` on a build agent, ignores the mapping without an error and can restore any package from either source. Use compatible tooling on every developer workstation and build agent.

After you change the source, clear the NuGet global packages folder. NuGet reuses a package that is already in that folder, by ID and version, without checking the source, so a developer who restored Chainguard's build keeps getting it:

```bash
dotnet nuget locals all --clear
```

With `nuget.exe`, run `nuget locals all -clear` instead. A `packages.config` project also keeps a copy of each package in the solution's `packages` folder. Delete the affected package's folder there, for example `packages\Newtonsoft.Json.13.0.4`, and then restore.

## What fails on .NET Framework

.NET Framework 4.x skips strong-name validation for a fully trusted application that loads assemblies from its own directory. This is the *strong-name bypass*, and it is on by default. In that case, which covers most console, Windows Forms, WPF, and Windows service applications, a public-signed assembly loads.

Wherever .NET Framework does validate the signature, a public-signed assembly fails to load. Microsoft supports public-signed assemblies on .NET Framework for debugging and testing only, and lists the known cases on its [Public Signing](https://github.com/dotnet/runtime/blob/main/docs/project/public-signing.md) page.

The following table records what Chainguard observed on Windows Server 2025 with .NET Framework 4.8, using a public-signed build of Newtonsoft.Json 13.0.4 (`net45`) and the upstream assembly from nuget.org as a control. The upstream assembly loaded in every case. The known workarounds are not a support commitment.

| Case | Observed with a public-signed assembly | Known workaround |
|---|---|---|
| Classic ASP.NET (`System.Web`) application, default settings | Fails at application start with HTTP 500 and `FileLoadException` (`0x80131045`), because ASP.NET shadow-copies the `bin` folder by default | [Turn off shadow copying of `bin`](#classic-aspnet-and-shadow-copying) |
| Any other AppDomain with shadow copying turned on, such as a plugin host or a test runner | Fails with `FileLoadException` (`0x80131045`) | Turn off shadow copying in that host |
| ASP.NET precompilation (`aspnet_compiler.exe`, or publishing with precompilation) | Fails with `error ASPCONFIG` and the `0x80131045` message | [Turn off shadow copying of `bin`](#classic-aspnet-and-shadow-copying) |
| Installing in the Global Assembly Cache (GAC), with `gacutil /i` or an installer | Fails with `0x80131045`. Nothing is installed | None. Deploy the assembly with the application instead of in the GAC |
| Native image generation with `ngen.exe` | `ngen install` fails with `Strong name validation failed` (`0x8013141A`) | None. Leave the assembly out of NGen |
| Partially trusted code, such as a sandboxed AppDomain or ASP.NET partial trust (`<trust level="Medium" />`) | Fails with `FileLoadException` (`0x8013141A`) | Run the application in full trust |
| Strong-name bypass turned off, in the application configuration or machine-wide | Fails with `FileLoadException` (`0x8013141A`) | Turn the bypass back on for the application, if your security policy allows it |
| `<NetFx40_LegacySecurityPolicy enabled="true" />` | Loaded for a fully trusted application on a local disk. Microsoft states the assembly may fail to load under this setting. If legacy policy grants the assembly partial trust, the partial trust case applies | Remove the setting, or grant the application full trust |
| SharePoint solutions deployed to the GAC | Not tested by Chainguard. GAC deployment fails as above | None. Get the package from upstream |
| BizTalk Server | Not tested by Chainguard. BizTalk loads assemblies from the GAC, so GAC installation fails as above | None. Get the package from upstream |
| SQL Server CLR integration (SQLCLR) | Not tested by Chainguard. Treat it as affected | None. Get the package from upstream |

Strong-name verification skip entries, created with `sn -Vr`, do not help. With a skip entry for the assembly's public key token, classic ASP.NET, a shadow-copying AppDomain, and the bypass turned off failed with the same errors.

### Error messages

A public-signed assembly that fails validation produces one of these errors:

```output
System.IO.FileLoadException: Could not load file or assembly '<name>, Version=<version>, Culture=neutral, PublicKeyToken=<token>' or one of its dependencies. Strong name signature could not be verified.  The assembly may have been tampered with, or it was delay signed but not fully signed with the correct private key. (Exception from HRESULT: 0x80131045)
```

```output
System.IO.FileLoadException: Could not load file or assembly '<name>, Version=<version>, Culture=neutral, PublicKeyToken=<token>' or one of its dependencies. Strong name validation failed. (Exception from HRESULT: 0x8013141A)
```

## Classic ASP.NET and shadow copying

By default, ASP.NET loads the assemblies in an application's `bin` folder from a copy in `Temporary ASP.NET Files`, and loading from that copy validates the strong-name signature. To load them from `bin` directly, set `shadowCopyBinAssemblies` to `false` in the application's `web.config`:

```xml
<configuration>
  <system.web>
    <hostingEnvironment shadowCopyBinAssemblies="false" />
  </system.web>
</configuration>
```

With this setting, Chainguard's test application loaded the public-signed assembly from `bin`, and `aspnet_compiler.exe` precompiled the application.

With shadow copying off, the IIS worker process keeps the files in `bin` locked while the application runs. To deploy new assemblies, take the application offline first, for example with an `app_offline.htm` file or by stopping its application pool.

## Check whether an assembly is public-signed

Run `sn.exe` with forced verification from a Developer PowerShell for Visual Studio:

```powershell
sn -vf path\to\Assembly.dll
```

For a public-signed assembly, it reports either `Failed to verify assembly -- Strong name validation failed` or `<assembly> is a delay-signed or test-signed assembly`. For a fully signed assembly, it reports that the assembly is valid.

To find the affected packages before an application fails, check every .NET Framework and .NET Standard assembly in the restored packages. The following loop prints the path of each assembly that `sn` reports as public-signed:

```powershell
$packages = "$env:UserProfile\.nuget\packages"
Get-ChildItem -Path $packages -Recurse -Filter *.dll |
  Where-Object { $_.FullName -match '\\lib\\(net[1-4]|netstandard)' } |
  ForEach-Object {
    $output = sn -vf $_.FullName 2>&1 | Out-String
    if ($output -match 'delay-signed or test-signed|Strong name validation failed') {
      $_.FullName
    }
  }
```

For a `packages.config` project, set `$packages` to the solution's `packages` folder. The package ID and version are part of each printed path. Map those packages to the nuget.org source as described in [Get affected dependencies from upstream](#get-affected-dependencies-from-upstream).
