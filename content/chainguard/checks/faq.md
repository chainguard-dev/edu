---
title: "Chainguard Checks FAQ"
date: 2026-12-14T13:24:23+00:00
lastmod: 2026-12-22T18:03:12+00:00
linktitle: "FAQ"
description: "Answers to common questions about Chainguard Checks, including what a check is, why checks run in microVMs, moving from GitHub Actions, running checks before a pull request, pricing, and the beta."
type: "article"
draft: false
tags: ["Chainguard Checks", "FAQ"]
images: []
menu:
  docs:
    parent: "checks"
    identifier: "Checks FAQ"
toc: true
weight: 75
---

This page answers common questions about Chainguard Checks. Each answer links to the page with the details.

## What is a check? {#what-is-a-check}

A *check* is one named unit of work in your repository's `.chainguard/ci.yaml` file, such as `lint` or `test`. A check runs one command, one script, or a list of steps, so it's closer to a GitHub Actions job than to a step. Chainguard Checks runs each check in its own microVM, and a check's steps run in order in that VM.

GitHub also calls each result in a pull request's list of checks a check. Chainguard Checks reports one summary result, **Chainguard Checks (presubmit)**, for the whole run. It adds one result, such as **presubmit / ci / test**, for each of your checks that doesn't pass or that reports something. Refer to [How Checks works](/chainguard/checks/overview/#how-checks-works).

## Why does Chainguard Checks use microVMs instead of containers? {#why-microvms}

Containers on a host share the host's kernel. A microVM runs its own kernel, so the boundary between a check and everything else on the host is the virtual machine itself.

That boundary matters because a pull request's checks run code that no one has reviewed yet, and Chainguard treats that code as hostile. Each check gets a fresh microVM, built on Chainguard OS, with no host directory mounted in it. The VM holds no long-lived credentials, and it can't reach the network unless the check lists the hosts it needs. Refer to [How Chainguard Checks and Chainguard Workspaces isolate your code](/get-started/checks-and-workspaces/how-it-works/#isolation).

## What happens to my existing GitHub Actions workflows? {#github-actions-workflows}

They keep running. Chainguard Checks doesn't run GitHub Actions workflows, and both can run on the same pull requests, so you can move one workflow at a time and compare the results before you remove it.

To move a workflow, write its jobs as checks in `.chainguard/ci.yaml`. [Migrate from GitHub Actions](/chainguard/checks/migrate-from-github-actions/) maps GitHub Actions keys to their Chainguard Checks equivalents, and a coding agent can use that page to write the file for you.

## How do I add additional tools or system packages? {#add-tools-or-packages}

List them in the environment's `packages`. A check's VM starts with BusyBox, GNU tar, and nothing else, so list every tool a check runs, including `git`, `bash`, and language toolchains. Chainguard Checks installs packages from Chainguard's public Wolfi and Extra Packages repositories, and from your organization's Private APK Repository. Refer to [Environment](/chainguard/checks/configuration/#environment).

For a database or another background process, such as PostgreSQL, use a service. A service runs in the check's VM, from packages that you list. Refer to [Services](/chainguard/checks/variations-services-caches/#services).

## Can I run checks before I open a pull request? {#run-checks-before-a-pull-request}

Yes, in the following ways:

- `chainctl checks validate` reads your configuration the way Chainguard Checks does, without running anything. It needs no network access or Chainguard account, so you can run it in a git pre-commit hook. Refer to [Validate your configuration offline](/chainguard/checks/run-checks/#validate-your-configuration-offline).
- `chainctl checks run` runs your checks in fresh VMs on a commit that you've pushed, without a pull request. Refer to [Run checks on a pushed commit](/chainguard/checks/inspect-and-run-checks/#run-checks-on-a-pushed-commit).
- In a Chainguard Workspaces session, `run-ci` runs your checks against the session's working tree, uncommitted changes included, so you or a coding agent can find failures before you push. Refer to [Run checks in a Workspaces session](/chainguard/checks/run-checks/#run-checks-in-a-workspaces-session).

To give a coding agent, such as Claude Code, tools that read a pull request's results, failures, and logs, and validate your configuration, use `chainctl checks mcp`. Refer to the [`chainctl checks mcp` reference](/platform/chainctl/chainctl-docs/chainctl_checks_mcp/).

## Do I need Chainguard Workspaces to use Chainguard Checks? {#workspaces-required}

No. You can use either product on its own. Chainguard Checks runs on your pull requests through the Chainguard App. With Chainguard Workspaces, you can also run the same checks in a session before you push. Refer to [Set up Chainguard Checks and Chainguard Workspaces](/get-started/checks-and-workspaces/set-up/).

## Can Chainguard Checks support my compliance requirements? {#compliance}

Chainguard Checks gives you the following controls:

- Each check runs in a fresh microVM, built on Chainguard OS, with only the packages that your configuration lists.
- A check can install FIPS packages from your organization's Private APK Repository, if your organization is entitled to them. Refer to [Environment](/chainguard/checks/configuration/#environment).
- A check gets no long-lived credentials. A check that must authenticate to Google Cloud, AWS, Azure, Chainguard, or GitHub requests a short-lived [workload identity](/chainguard/checks/identity-and-trust/). A `trust` section on your default branch can limit which pull requests get one.
- A check can reach only the hosts it lists, and Chainguard Checks records which hosts each check connects to.

For requirements that these don't cover, contact your Chainguard account team. If your organization doesn't have one, ask in the channel listed in [Get help](#get-help).

## How is Chainguard Checks priced? {#pricing}

By compute. Chainguard counts each check's vCPUs for as long as its VM runs, so a check with the [default resources](/chainguard/checks/configuration/#resources) uses 2 vCPU minutes for each minute it runs. Each plan includes a monthly allowance:

- Chainguard Starter: 30,000 vCPU minutes (500 vCPU-hours) a month. The allowance resets on the first day of each month (UTC). When it's used up, Chainguard Checks doesn't start new runs until it resets.
- Chainguard Team: 60,000 vCPU minutes (1,000 vCPU-hours) a month. Until January 1, 2027, Chainguard Checks keeps running past it, up to 120,000 (2,000 vCPU-hours).

Team includes more compute, but the limits on how many runs and VMs you can have at once, and on the size of each VM, are the same on both plans. If your organization arranged access with its Chainguard account team, its allowance and limits can differ. Refer to [Availability and limits](/chainguard/checks/overview/#availability-and-limits) and [Chainguard self-serve plans](/get-started/plan-types/self-serve-plans/#plan-limits).

## Is Chainguard Checks in beta? {#beta}

Yes. Chainguard Checks is in beta, and it's offered as a Technology Preview, as described in the [Chainguard Master Service and License Agreement](https://www.chainguard.dev/legal/master-service-and-license-agreement). During the beta, it works with repositories on github.com only, and it has the other limits listed in [Availability and limits](/chainguard/checks/overview/#availability-and-limits).

## Get help {#get-help}

{{% blurb/checks-workspaces-help channel="checks-questions" %}}
