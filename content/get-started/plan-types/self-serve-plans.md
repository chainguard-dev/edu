---
aliases:
- /get-started/self-serve/plans/
title: "Chainguard self-serve plans"
date: 2026-11-03T16:30:40+00:00
lastmod: 2026-12-22T18:03:12+00:00
linktitle: "Self-serve plans"
description: "Compare the Chainguard Starter and Chainguard Team self-serve plans, including the limits that apply to each"
type: "article"
draft: false
weight: 10
toc: true
tags: ["Reference"]
---

Chainguard offers two self-serve plans, which you can sign up for, use, and upgrade without involving anyone at Chainguard:

* **Chainguard Starter** is free. It gives a small team access to Chainguard Containers, Chainguard Libraries, Chainguard Agent Skills, Chainguard Checks, Chainguard Workspaces, and Guardener. To start, refer to [Sign up for Chainguard Starter](/get-started/self-serve/sign-up-starter/).
* **Chainguard Team** is a paid plan for teams that outgrow Starter. It adds Chainguard Actions, raises most Starter limits, removes the caps on members and CI identities, and includes ticket support. A Starter organization [upgrades to Team](/get-started/self-serve/upgrade-team/) in the Console or with `chainctl` and pays by card.

[Enterprise plans](/get-started/plan-types/enterprise-plan/), which cover features such as FIPS images, SSO, and custom policies, are set by contract and offer two licensing options for Chainguard Containers: Catalog and Per-Image. To discuss one, [contact Chainguard](https://www.chainguard.dev/contact). For prices, refer to the [Chainguard pricing page](https://www.chainguard.dev/pricing).

## Plan limits

The following table lists what each self-serve plan includes:

| | Chainguard Starter | Chainguard Team |
| --- | --- | --- |
| **Chainguard Containers** | | |
| Catalog images | 5 application, base, or AI images | 5 application, base, or AI images, plus every other application, base, and AI image at its latest build |
| Image swaps | None | 1 per rolling 30 days |
| Helm charts | Charts for your 5 images | Charts for your 5 images |
| Image egress | 100 GiB a month | 1 TiB a month |
| Storage | 100 GiB | 500 GiB |
| **Chainguard Libraries** | | |
| Ecosystems | Java, Python, JavaScript, .NET, and Go | Java, Python, JavaScript, .NET, and Go |
| CVE-remediated versions | Not included | Up to 5 |
| Package pulls | 50,000 a month | 1,000,000 a month |
| Cooldown period | Fixed at 7 days, no per-package override | 0 to 7 days |
| **Chainguard Actions** | | |
| Hardened actions catalog | Not included | 60,000 minutes a month |
| **Chainguard Agent Skills** | | |
| Hardened skills catalog | Included, with no limit | Included, with no limit |
| **Chainguard Checks and Chainguard Workspaces** | | |
| Checks compute | 30,000 vCPU minutes (500 vCPU-hours) a month | 60,000 vCPU minutes (1,000 vCPU-hours) a month |
| Checks runs queued or running | 10 at a time | 10 at a time |
| VMs and vCPUs in one Checks run | 4 VMs and 16 vCPUs at a time | 4 VMs and 16 vCPUs at a time |
| Largest VM for one check | 4 vCPUs and 16 GB of memory | 4 vCPUs and 16 GB of memory |
| Workspaces compute | 30,000 vCPU minutes (500 vCPU-hours) a month | 60,000 vCPU minutes (1,000 vCPU-hours) a month |
| Workspaces sessions | 3 per organization, 1 per member | 3 per organization, 1 per member |
| **Guardener** | | |
| Model tokens | 1,000,000 a month | 5,000,000 a month |
| **Organization and access** | | |
| Members | Up to 5, from your email domain | Unlimited |
| CI identities | 3 | Unlimited |
| Pull tokens | 5 active, each valid for up to 30 days | 5 active, each valid for up to 30 days |
| [CloudEvents](/platform/administration/cloudevents/) subscriptions | None | 1 |
| SSO and SCIM | Not included | Not included |
| **Support** | Community | Tickets during business hours, with no response-time commitment |

Monthly limits reset at the start of each calendar month, in UTC. GiB and TiB are binary units: 1 GiB is 1,024 MiB, and 1 TiB is 1,024 GiB. Chainguard uses these units when it refuses a request.

Chainguard counts Starter usage against the limits for image egress and package pulls now, and starts refusing requests past them on January 1, 2027. The storage limit already applies: a push that would take your organization past 100 GiB is refused. The CI-identity limit and the 30-day pull-token lifetime also apply already. The limit of 5 active pull tokens starts on January 1, 2027. For how Starter pull tokens work, refer to [Authenticate CI pipelines with a pull token](/chainguard/containers/reference/starter/#authenticate-ci-pipelines-with-a-pull-token). To find which limits you're approaching, run `chainctl plans quotas list --near`.

Chainguard starts refusing Team requests past the limits on January 1, 2027. Until then, it doesn't refuse Team requests past the image egress, package pull, and active pull-token limits, and Team storage and compute keep running past their included amounts, as [What happens at a limit](#what-happens-at-a-limit) describes.

Chainguard doesn't yet count Guardener tokens against either plan's allowance.

FIPS, DevTools, and commercial images need an Enterprise plan.

On Team, the 5 images you pick come with every build. Every other application, base, and AI image in the catalog comes at its latest build only: the build its `latest` tag points to, or `latest-dev` for the development variant, plus any build that one replaced in the last 14 days. A version tag such as `python:3.12` is refused, even when it points to the newest 3.12 build, because a later Python version exists. To pull a specific version, make the image one of your picks. To add one of these images, refer to [Add a catalog image outside your picks](/get-started/self-serve/upgrade-team/#add-a-catalog-image-outside-your-picks).

On Starter, a newly published package version stays unavailable for 7 days, and you can't override the cooldown for a package. For how the Libraries cooldown limits work, refer to [Cooldown limits by plan](/chainguard/chainguard-repository/library-policies/#cooldown-limits-by-plan).

A Starter organization created with a personal email address can have up to 5 members, including you. You can invite people at most email addresses, but not at some refused domains, such as disposable email services. Each invite works once, and a pending invite takes one of the 5 places until someone accepts it or it expires.

The 30-day pull-token lifetime already applies to Team. A token created with a longer lifetime before December 14, 2026 keeps its expiry. To authenticate CI pipelines on Team without replacing a secret every month, use a CI identity, which Team doesn't cap. Refer to [Overview of assumable identities in Chainguard](/platform/administration/assumable-ids/assumable-ids/).

### What the limits count

* **Image egress** counts the full size of each image layer every time you download it. Manifests don't count.
* **Package pulls** count one download of one package version, however many files the download includes. A version served from the upstream registry counts the same as one Chainguard built.
* **Storage** counts the images, uploads, and skills your organization pushes, and the Libraries packages it uploads. The Chainguard images you pull don't count.
* **Guardener tokens** count the model tokens Guardener uses for your organization: input and output tokens, including cached ones.

## What happens at a limit

A plan limit is a cap, an included amount, or a feature the plan doesn't include:

* **A cap** refuses the next request that would go past it. Work that's already running, such as an image pull, finishes.
* **An included amount** keeps serving you past the limit. Until January 1, 2027, Team storage and Checks and Workspaces compute are included amounts, and Team compute past 120,000 vCPU minutes (2,000 vCPU-hours) a month is refused. From January 1, they're caps.
* **A feature the plan doesn't include**, such as SSO, is refused whenever you try to use it.

Until January 1, 2027, a Team organization created with a personal email address, rather than a business email domain, can't go past its included compute.

From January 1, 2027, when a Starter or Team organization reaches its limit for image egress, storage, package pulls, or Checks or Workspaces compute, you can buy Chainguard Credits to go past it.

A refused request returns an error that names your plan and the limit, and what you've used or what you asked for, followed by a link to the pricing page and a `chainctl plans update` command for the next plan. For example:

```output
Team plan allows a library cooldown of 0 to 7 days (14 days requested). Upgrade: https://www.chainguard.dev/pricing or run: chainctl plans update --plan enterprise
```

To find your organization's plan and the limits it's close to, run `chainctl plans describe`:

```shell
chainctl plans describe
```

To list every limit with its current usage, run `chainctl plans quotas list`. Add `--near` to show only the limits you're close to.

## Mirroring

The self-serve plans' terms don't allow mirroring Chainguard images or packages into a repository manager, such as JFrog Artifactory.
