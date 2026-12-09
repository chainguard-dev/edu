---
title : "Overview of Chainguard Repository"
linktitle: "Chainguard Repository overview"
aliases:
- /chainguard/administration/policies/
- /platform/administration/policies/
lead: "The Chainguard Repository is a single, policy-aware endpoint for all artifacts that Chainguard builds and distributes — libraries, containers, VMs, and OS."
description: "Chainguard Repository overview"
type: "article"
date: 2026-03-16T08:48:23+00:00
lastmod: 2026-12-07T19:30:29+00:00
draft: false
weight: 10
---

The Chainguard Repository is a single, policy-managed experience for pulling artifacts that Chainguard either builds or distributes. It gives your organization one place to pull open source artifacts, configure security policies that govern how they are consumed, and monitor coverage and policy enforcement across your environment.

All artifacts served through the Chainguard Repository are either rebuilt by Chainguard from verifiable source in a SLSA L3-compliant build environment, or served from upstream registries after they pass malware and greyware scanning and your organization's policies. As Chainguard builds more artifacts from source, your organization's risk shrinks automatically without any changes to your configuration or developer workflows.

## Artifact types

As of this writing, the Chainguard Repository contains the following artifact types:

| Artifact type | Description |
| ----- | ----- |
| [Chainguard Libraries for JavaScript](/chainguard/libraries/javascript/overview/) | Open source language dependencies rebuilt from source for JavaScript (npm). |
| [Chainguard Libraries for Java](/chainguard/libraries/java/overview/) | Open source language dependencies rebuilt from source for Java (Maven). |
| [Chainguard Libraries for Python](/chainguard/libraries/python/overview/) | Open source language dependencies rebuilt from source for Python (PyPI). |
| [Chainguard Libraries for Go](/chainguard/libraries/go/overview/) | Open source language dependencies rebuilt from source for Go (Go modules). |
| [Chainguard Libraries for .NET](/chainguard/libraries/dotnet/overview/) | Open source language dependencies rebuilt from source for .NET (NuGet). |

## Endpoints

Each artifact type is accessible via its own endpoint:

| Artifact type | Endpoint |
| ----- | ----- |
| Libraries for [JavaScript](/chainguard/libraries/javascript/overview/) | `https://libraries.cgr.dev/javascript/` |
| Libraries for [Java](/chainguard/libraries/java/overview/) | `https://libraries.cgr.dev/java/` |
| Libraries for [Python](/chainguard/libraries/python/overview/) | `https://libraries.cgr.dev/python/` |
| Libraries for [Go](/chainguard/libraries/go/overview/) | `https://libraries.cgr.dev/go/` |
| Libraries for [.NET](/chainguard/libraries/dotnet/overview/) | `https://libraries.cgr.dev/dotnet/` |

These endpoints are your organization's default repository. You can also
create named repositories, each with its own URL and upstream fallback
setting. Repositories are in beta; refer to
[Repositories](/chainguard/libraries/repositories/overview/).

See each artifact type's documentation for authentication and configuration details.

## Policies for Chainguard Libraries

The Chainguard Repository includes a policy engine that lets you define rules governing which artifacts can be consumed and under what conditions. Policies can be configured in the Chainguard Console or with `chainctl`, and are enforced automatically across your environment.

For language dependencies, policies apply to both Chainguard-built packages and upstream packages served through upstream fallback, which is governed by malware scanning and policies. Available policies include:

* **Upstream fallback**: Control whether packages not yet built by Chainguard can be served from the upstream registry. New Libraries entitlements have upstream fallback on by default.
* **Cooldown**: Block newly published package versions for a defined period before they can be pulled, giving the security community time to detect threats. The cooldown only applies when upstream fallback is enabled. It then applies to Chainguard-built and upstream packages alike, to prevent dependency resolution errors. The cooldown defaults to 7 days, and your plan sets the range you can configure, as described in [Cooldown limits by plan](/chainguard/chainguard-repository/library-policies/#cooldown-limits-by-plan).

Chainguard scans every package for [malware and greyware](/chainguard/libraries/introduction/overview/#malware-and-greyware-detection) before building it from source or serving it through upstream fallback. Chainguard blocks packages with a known public malware identifier and packages its own source code scanning finds unsafe.

> **Note**: Malware and greyware scanning applies to every package, Chainguard-built and upstream, which addresses the primary risk a cooldown period is meant to mitigate. A cooldown period can still add a small buffer against issues the broader community surfaces after publication and applies to Chainguard-built and upstream packages alike, but it also adds operational complexity and can introduce breakage. Choose a cooldown policy based on your own risk tolerance and priorities.

Refer to [Libraries policies](/chainguard/chainguard-repository/library-policies/) for more information.

## Policies for Chainguard Containers

As with Libraries, you can also set policies for Chainguard Containers to define rules governing which container images can be consumed and under what conditions. Policies can be configured in the Chainguard Console or with `chainctl`, and are enforced automatically across your environment.

Available policies include:

* **cooldown**: Block newly published container image versions for a defined period before they can be pulled, giving the security community time to detect threats. The cooldown is configurable (0 to 3650 days) with a default of 7 days. It is applied globally across all packages to prevent dependency resolution errors.
* **no-eol**: Prevent end-of-life container images from being used.
* **support-window**: Requires an image's primary package to have a minimum remaining support period, measured as the span between the package's release date and its EOL date. An image is allowed when that span is greater than or equal to the configured number of months, or when the package has no recorded EOL date.

> **Note**: Chainguard recommends a 7-day cooldown when enabling upstream fallback, to block a large share of malicious packages identified shortly after publication. Shorter cooldown periods increase the risk of pulling malicious or compromised upstream packages before the broader ecosystem can detect and report them.

The packages that make up Chainguard Containers are checked against public malware identifier feeds, and any package with a known malware identifier is remediated before being used in any image.

Refer to [Container pull policies](/chainguard/chainguard-repository/container-policies/) for more information.

## Management

The Chainguard Console and `chainctl` can be used for configuring and managing policies across your organization. Learn more in [Using the Chainguard Console](/platform/console/images-directory/) and [Get started with chainctl](/get-started/getting-started-with-chainctl/).

Access the Console at [console.chainguard.dev](https://console.chainguard.dev).

## Learn more

* [Chainguard Libraries for JavaScript](/chainguard/libraries/javascript/overview/)
* [Chainguard Libraries for Java](/chainguard/libraries/java/overview/)
* [Chainguard Libraries for Python](/chainguard/libraries/python/overview/)
* [Chainguard Libraries for Go](/chainguard/libraries/go/overview/)
* [Chainguard Libraries for .NET](/chainguard/libraries/dotnet/overview/)
