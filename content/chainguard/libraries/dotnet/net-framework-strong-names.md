---
title: "Strong-named assemblies on .NET Framework"
linktitle: ".NET Framework strong names"
description: "Learn why .NET Framework is not supported by Chainguard Libraries for .NET, where .NET Framework rejects the public-signed assemblies a .NET Framework application can still pick up, and how to get those dependencies from upstream"
type: "article"
date: 2026-12-01T00:00:00+00:00
lastmod: 2026-12-01T00:00:00+00:00
draft: false
tags: ["Chainguard Libraries", ".NET", "NuGet"]
menu:
  docs:
    parent: "dotnet"
weight: 54
toc: true
---

Chainguard Libraries for .NET supports .NET and .NET Core, with .NET 5 and later as the target. .NET Framework is not supported.

A .NET Framework application can still pick up assemblies that Chainguard built. Many packages include .NET Framework assemblies alongside their .NET assemblies, and Chainguard builds those when they build on Linux. NuGet also gives a .NET Framework project a package's .NET Standard assemblies when the package has no .NET Framework assemblies. This page explains why some of those assemblies fail to load on .NET Framework.

When Chainguard builds a package from source and the upstream project keeps its strong-name private key private, the Chainguard build is *public-signed*. The assembly carries the upstream public key, so its identity, including the public key token, matches the upstream assembly. The signature block, however, is empty, because only the upstream project holds the private key. When the upstream project publishes its key pair, the Chainguard build is fully signed and this page does not apply.

.NET and .NET Core never validate strong-name signatures, so a public-signed assembly loads like any other assembly, on every operating system. Microsoft supports public-signed assemblies for production use on these runtimes, as described on its [Public Signing](https://github.com/dotnet/runtime/blob/main/docs/project/public-signing.md) page. What matters is the runtime that loads the assembly, not the package folder it came from: a `netstandard2.0` assembly that a .NET Framework application loads is subject to the .NET Framework behavior below.

## Get affected dependencies from upstream

For a .NET Framework application, get the packages that contain public-signed assemblies from upstream. The upstream assemblies are fully signed and have the same identity as the Chainguard builds, so references and binding redirects keep working.

Your repository manager decides where each package comes from. The [global configuration](/chainguard/libraries/dotnet/global-configuration/) page describes a nuget.org proxy that you can add after the Chainguard repository when you manage fallback yourself, and NuGet [package source mapping](https://learn.microsoft.com/nuget/consume-packages/package-source-mapping) can route individual packages to it. Packages retrieved directly from nuget.org do not get Chainguard Repository protections.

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

```
System.IO.FileLoadException: Could not load file or assembly '<name>, Version=<version>, Culture=neutral, PublicKeyToken=<token>' or one of its dependencies. Strong name signature could not be verified.  The assembly may have been tampered with, or it was delay signed but not fully signed with the correct private key. (Exception from HRESULT: 0x80131045)
```

```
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

Run `sn.exe` with forced verification from a Visual Studio Developer Command Prompt:

```sh
sn -vf path\to\Assembly.dll
```

For a public-signed assembly, it reports `Failed to verify assembly -- Strong name validation failed`. For a fully signed assembly, it reports that the assembly is valid.
