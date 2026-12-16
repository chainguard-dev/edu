---
title: "Chainguard Containers FAQs"
linktitle: "FAQ"
type: "article"
description: "Chainguard container FAQs: why they have zero CVEs, how they compare to DockerHub, what makes them more secure, pricing, and enterprise deployment best practices"
date: 2022-09-01T08:49:31+00:00
lastmod: 2026-12-16T19:32:42+00:00
draft: false
tags: ["Chainguard Containers", "FAQ"]
images: []
weight: 130
toc: true
aliases:
- /chainguard/chainguard-images/faq/
- /chainguard/containers/faq/
- /chainguard/chainguard-images/about/can-anybody-build-containers/
- /chainguard/containers/about/can-anybody-build-containers/
- /chainguard/containers/concepts/can-anybody-build-containers/
---

Learn answers to your questions about [Chainguard Containers](https://www.chainguard.dev/chainguard-images). Chainguard provides container images designed with security as the primary focus, featuring zero known CVEs, minimal attack surface, and built-in SBOMs for every image.

## Which Linux distribution is used as base for Chainguard Containers?

Chainguard's container images are based on [Wolfi](/open-source/wolfi/), a Linux _undistro_ we built specifically to address software supply chain security issues. We call it an undistro because it doesn't contain certain software you'd normally find in a traditional Linux distribution such as Debian or Alpine. Wolfi is a minimal Linux distribution designed specifically to be used as a base for stripped-down container images.

## How do Chainguard's container images relate to the Google distroless container images? {#how-do-chainguard-containers-relate-to-the-google-distroless-container-images}

The [Google distroless](https://github.com/GoogleContainerTools/distroless) images follow a similar philosophy to many of our images: they are minimal images that don't include package managers or shells. The main difference is in the implementation. The Google distroless images are built with [Bazel](https://bazel.build) and based on the Debian distribution, whereas our images are built with [apko](/open-source/build-tools/apko/) and based on [Wolfi](/open-source/wolfi/). We believe our approach is more maintainable and extensible.

## Which images are available?

There are currently more than 3,000 Chainguard Containers available. Which ones you can use depends on your plan: Starter (free), Team, or Enterprise. For how the plans differ, refer to the [next question](#what-options-do-i-have-to-use-chainguard-containers).

Chainguard's container images are primarily available from [the Chainguard registry](/chainguard/containers/registry/overview/), but a selection of Free images is also available on [Docker Hub](https://hub.docker.com/u/chainguard). You can find the complete list of available Chainguard Containers in our public [Containers Directory](https://images.chainguard.dev/) or within the [Chainguard Console](https://console.chainguard.dev/).

## What options do I have to use Chainguard Containers?

Chainguard offers three plans for Chainguard Containers: Chainguard Starter is free, Chainguard Team is a paid self-serve plan, and Enterprise plans are set by contract.

| | Starter | Team | Enterprise |
| --- | --- | --- | --- |
| Price | Free, no credit card, no end date | $500 a month | [Contact us](https://www.chainguard.dev/contact) |
| Images | 5 images of your choice, all supported versions | Your 5 images, plus every other application, base, and AI image at its latest build | Catalog or Per-Image licensing, including FIPS, DevTools, and commercial images |
| Support | Community | Tickets during business hours | Contractual SLAs and support |

For the full limits of Starter and Team, refer to [Chainguard self-serve plans](/get-started/plan-types/self-serve-plans/). For what Enterprise includes, refer to [Chainguard Enterprise plan](/get-started/plan-types/enterprise-plan/). For prices, refer to the [Chainguard pricing page](https://www.chainguard.dev/pricing).

## Are Chainguard's container images available on Docker Hub? {#are-chainguard-containers-available-on-docker-hub}

Yes, Chainguard Free Container images are available on [Docker Hub](https://hub.docker.com/u/chainguard?utm_source=academy&utm_medium=referral&utm_campaign=FY25-DockerHub-Orgprofile). As a Docker Verified Publisher, Chainguard has met Docker's stringent standards for security, quality, and transparency. This status signifies that our container images are trusted, reliable, and have undergone rigorous verification processes. To use Production Containers, pull them from [Chainguard's registry](/chainguard/containers/registry/overview/).

## What is an SBOM and why is it important?

An SBOM is a Software Bill of Materials, which is a list containing detailed information about all software that is included within a software artifact, whether it's an application, a container image, or a physical appliance.

SBOMs provide visibility into the software you depend on. They can allow automated systems to quickly identify issues such as unpatched vulnerabilities, since SBOMs typically include the version of each dependency listed.

## Who maintains Chainguard Containers?

[Chainguard Containers](https://www.chainguard.dev/chainguard-images) is officially maintained by [Chainguard](https://chainguard.dev) engineers.

## Can anybody build Chainguard Containers themselves?

Yes. Chainguard builds from open source, and the tools it uses to build packages and containers are freely available in [Wolfi](https://github.com/wolfi-dev). What's hard to reproduce is the scale.

Before Chainguard adds a container, it reviews the upstream source: whether the project is actively maintained, whether it builds from source, and whether its license permits Chainguard to use and distribute it. Getting a complicated project to build the first time can take days or weeks. Once it builds, the [Chainguard Factory](/platform/factory/what-is-factory/) rebuilds it automatically every time that project tags a release.

In a do-it-yourself pipeline, the rebuilding falls to a person, usually a project maintainer or a security engineer. Doing it for every image on every upstream release is where most teams run out of hours.

## How often are Chainguard's container images updated? {#how-often-are-chainguard-containers-updated}

Our container images are rebuilt every night to ensure that new package versions and security updates in upstream Wolfi are quickly applied.

## Can I replace my current base image with a Chainguard Container and have it work out of the box?

Chainguard's container images are designed to be minimal, and many of them don't come with a package manager. Depending on your stack and specific dependencies, you may need to include additional software by combining `-dev` container images and our [distroless](/chainguard/containers/concepts/getting-started-distroless/) images in a multi-stage Docker build.

## What packages are available in Chainguard Containers?

Chainguard's container images only contain packages that come from the [Wolfi Project](https://github.com/wolfi-dev) or those that are built and maintained internally by Chainguard.

Since March 2024, Chainguard has maintained one version of each Wolfi package at a time. These track the latest version of the upstream software in the package. Chainguard has ended patch support for previous versions of packages in Wolfi. Existing packages remain in Wolfi and you may continue to use them, but be aware that older packages no longer receive updates and accrue vulnerabilities over time. The tools we use to build packages and images remain freely available and open source in [Wolfi](https://github.com/wolfi-dev).

This change ensures that Chainguard can provide the most up-to-date patches to all packages for our customers. Note that specific package versions can be made available in Production containers. If you have a request for a specific package version, [contact us](https://www.chainguard.dev/contact?utm=docs).

## How do I add packages to a Chainguard Container?

{{< blurb/why_ca >}}

## What does Chainguard do when a CVE is published, but a patch is not available from the owner of the OSS code?

Chainguard investigates the CVE and marks relevant images as affected or not. If Chainguard can identify a patch that's unreleased, Chainguard may apply a patch before it lands upstream. In either case, when the patch lands upstream, Chainguard picks it up and rolls it out.

## Why are some CVEs persistent in select Chainguard Containers?

There are several Chainguard Containers container images--such as Druid and Spark--with a notable number of CVEs that are marked `pending-upstream-fix.` The reasons that these CVEs can't be remediated by standard engineering procedures include: some vulnerabilities can only be patched through major version upgrades, which often break compatibility through broken builds or tests; many of these CVEs (over fifty percent by one internal Chainguard analysis) stem from "shaded" JARs, JAR files that bundle their dependencies internally; and a small portion of these CVEs have no fix available. The Chainguard engineering team continually investigates new approaches to fixing these persistent CVEs.

## I added software on top of one of Chainguard's base container images, why are there CVEs?

Chainguard is not responsible for CVEs in software you add on top of base images.

## Do I need to authenticate into Chainguard to use Chainguard Containers?

Logging in is optional if you are only using Free containers. That being said, there are benefits for all users who authenticate to Chainguard's registry, as Chainguard provides notifications of breaking changes and critical security updates.

To learn how to authenticate into Chainguard's registry, you can review our [authentication documentation](/chainguard/containers/registry/authenticating/) . You can read more about the thought process behind authentication in our blog post, [Scaling Chainguard Containers with a growing catalog and proactive security updates](https://www.chainguard.dev/unchained/scaling-chainguard-images-with-a-growing-catalog-and-proactive-security-updates).

## Is Chainguard FedRAMP certified?

You need to ingest Chainguard Containers into an image repository within your FedRAMP boundary. Your repository requires FedRAMP but Chainguard does not since we're outside the boundary. [Reach out](https://www.chainguard.dev/contact?utm=docs) if you need more details.

## Will Chainguard Containers run alongside eBPF agents or sensors? Will there be any issues?

Chainguard containers are [OCI](https://opencontainers.org/) containers. eBPF operates at the kernel-level at runtime. This means an eBPF agent or sensor doesn't affect Chainguard Containers, and vice versa.
