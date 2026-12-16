---
title: "Chainguard Containers on Chainguard Starter"
linktitle: "Containers on Starter"
type: "article"
description: "Learn about the five free Chainguard container images in Chainguard Starter, and how to choose and pull them."
date: 2026-03-09T07:52:00+02:00
lastmod: 2026-12-16T19:32:42+00:00
draft: false
tags: ["Chainguard Containers"]
images: []
menu:
  docs:
    parent: "about"
weight: 10
toc: true
aliases:
- /chainguard/chainguard-images/about/catalog-starter/
- /chainguard/containers/about/catalog-starter/
- /chainguard/containers/reference/catalog-starter/
---

Chainguard Starter is a way to try production-grade Chainguard Containers for free, without committing to a full subscription. It lets you choose a set of five container images from the broader Chainguard catalog so you can validate security, performance, and operational fit in your own environment.

Starter is a free plan. Besides the five container images this page covers, it includes Chainguard Libraries, Chainguard Agent Skills, Chainguard Checks, Chainguard Workspaces, and Guardener. For everything Starter includes, refer to [Chainguard self-serve plans](/get-started/plan-types/self-serve-plans/).

To sign up for Starter, follow the steps on this page. Once set up, you can start piloting up to five secure container images from the Chainguard catalog.

## What Starter includes from Chainguard Containers

With Starter, users can choose any five non-FIPS images from our catalog of secure-by-default containers. Any Helm charts that depend on those images are included and count toward the five-image limit.

Starter is designed as a standalone free plan, separate from Catalog and Per-Image, which are licensing options under the Enterprise plan. It's meant for teams who want to try Chainguard Containers in real workloads before committing to a larger rollout, giving them a better understanding of how Chainguard’s hardened images and CVE posture behave in practice.

> **Note**: Starter is best suited for small teams to get them started right away. When you are ready to standardize on Chainguard and deploy organization-wide, Chainguard Team removes the member limit, and an Enterprise plan adds features like Custom Assembly, FIPS images, EOL/EmeritOSS image versions, a contractual CVE-remediation SLA, and dedicated support.

## Sign up for Chainguard Starter

### 1. Sign up and select your images

1. Go to [console.chainguard.dev/signup](https://console.chainguard.dev/signup).
2. Sign up with an email address, or click **Continue with Google**, **Continue with GitHub**, or **Continue with GitLab**. A work email address creates a verified organization named after your email domain, including a Google, GitHub, or GitLab account whose primary email address is on your company's domain. A personal email address, such as a Gmail address, creates an unverified organization. You can't verify it later, so use a work email address if you want a [verified organization](/platform/administration/iam-organizations/verified-orgs/#how-an-organization-gets-verified).
3. On the **Welcome to Chainguard Starter** page, click **Create organization**.
4. Complete the form, which asks for your legal name and job title. If your organization is unverified, it also asks for an organization name, which the Console saves in lowercase.
5. Click **Create Chainguard Starter organization**. The Console opens your organization's **Overview** page while Chainguard sets up the organization's access to images, which usually takes a few minutes.
6. Once the organization is ready, click **Select images** on the **Overview** page, choose between one and five images, and confirm your selection. You can also go to the **Images** page later to add images until you have five. Once you confirm an image, it can't be swapped or replaced for the life of the free plan.

Once you've added all five images, the **Images** page offers **Contact us for more images**. To get more images yourself, [upgrade to Chainguard Team](/get-started/self-serve/upgrade-team/).

### 2. Use the images in your pipelines

After you complete signup, you're free to use the five images you selected however you like. For example, you can pull them into your CI/CD pipelines and runtime environments. The self-serve plans' terms don't allow mirroring Chainguard images into a repository manager, such as JFrog Artifactory. These container images are the same as those provided to Chainguard's paying customers, and are covered by Chainguard’s standard hardening, rebuild, and CVE-remediation processes, although they are not covered by [Chainguard's CVE SLA](https://www.chainguard.dev/legal/cve-policy).

#### Authenticate CI pipelines with a pull token

A CI pipeline can authenticate with a pull token or with a CI identity. A pull token is a username and password that you store as CI secrets. A CI identity needs no stored secret, as described in [Authenticate CI pipelines with a CI identity](#authenticate-ci-pipelines-with-a-ci-identity). To create a pull token, use `chainctl`:

```shell
chainctl auth pull-token create --output=env
```

This sets `CHAINGUARD_IDENTITY_ID` to the username and `CHAINGUARD_TOKEN` to the password. Store both as secrets in your CI platform, then log in to `cgr.dev` with them. For example, in a GitHub Actions workflow, replacing `[[ORGANIZATION]]` with your organization's name:

```yaml
name: Pull a Chainguard container

on:
  push:
    branches: ['main']

permissions:
  contents: read

jobs:
  pull:
    runs-on: ubuntu-latest
    steps:
      - name: Log in to cgr.dev
        env:
          CHAINGUARD_IDENTITY_ID: ${{ secrets.CHAINGUARD_IDENTITY_ID }}
          CHAINGUARD_TOKEN: ${{ secrets.CHAINGUARD_TOKEN }}
        run: |
          echo "$CHAINGUARD_TOKEN" | docker login cgr.dev \
            --username "$CHAINGUARD_IDENTITY_ID" --password-stdin
      - run: docker pull cgr.dev/[[ORGANIZATION]]/python:latest
```

This workflow doesn't need the `id-token: write` permission, because it federates no OIDC token.

Pull tokens expire. On Starter, a pull token lasts at most 30 days, which is also the default, so rotate the secret before it expires. A longer `--ttl` fails with a message that begins `Starter plan allows pull tokens up to 30 days`. A token created with a longer lifetime before December 14, 2026 keeps its expiry. To avoid rotating a secret at all, use a CI identity. Refer to [Authenticate to Chainguard's Registry](/chainguard/containers/registry/authenticating/#authenticating-with-a-pull-token) for the rest of the pull token options.

#### Authenticate CI pipelines with a CI identity

A CI identity is an [assumable identity](/platform/administration/assumable-ids/assumable-ids/) that a CI platform such as GitHub Actions or GitLab CI/CD assumes with the OIDC token it issues to each job. The pipeline stores no Chainguard secret to rotate.

A Starter organization can have up to 3 CI identities, and can bind each one only to a pull role, such as `registry.pull`. An identity counts against the limit once it has a role binding. For example, to create one for the `main` branch of a GitHub repository, replace `[[IDENTITY_NAME]]` with a name for the identity, `[[GITHUB_ORG]]` and `[[GITHUB_REPO]]` with the repository's owner and name, and `[[GITHUB_OWNER_ID]]` and `[[GITHUB_REPO_ID]]` with their numeric IDs:

```shell
chainctl iam identity create github [[IDENTITY_NAME]] \
  --github-repo=[[GITHUB_ORG]]@[[GITHUB_OWNER_ID]]/[[GITHUB_REPO]]@[[GITHUB_REPO_ID]] \
  --github-ref=refs/heads/main \
  --role=registry.pull
```

To use the identity in a workflow, refer to [Create an assumable identity for a GitHub Actions workflow](/platform/administration/assumable-ids/identity-examples/github-identity/). For GitLab, refer to [Create an assumable identity for a GitLab CI/CD pipeline](/platform/administration/assumable-ids/identity-examples/gitlab-identity/).

When your organization already has 3 bound CI identities, the next role binding fails:

```output
Starter plan allows 3 CI identities (3 used). Upgrade: https://www.chainguard.dev/pricing or run: chainctl plans update --plan team
```

To free a place, delete one of the identities with `chainctl iam identity delete`, or delete its role binding with `chainctl iam role-bindings delete`. An identity without a role binding stays in the list, but it no longer counts. If `chainctl iam identity delete` is refused, delete the role binding instead. A binding to a role other than a pull role fails with `starter organizations may bind identities only to pull roles`.

### 3. Upgrade when you’re ready

After trying out Chainguard Containers with Starter, you can upgrade to the paid Chainguard Team plan yourself, in the Console or with `chainctl`. Team raises the Starter limits and lets you swap images. Refer to [Upgrade to Chainguard Team](/get-started/self-serve/upgrade-team/).

For more images or features, such as access to FIPS images, contact our sales team about an [Enterprise plan](/get-started/plan-types/enterprise-plan/), which offers two licensing options:

* [Catalog pricing](/chainguard/containers/reference/pricing/) — a subscription that grants broad access to the full Chainguard Containers catalog with self-service provisioning through the Console.
* Per-image pricing — a scoped set of images licensed individually, often used for tightly defined image deployments.

Upgrading to Chainguard Team keeps your organization, its images, and its members. Moving to an Enterprise plan means moving off a self-serve plan (Starter or Team); the free five-image entitlement is not stacked on top of that subscription.

## Manage Starter with `chainctl`

As an alternative to the Console, you can sign up for and manage Starter from the command line with `chainctl`. For the full sign-up flow, including signing up from a script or a coding agent, refer to [Sign up for Chainguard Starter](/get-started/self-serve/sign-up-starter/).

### Sign up with `chainctl`

To sign up for a new account, run the interactive [`chainctl starter init`](/platform/chainctl/chainctl-docs/chainctl_starter_init/) command:

```shell
chainctl starter init
```

This requires selection of a valid authentication option:

```shell
    Choose an identity provider to login to Chainguard

  > Email and password
    Google
    GitHub
    GitLab
```

Use the arrow keys and press **Enter** to select an option, which opens a browser window where you sign in. After you sign in and answer a few questions, `chainctl` creates your organization. A GitHub or GitLab sign-in uses the account's verified primary email address. A personal address creates an unverified organization, which you name yourself.

### Request access with `chainctl`

If your company already has a Starter organization, request access to it with [`chainctl starter request-access`](/platform/chainctl/chainctl-docs/chainctl_starter_request-access/):

```shell
chainctl starter request-access
```

### Add images with `chainctl`

You can find which images are available [using the Chainguard Directory](/chainguard/containers/registry/chainguard-directory/). To add one or more images, run [`chainctl starter add-images`](/platform/chainctl/chainctl-docs/chainctl_starter_add-images/), replacing `[[IMAGE1]]`, `[[IMAGE2]]`, and so on with the names of the images to add:

```shell
chainctl starter add-images [[IMAGE1]] [[[IMAGE2]] ...]
```

The images are usually ready to pull within a few minutes. Once they are, you can pull them like this, replacing `[[ORGANIZATION]]` with your organization's name, or with its ID if you created it with a personal email address, and `[[IMAGE]]` with the desired image's name:

```shell
docker pull cgr.dev/[[ORGANIZATION]]/[[IMAGE]]:latest
```

### Check status with `chainctl`

To show the status of your Starter organization, including the registry path, account provisioning status, image quota usage, and per-image readiness, run [`chainctl starter status`](/platform/chainctl/chainctl-docs/chainctl_starter_status/):

```shell
chainctl starter status
```

## Plan limitations and terms

Starter allows users to try out Chainguard Containers, but it comes with certain limitations, including the following:

* You can select up to five non-FIPS images. Once chosen, these images cannot be swapped or replaced during the lifetime of the free plan.
* The following types of Chainguard Containers are not included in the Starter plan:
    * [FIPS-validated images](/platform/fips/fips-images/)
    * Images that fall under the [EOL grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/#understanding-chainguards-eol-grace-period)
    * Images whose software is part of [Chainguard EmeritOSS](https://github.com/chainguard-forks/)
    * DevTools images
* Teams using Starter will not have access to the support services available to paying customers: they will not be added to Chainguard's support platform, be able to create support tickets, or have access to root cause analysis (RCA).
    * Starter users will still have access to Chainguard resources like our [documentation](/), [courses](https://courses.chainguard.dev/), the [Community Slack channel](https://www.chainguard.dev/unchained/the-chainguard-slack-community-is-here), and the [public support knowledge base](https://support.chainguard.dev/hc/en-us).
* [Chainguard's CVE SLA](https://www.chainguard.dev/legal/cve-policy) does not apply to container images obtained through Starter.
* If your organization uses [Chainguard Libraries](/chainguard/libraries/introduction/overview/), its [cooldown period](/chainguard/chainguard-repository/library-policies/#cooldown-limits-by-plan) is fixed at 7 days. You can't change it, and you can't add an override that lets a package version skip the cooldown.
* User management is limited. You can invite colleagues and remove members, but you can't bind roles to members, so you can't grant them custom roles. An invite can give only a role whose permissions you also have. An organization created with a personal email address can have up to 5 members, including you. Everyone in your organization uses the same five images.
* The user who creates a Starter organization gets the `limited_owner` role, which lets them browse the Console, pull images, create and delete pull tokens and CI identities, invite colleagues whose email address is in your organization's domain or one of its subdomains, and remove members. It doesn't include access to features like [Custom Assembly](/chainguard/containers/custom-assembly/).
* You can create pull tokens and up to 3 CI identities, and you can bind each CI identity only to a pull role, such as `registry.pull`. Refer to [Authenticate CI pipelines with a CI identity](#authenticate-ci-pipelines-with-a-ci-identity). Other identity types, such as AWS identities, fail with `Starter plan does not include self-managed identities`.
* The [`setup-chainctl`](https://github.com/chainguard-dev/setup-chainctl) GitHub Action works with Starter when the identity it assumes is one of your CI identities. The same applies to the OIDC federation examples for GitLab, CircleCI, Buildkite, Jenkins, and Kubernetes. Some of these examples bind the `viewer` role, which Starter refuses. Bind `registry.pull` instead.
* To revoke a pull token, delete it with `chainctl iam identity delete [[IDENTITY_ID]]`. If that's refused, delete its role binding instead: run `chainctl iam role-bindings list` to find the binding, then `chainctl iam role-bindings delete [[ROLE_BINDING_ID]]`. Either way, the token stops working. A Starter organization can't delete most other kinds of identity: the request fails with `starter organizations may delete only pull tokens, CI identities and delegates`. On the Console's **Access Tokens** page, the **Edit** action is unavailable, because the `limited_owner` role can't update identities.
* Neither Custom Assembly nor Commercial Builds, Chainguard's bespoke paid build services, are included in the Starter plan.
* Starter cannot be combined with an existing Chainguard Containers license. Existing customers remain on their current paid plans; this free offering can’t be used to subsidize or partially offset paid image counts.

## Frequently asked questions

### Can I change my five images after I select them?

No. Once you’ve selected your five images under Starter, that selection is fixed for the life of the free plan and cannot be swapped or replaced.

If you anticipate needing different images over time, we recommend talking to our team about Catalog or Per-Image licensing under our Enterprise plan.

### Does Starter include FIPS images, DevTools images, or Chainguard commercial builds? {#does-starter-include-fips-images-or-chainguard-commercial-builds}

No. FIPS images, DevTools images, and Chainguard Commercial Builds are not included in the Starter plan. They require an Enterprise plan.

### Can I use Chainguard's GitHub Action with Starter?

Yes. The [`setup-chainctl`](https://github.com/chainguard-dev/setup-chainctl) action federates a GitHub OIDC token into a Chainguard assumable identity, and a Starter organization can have up to 3 of them as CI identities. Bind the identity to a pull role, such as `registry.pull`. Refer to [Create an assumable identity for a GitHub Actions workflow](/platform/administration/assumable-ids/identity-examples/github-identity/).

### Can my colleagues and I use the same images?

Yes. Everyone in a Starter organization uses the same five images, and no one can swap them.

Anyone with the `limited_owner` role can invite a colleague whose email address is in the organization's domain or one of its subdomains. An organization created with a personal email address has no domain, so you can invite people at most email addresses instead, up to 5 members in all, and each invite works once. The `viewer` role is enough to pull images. Replace `[[ORGANIZATION]]` with your organization's name and `[[EMAIL]]` with your colleague's email address:

```shell
chainctl iam invite create [[ORGANIZATION]] --role viewer --email [[EMAIL]]
```

To let your colleague invite others too, use `--role limited_owner` instead. That role also manages your organization's billing.

If a Starter organization already exists for your email domain, you can also ask to join it. In the Console, click **Request access**, or run `chainctl starter request-access`. The request goes by email to everyone with the `owner` or `limited_owner` role in the organization. The link in that email invites you with the `viewer` role.

### I’m already a Chainguard Containers customer. Can I add Chainguard Starter to my account?

No. Starter is a distinct, standalone free plan meant for new organizations. It can’t be combined with existing licenses or used to "carve out" a subset of images from a current subscription.

If you try to sign up using an email domain already associated with a paid Chainguard account, you’ll receive an error message. Contact your Chainguard account administrator for access to your organization’s existing account.

### Can I use Starter to cover some of the images I need?

No. Starter is not a discount instrument for larger deployments. You can’t, for example, license 10 images but expect to pay for only five by applying this plan to the rest.

If you know you’ll need more than five images, it’s usually better to start with Catalog or Per-Image licensing under our Enterprise plan so you can scale cleanly.

### Can I sign up with Google, GitHub, or GitLab?

Yes. A work email address creates a verified organization, including a Google, GitHub, or GitLab account whose primary email address is on your company's domain. A personal email address, such as a Gmail address, creates an unverified organization. Chainguard doesn't yet offer a way to verify an existing Starter organization. For what that changes, refer to [Unverified Starter and Team organizations](/platform/administration/iam-organizations/verified-orgs/#unverified-starter-and-team-organizations).

You can also sign up from the command line with `chainctl starter init`, as described in [Sign up with `chainctl`](#sign-up-with-chainctl).

### What happens if I decide to upgrade to a paid plan?

If you upgrade to Chainguard Team, your organization keeps its images and members and gets Team's limits. Refer to [What changes when you upgrade](/get-started/self-serve/upgrade-team/#what-changes-when-you-upgrade).

When you upgrade to an [Enterprise plan](/get-started/plan-types/enterprise-plan/) through Chainguard's sales team:

* Your organization moves off the free Starter plan.
* You gain access to the broader capabilities of your Enterprise plan (for example, FIPS access or Custom Assembly), as well as Chainguard's full support services and CVE SLA.
* Pricing is based on your Enterprise plan's terms (such as developer bands for Catalog licensing or image counts for Per-Image licensing).

Our team will work with you to map the images you chose on Starter into the right long-term structure.
