---
title: "Getting started with Guardener"
linktitle: "Getting started"
description: "Install the Chainguard App and link your Chainguard organization to your GitHub organization to start using Guardener."
type: "article"
date: 2026-07-08T00:00:00+00:00
lastmod: 2026-12-29T03:22:53+00:00
draft: false
aliases:
- /chainguard/guardener/getting-started/
tags: ["GitHub", "Getting Started"]
images: []
menu:
  docs:
    parent: "guardener-github"
weight: 10
toc: true
---

This guide walks you through everything you need to start using Guardener on your GitHub repositories:

1. [Install the Chainguard App](#step-1-install-the-chainguard-app) on your GitHub organization.
2. [Link your Chainguard organization to your GitHub organization](#step-2-link-your-chainguard-organization-to-github).
3. [Verify the link](#step-3-verify-the-link) and enable your first feature.

Once the app is installed, Guardener can respond on your public repositories. Linking connects that activity to your Chainguard organization and unlocks the features that require one, such as private repository coverage — there is no separate entitlement step.

{{< note >}}Each Guardener capability has its own release stage, listed in [Optional Features](/chainguard/guardener/overview/#optional-features). The GitHub capabilities are available to organizations that have installed and linked the Chainguard App.{{< /note >}}

## Prerequisites

Before you begin, make sure you have the following:

- **`chainctl` installed, up to date, and authenticated.** If you haven't installed it yet, follow the [chainctl installation guide](/platform/chainctl-usage/how-to-install-chainctl/), then run `chainctl auth login`. If you already have `chainctl`, [update it to the latest version](/platform/chainctl-usage/chainctl-version-update/) — older versions might not include the `chainctl guardener` commands.
- **A Chainguard organization** where you hold the `guardener.association.manage` capability. The built-in `owner`, `limited_owner`, and `guardener.admin` roles include it. This capability is required to link a GitHub organization to your Chainguard group. Refer to the [Built-in roles and capabilities reference](/platform/administration/iam-organizations/roles-role-bindings/capabilities-reference/) for more information on roles.
- **Owner (admin) access to the GitHub organization** you want to link. Installing the app and authorizing the link both require GitHub organization ownership.

The `chainctl guardener` commands identify your Chainguard organization by its group name — you don't need to look up a group ID. Pass the name with `--parent`. If you omit it, `chainctl guardener github link` prompts you to select from the organizations you have access to.

## Step 1: Install the Chainguard App

Guardener acts on your repositories through the **Chainguard App**, a single hardened GitHub App that also backs other Chainguard products. Install it on the GitHub organization whose repositories you want Guardener to manage.

1. Go to the [Chainguard App page](https://github.com/apps/chainguard).
2. Select **Install** (or **Configure** if it is already installed on another account).
3. Choose the GitHub organization to install it on.
4. Choose which repositories Guardener can access. You can grant access to **All repositories** or select specific repositories. You can change this selection later in your GitHub organization settings.
5. Review the requested permissions and confirm the installation.

### Permissions Guardener requests

Guardener requests the minimum GitHub permissions needed to operate:

| Permission | Access | Why it's needed |
| ---------- | ------ | --------------- |
| Contents | Read & write | Read repository files (workflows, signatures, configuration) and push migration pull request branches. |
| Pull requests | Read & write | Receive pull request events, read diffs, and post review comments and pull requests. |
| Workflows | Read & write | Read and update GitHub Actions workflow files during Actions migration. |
| Checks | Write | Publish check runs that report Guardener's results. |
| Repository security advisories | Read-only | Read new private security reports, if you turn on [Security Report Triage](/chainguard/guardener/security-report-triage/). |

Installing the app does **not** change any repository on its own. Each feature stays disabled until you opt in with a configuration file, as described in [Configuration](/chainguard/guardener/github/configuration/). Security Report Triage has no configuration file: an administrator of the repository [turns it on with `chainctl`](/chainguard/guardener/security-report-triage/quickstart/#turn-on-checks).

## Step 2: Link your Chainguard organization to GitHub

Linking associates your GitHub organization with a Chainguard group so Guardener knows which Chainguard organization your GitHub activity belongs to.

Run `chainctl guardener github link`, passing your GitHub organization login and your Chainguard group name:

```shell
chainctl guardener github link \
  --github-org [[GITHUB_ORG]] \
  --parent [[ORGANIZATION]]
```

If you omit `--parent`, `chainctl` prompts you to select the Chainguard organization to link.

A browser window opens to authorize with GitHub. This step proves that you own the GitHub organization. The Chainguard App must already be installed on the organization (refer to [Step 1](#step-1-install-the-chainguard-app)) for the link to succeed.

> **Note**: Linking requires that you hold the `guardener.association.manage` capability on the Chainguard group **and** that you are an owner of the GitHub organization.

If you need to link your own user account rather than an organization, pass your GitHub username to `--github-org`.

## Step 3: Verify the link

After linking, confirm that Guardener is active on your repositories:

- Open a repository that Guardener can access and confirm the Chainguard App appears under the repository's or organization's installed GitHub Apps.
- Add your first configuration file (for example, `.chainguard/actions.yaml`) as described in [Configuration](/chainguard/guardener/github/configuration/), then open a pull request to see Guardener respond.

## Unlinking a GitHub organization

To remove the association between a GitHub organization and a Chainguard group, use `chainctl guardener github unlink`:

```shell
chainctl guardener github unlink \
  --github-org [[GITHUB_ORG]] \
  --parent [[ORGANIZATION]]
```

When you pass `--parent` and hold the `guardener.association.manage` capability on that group, the organization is unlinked using your Chainguard credentials with no browser involved. Otherwise, `chainctl` falls back to the GitHub authorization flow to prove you own the organization. Either way, you must be logged in to Chainguard.

Unlinking stops Guardener's Chainguard-connected features, such as private repository coverage; features enabled on public repositories keep working while the app is installed. To fully remove Guardener, also uninstall the Chainguard App from your GitHub organization settings.

## Command reference

For the complete set of flags and options, refer to the `chainctl` reference:

- [`chainctl guardener`](/platform/chainctl/chainctl-docs/chainctl_guardener/)
- [`chainctl guardener github`](/platform/chainctl/chainctl-docs/chainctl_guardener_github/)
- [`chainctl guardener github link`](/platform/chainctl/chainctl-docs/chainctl_guardener_github_link/)
- [`chainctl guardener github unlink`](/platform/chainctl/chainctl-docs/chainctl_guardener_github_unlink/)

## Next steps

- **[App connections](/chainguard/guardener/github/app-connections/)** — Inspect, change, and remove the connections between your Chainguard organization and your GitHub organizations.
- **[Configuration](/chainguard/guardener/github/configuration/)** — Learn the `.chainguard/` configuration model and how to enable features per repository.
- **[Hardened Actions](/chainguard/guardener/github/actions-security/)** — Recommend and migrate GitHub Actions to hardened, SHA-pinned equivalents.
- **[Container Image Suggestions](/chainguard/guardener/github/image-suggestions/)** — Get Chainguard container image suggestions on the images a pull request adds or changes.
- **[Container Image Migration](/chainguard/guardener/github/image-migration/)** — Replace the images a repository already uses through one migration pull request.
- **[Commit Verification](/chainguard/guardener/github/commit-verification/)** — Require cryptographically signed commits in pull requests.
