---
title: "Chainguard Libraries for .NET overview"
linktitle: ".NET overview"
description: "Learn about Chainguard Libraries for .NET, providing enhanced security for NuGet dependencies"
type: "article"
date: 2026-09-23T00:00:00+00:00
lastmod: 2026-12-01T00:00:00+00:00
draft: false
tags: ["Chainguard Libraries", ".NET", "NuGet"]
menu:
  docs:
    parent: "dotnet"
weight: 51
toc: true
---

Chainguard Libraries for .NET provides a secure source for your open source NuGet dependencies. [The NuGet Gallery](https://www.nuget.org/) is the primary public registry for .NET packages, but packages from public registries can expose applications and build pipelines to malicious or compromised code. Chainguard addresses these supply chain risks through the [Chainguard Repository](/chainguard/chainguard-repository/overview/) by applying malware and greyware scanning, organization-defined policies, and additional security controls before packages are made available. The Chainguard Repository provides a single endpoint for package retrieval.

In combination with third-party software repository managers, you can use Chainguard Libraries for .NET as a secure source of truth for your .NET development and build processes.

{{< beta feature="Chainguard Libraries for .NET" enroll="true" >}}

## Runtime requirements

The runtime requirements for .NET artifacts available from Chainguard Libraries for .NET are identical to the requirements of the original upstream project.

Chainguard Libraries for .NET supports .NET and .NET Core, with .NET 5 and later as the target. .NET Framework is not supported. A .NET Framework application can still pick up assemblies that Chainguard built, and some of them fail to load there. Refer to [Strong-named assemblies on .NET Framework](/chainguard/libraries/dotnet/net-framework-strong-names/) for the affected cases and how to get those packages from upstream.

## Technical details

You must use the username and password [retrieved with chainctl](/chainguard/libraries/introduction/access/) to access the Chainguard Libraries for .NET repository.

The URL for the repository is: `https://libraries.cgr.dev/dotnet/`.

## View packages blocked due to malware

Chainguard’s source code and maintainer behavior scanning identifies and blocks malware and greyware packages in Chainguard Libraries via the [Chainguard Repository](/chainguard/chainguard-repository/overview/). You can get a list of blocked packages via `chainctl` or the API. Refer to the [Libraries Overview page](/chainguard/libraries/introduction/overview/#malware-and-greyware-detection) for more information.

## Upstream fallback

[Upstream fallback](/chainguard/libraries/introduction/#upstream-fallback-and-controls) is enabled by default for Chainguard Libraries for .NET. The .NET endpoint serves eligible versions from upstream under Chainguard security controls.

Upstream fallback does not make Chainguard Libraries a complete mirror of the upstream registry. An artifact or version may be unavailable because it is inside the cooldown window or is blocked by Chainguard or your organization’s policies.
