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
lastmod: 2026-12-17T20:41:06+00:00
draft: false
weight: 10
---

The Chainguard Repository is a single, policy-managed experience for pulling artifacts that Chainguard either builds or distributes. It gives your organization one place to pull open source artifacts, configure security policies that govern how they are consumed, and monitor coverage and policy enforcement across your environment.

All artifacts served through the Chainguard Repository are either rebuilt by Chainguard from verifiable source in a SLSA L3-compliant build environment, or sourced from upstream public registries with configurable policy controls. As Chainguard builds more artifacts from source, your organization's risk shrinks automatically without any changes to your configuration or developer workflows.

## Artifact types

As of this writing, the Chainguard Repository contains the following artifact types:

| Artifact type | Description |
| ----- | ----- |
| [Chainguard Libraries for JavaScript](/chainguard/libraries/javascript/overview/) | Open source language dependencies rebuilt from source for JavaScript (npm). |
| [Chainguard Libraries for Java](/chainguard/libraries/java/overview/) | Open source language dependencies rebuilt from source for Java (Maven). |
| [Chainguard Libraries for Python](/chainguard/libraries/python/overview/) | Open source language dependencies rebuilt from source for Python (PyPI). |
| [Chainguard Libraries for Go](/chainguard/libraries/go/overview/) | Open source language dependencies rebuilt from source for Go. |
| [Chainguard Libraries for .NET](/chainguard/libraries/dotnet/overview/) | Open source language dependencies rebuilt from source for .NET (NuGet). |
| [Private Library Uploads](/chainguard/chainguard-repository/private-library-uploads/) (beta) | Java, .NET, Go, Python, and JavaScript packages that your organization builds and uploads. |
| [Private Image Uploads](/chainguard/chainguard-repository/private-image-uploads/) (beta) | Container images that your organization builds and pushes to its own private registry. |

## Endpoints

Each artifact type is accessible via its own endpoint:

| Artifact type | Endpoint |
| ----- | ----- |
| Libraries for [JavaScript](/chainguard/libraries/javascript/overview/) | `https://libraries.cgr.dev/javascript/` |
| Libraries for [Java](/chainguard/libraries/java/overview/) | `https://libraries.cgr.dev/java/` |
| Libraries for [Python](/chainguard/libraries/python/overview/) | `https://libraries.cgr.dev/python/` |
| Libraries for [Go](/chainguard/libraries/go/overview/) | `https://libraries.cgr.dev/go/` |
| Libraries for [.NET](/chainguard/libraries/dotnet/overview/) | `https://libraries.cgr.dev/dotnet/` |
| [Private Library Uploads](/chainguard/chainguard-repository/private-library-uploads/) (beta) | The Libraries endpoint for each ecosystem |
| [Private Image Uploads](/chainguard/chainguard-repository/private-image-uploads/) (beta) | `cgruser.dev/[[ORGANIZATION_ID]]/` |

The Libraries endpoints are your organization's default repository. You can
also create named repositories, each with its own URL and upstream fallback
setting. Repositories are in beta; refer to
[Repositories](/chainguard/libraries/repositories/overview/).

See each artifact type's documentation for authentication and configuration details.

## Private Image Uploads

Chainguard Repository can also store the container images your organization builds. Private Image Uploads, in beta, gives your organization a private registry at `cgruser.dev/[[ORGANIZATION_ID]]/` that you push to and pull from with your Chainguard login. Refer to [Private Image Uploads](/chainguard/chainguard-repository/private-image-uploads/).

## Private Library Uploads

Chainguard Repository can also store the language packages your organization builds. With Private Library Uploads, in beta, you upload Java, .NET, Go, Python, and JavaScript packages with your ecosystem's own tools and install them from the same Libraries endpoint as your open source dependencies. Refer to [Private Library Uploads](/chainguard/chainguard-repository/private-library-uploads/).

## Policies for Chainguard Libraries

The Chainguard Repository includes a policy engine that lets you define rules governing which artifacts can be consumed and under what conditions. Policies can be configured in the Chainguard Console or with `chainctl`, and are enforced automatically across your environment.

For language dependencies, policies apply to both Chainguard-built packages and upstream packages served via the policy-governed fallback to public registries. Available policies include:

* **Upstream fallback**: Control whether packages not yet built by Chainguard can be sourced from the upstream public registry. New Libraries entitlements have upstream fallback on by default.
* **Cooldown**: Block newly published package versions for a defined period before they can be pulled, giving the security community time to detect threats. The cooldown only applies when upstream fallback is enabled. It then applies to Chainguard-built and upstream packages alike, to prevent dependency resolution errors. The cooldown defaults to 7 days, and your plan sets the range you can configure, as described in [Cooldown limits by plan](/chainguard/chainguard-repository/library-policies/#cooldown-limits-by-plan).

All upstream packages are checked against public malware identifier feeds, and any package with a known malware idenitifier is blocked before being served.

> **Note**: With fallback enabled, Chainguard's malware and greyware scanning covers upstream packages, which addresses the primary risk a cooldown period is meant to mitigate. A cooldown period can still add a small buffer against issues the broader community surfaces after publication and applies to Chainguard-built and upstream packages alike, but it also adds operational complexity and can introduce breakage. Choose a cooldown policy based on your own risk tolerance and priorities.

Refer to [Libraries policies](/chainguard/chainguard-repository/library-policies/) for more information.

## Policies for Chainguard Containers

As with Libraries, you can also set policies for Chainguard Containers to define rules governing which container images can be consumed and under what conditions. Policies can be configured in the Chainguard Console or with `chainctl`, and are enforced automatically across your environment.

Available policies include:

* **cooldown**: Block newly published container image versions for a defined period before they can be pulled, giving the security community time to detect threats. The cooldown is configurable (1 to 365 days on the Enterprise plan) with a default of 7 days. It is applied globally across all packages to prevent dependency resolution errors.
    * Note that Chainguard Starter accounts cannot change the default cooldown value. Chainguard Team accounts can configure the cooldown between 0 and 7 days.
* **no-eol**: Prevent end-of-life container images from being used.
* **support-window**: Requires an image's primary package to have a minimum remaining support period, measured as the span between the package's release date and its EOL date. An image is allowed when that span is greater than or equal to the configured number of months, or when the package has no recorded EOL date.

> **Note**: Chainguard recommends a 7-day cooldown when enabling upstream fallback, to block a large share of malicious packages identified shortly after publication. Shorter cooldown periods increase the risk of pulling malicious or compromised upstream packages before the broader ecosystem can detect and report them.

The packages that make up Chainguard Containers are checked against public malware identifier feeds, and any package with a known malware identifier is remediated before being used in any image.

Refer to [Container pull policies](/chainguard/chainguard-repository/container-policies/) for more information.

## Management

You can manage policies across your organization in the Chainguard Console or with `chainctl`. In the Console, the **Repositories** page has three tabs:

* **Policies**: Create, enable, and disable policies, and change their settings.
* **Overrides**: Create and delete overrides, which let one artifact through one policy.
* **Activities**: Review the decisions your policies made, including what a policy in dry run or preview mode would have blocked.

{{< beta feature="Managing policies in the Chainguard Console" >}}

For steps in both tools, refer to [Container pull policies](/chainguard/chainguard-repository/container-policies/) and [Chainguard Libraries policies](/chainguard/chainguard-repository/library-policies/). To get started with `chainctl`, refer to [Get started with chainctl](/get-started/getting-started-with-chainctl/).

Access the Console at [console.chainguard.dev](https://console.chainguard.dev).

## Learn more

* [Chainguard Libraries for JavaScript](/chainguard/libraries/javascript/overview/)
* [Chainguard Libraries for Java](/chainguard/libraries/java/overview/)
* [Chainguard Libraries for Python](/chainguard/libraries/python/overview/)
* [Private Image Uploads](/chainguard/chainguard-repository/private-image-uploads/)
* [Private Library Uploads](/chainguard/chainguard-repository/private-library-uploads/)
