---
title: "What is Chainguard?"
linktitle: "What is Chainguard?"
lead: "A high-level introduction to Chainguard: the problem it solves, the products it offers, and what makes them different."
description: "An overview of Chainguard: its mission to be the secure source for open source, its products (Containers, Libraries, and OS), and the Factory that builds them."
type: "article"
date: 2026-07-23T00:00:00+00:00
lastmod: 2026-12-09T16:18:42+00:00
draft: false
tags: ["Getting Started"]
images: []
weight: 10
---

Nearly every modern application is built on open source software. That software is powerful, but it arrives with problems: vulnerabilities (including publicly disclosed CVEs), unpatched dependencies, unclear provenance, and the constant work of keeping it all up to date. Tracking and fixing these issues across a large codebase consumes engineering time that could go toward building products.

Chainguard's mission is to be the secure source for open source. Rather than leaving you to patch and harden open source software yourself, Chainguard rebuilds it from source in a hardened build environment, keeps it continuously updated, and distributes it with the metadata you need to verify what you're running. The result is software that carries low-to-no known CVEs and requires far less remediation work from your team.

## What Chainguard offers

Chainguard rebuilds open source software into products you can adopt directly, depending on how you consume dependencies:

- **[Chainguard Containers](/chainguard/containers/overview/)** is a collection of minimal, hardened container images. Following a distroless philosophy, each image includes only your application and its essential runtime dependencies, minimizing the overall attack surface. This minimalism is a large part of why they carry [low-to-no CVEs](/chainguard/containers/concepts/zerocve/).
- **[Chainguard Libraries](/chainguard/libraries/introduction/overview/)** bring the same approach to language dependencies. They're drop-in replacements for open source packages in the Java, Python, JavaScript, Go, and .NET ecosystems, screened for malware and continuously monitored. Chainguard rebuilds the Java, Python, and JavaScript packages from verified sources.

You pull Chainguard Containers and Libraries from a single, policy-aware endpoint, the [Chainguard Repository](/chainguard/chainguard-repository/overview/).

Containers and Libraries are where most teams start, but Chainguard secures more than these. Its other products include:

- **[Chainguard OS](/chainguard/chainguard-os/overview/)**, the hardened Linux foundation the other products build on.
- **[Chainguard VMs](/chainguard/vms/overview/)**, minimal virtual machine images for cloud and hypervisor workloads.
- **[Chainguard Actions](/chainguard/actions/overview/)**, hardened replacements for popular GitHub Actions.
- **[Guardener](/chainguard/guardener/)**, tooling to harden your own source code.
- **[Chainguard Agent Skills](/chainguard/agent-skills/overview/)**, security-reviewed skills for AI agents.
- **[Chainguard Checks](/chainguard/checks/overview/)**, CI for GitHub pull requests that runs each check in its own isolated microVM.
- **[Chainguard Workspaces](/chainguard/workspaces/overview/)**, remote microVM sessions for development and coding agents that keep your credentials out of the session.

The following diagram shows where most of these products fit in a CI/CD pipeline, from setting up access to keeping images current. For what each stage involves, see [Chainguard in your CI/CD pipeline](/get-started/cicd-pipeline/).

![Vertical flow diagram of a CI/CD pipeline in nine stages, each labeled with the Chainguard products and practices that apply. Stage 0, set up access: Chainguard Console, chainctl, IAM roles. Stage 1, harden the repository: Guardener, Hardened Actions, Commit Verification. Stage 2, authenticate the pipeline: assumable identities, OIDC tokens, setup-chainctl. Stage 3, replace workflow steps: Chainguard Actions, the cg-actions skill, Chainguard Checks, Chainguard Agent Skills. Stage 4, pull trusted inputs: Chainguard Containers, Chainguard Libraries, Chainguard OS Packages. Stage 5, build the image: Custom Assembly, Chainguard VMs, Dockerfile migration. Stage 6, verify before shipping: signature verification, SBOMs, SLSA provenance. Stage 7, gate the deploy: admission policies, repository policies. Stage 8, stay current: Digestabot, CloudEvents, security advisories, EOL Grace Period.](/diagrams/cicd-lifecycle.svg)

## The Chainguard Factory

Behind these products is the [Chainguard Factory](/platform/factory/overview/), the automated build system at the heart of what Chainguard does. The Factory continuously monitors thousands of open source projects. When a new upstream release appears, it fetches the source, verifies it, rebuilds it, retests it, and publishes signed packages built from source along with SBOMs and provenance metadata.

Because the Factory does this work for you, adopting a Chainguard artifact immediately reduces your software supply chain risk. Because Chainguard maintains the artifact continuously, those security improvements continue over time with minimal changes to your existing workflows.

## Why Chainguard

Compared with using artifacts from public repositories, Chainguard gives you:

- **Low-to-no CVEs**, so your team spends less time triaging and patching vulnerabilities.
- **A minimal attack surface**, because artifacts ship with only what they need to run.
- **Verifiable provenance** through signatures, SBOMs, and builds from source, so you can prove what's in your software supply chain.
- **Continuous updates**, so patches land automatically instead of waiting for manual upgrades.

## Where to go next

- Ready to try an image? Work through a [container example](/get-started/containers-examples/) for your language or service.
- Replacing dependencies instead? Start with the [libraries on-ramp](/get-started/libraries-examples/).
- Moving existing workloads over? Step through the [migration guides](/get-started/migration/).
- Rolling Chainguard out to your teams? See how to [onboard your teams](/get-started/onboard-your-teams/).
