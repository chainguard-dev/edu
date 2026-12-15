---
title: "Upgrade to Chainguard Team"
date: 2026-11-03T16:40:38+00:00
lastmod: 2026-12-15T17:39:52+00:00
linktitle: "Upgrade to Team"
description: "Move a Chainguard Starter organization to the paid Chainguard Team plan in the Console or with chainctl, pay by card, and manage or cancel the plan"
type: "article"
draft: false
weight: 16
toc: true
tags: ["Procedural"]
---

[Chainguard Team](/get-started/self-serve/plans/) is Chainguard's paid self-serve plan. You upgrade a Chainguard Starter organization to Team in the Chainguard Console or with `chainctl` and pay by card, and Team limits apply as soon as the first payment succeeds. This page covers upgrading, what changes afterward, how billing works, and how to change your card or cancel.

## Before you begin

You need the following:

* A Chainguard Starter organization. To create one, refer to [Sign up for Chainguard Starter](/get-started/self-serve/sign-up-starter/).
* The `limited_owner` or `owner` role in that organization. The person who created a Starter organization has the `limited_owner` role.
* To upgrade with `chainctl`, `chainctl` 0.2.410 or later. To update it, run `sudo chainctl update`, or `brew upgrade chainctl` if you installed it with Homebrew. If `brew upgrade chainctl` fails with `Refusing to load cask`, [move your formula installation to the cask](/platform/chainctl-usage/how-to-install-chainctl/#move-a-formula-installation-to-the-cask).
* A credit or debit card and its billing address.

## Upgrade your organization

If you have a promotion code for Team, refer to [Promotion codes for Chainguard Team](/get-started/self-serve/team-promotion-codes/) instead.

To upgrade to Team with `chainctl`, complete the following steps:

1. Run `chainctl plans update` with `--plan team`:

    ```shell
    chainctl plans update --plan team
    ```

    `chainctl` prints Team's terms and asks whether you accept them. If you don't, it exits without buying anything. To accept the terms without the prompt, such as in a script, add `--yes`.

    If you belong to more than one organization, add `--parent` with the name of the organization to upgrade.

1. In the checkout page that opens in your browser, enter your card and billing address, select the checkbox to accept the terms, then save your card. If the page shows **I'm purchasing as a business**, which depends on your billing country, you can select it and enter a business tax ID, such as a VAT number. Saving the card doesn't charge it.
1. Wait for the first payment. Chainguard charges the card for the first month, and your organization moves to Team once the charge succeeds. That usually happens within a minute but can take up to an hour. While you wait, `chainctl` checks for the upgrade, then refreshes your credentials so they carry the `owner` role that the upgrade gives you. When it's done, it prints `The organization is on Team, and your local token carries its owner role.`
1. Confirm the upgrade:

    ```shell
    chainctl plans describe
    ```

    The output names the Team plan. Until the payment succeeds, it still reads Starter.

1. If `chainctl` stopped waiting before your credentials carried the `owner` role, sign in again once the organization is on Team. `chainctl` stops waiting after 15 minutes, or at once if you passed `--no-wait` or `--output json`. Until you sign in again, commands that need the `owner` role are refused:

    ```shell
    chainctl auth login
    ```

If you're working on a machine without a browser, such as over SSH, add `--no-browser`. The command prints the checkout page's URL, which you can open on another device.

### Upgrade in the Console

To upgrade to Team in the [Chainguard Console](https://console.chainguard.dev) instead, complete the following steps:

1. Go to **Settings** > **Plan and Subscription**, then click **Upgrade to Team**. The **Upgrade to Chainguard Team** card in the navigation menu has the same button.
1. In the checkout page that opens in a new tab, enter your card and billing address, select the checkbox to accept the terms, then save your card. Saving the card doesn't charge it.
1. Wait for the first payment. Your organization moves to Team once the charge succeeds, which usually happens within a minute but can take up to an hour.
1. If you use `chainctl`, sign in again once the organization is on Team, so your credentials carry the `owner` role that the upgrade gives you:

    ```shell
    chainctl auth login
    ```

## What changes when you upgrade

Your organization keeps its name, members, and images, and gets the following:

* **Team limits.** Refer to [Plan limits](/get-started/self-serve/plans/#plan-limits) for the full list.
* **The `owner` role for you.** The person who completes checkout is made an owner of the organization, as long as they still have the `owner` or `limited_owner` role when the upgrade completes. Other members keep their roles. Consider giving the `owner` role to a second person, so the organization doesn't depend on a single person.
* **The rest of the catalog at its latest build.** Besides your 5 picks, you can add any other application, base, or AI image and pull its latest build. Refer to [Add a catalog image outside your picks](#add-a-catalog-image-outside-your-picks).
* **Image swaps.** You can replace an image you chose with another one, once in a rolling 30 days.
* **Invitations outside your email domain.** You can invite anyone, with any role you hold yourself.
* **CVE-remediated Chainguard Libraries versions.**
* **Ticket support** during business hours. Refer to [Get support](/get-started/get-support/).

After the upgrade, `chainctl starter status` and `chainctl starter add-images` work as they did on Starter.

Chainguard starts enforcing Team limits on January 1, 2027. Until then, Team storage and Checks and Workspaces compute keep running past their included amounts. Compute stops at 120,000 vCPU minutes (2,000 vCPU-hours) a month, or at the included amount if you created your organization with a personal email address. From January 1, Team pull tokens last at most 7 days, so use a CI identity for CI pipelines. Refer to [Chainguard self-serve plans](/get-started/self-serve/plans/#plan-limits).

## Add a catalog image outside your picks

On Team, you can add any application, base, or AI image from the catalog without using one of your 5 picks. You can pull its latest build, through the `latest` tag or `latest-dev` for the development variant, and any build that the latest one replaced in the last 14 days. Version tags such as `python:3.12` are refused. To pull every version of an image, make it one of your picks, which keep every build. FIPS, DevTools, and commercial images need an Enterprise plan.

1. Find the image's ID in the catalog. The `--name` flag matches every image whose name contains the text, so select the exact name. This example finds `python`:

    ```shell
    chainctl images catalog --name python -o json | jq -r '.[] | select(.name == "python") | .id'
    ```

1. Create a repository in your organization that syncs from the image. Replace `[[ORGANIZATION]]` with your organization's name or ID, and `[[IMAGE_ID]]` with the ID from the previous step:

    ```shell
    chainctl images repos create python --parent [[ORGANIZATION]] --source [[IMAGE_ID]]
    ```

1. When the repository has synced, pull the image's latest build:

    ```shell
    docker pull cgr.dev/[[ORGANIZATION]]/python:latest
    ```

A pull of an earlier build, or of a version tag such as `python:3.12`, returns an error like the following:

```output
DENIED: Team plan does not include earlier builds of catalog images outside your picked images; pull the image's latest build. Upgrade: https://www.chainguard.dev/pricing or run: chainctl plans update --plan enterprise
```

## How Team is billed

Team is billed monthly, in advance, on the 1st of each month (UTC), to the card you saved. Your first payment covers the rest of the month you upgrade in, prorated by the hour, and the full monthly fee follows on the 1st. Applicable tax is added. For the current price, refer to the [Chainguard pricing page](https://www.chainguard.dev/pricing).

Chainguard doesn't charge for usage past Team's included amounts. From January 1, 2027, Team stops at each limit instead, and you can buy Chainguard Credits to go past one. To check your usage, refer to [Usage, limits, and billing](/get-started/self-serve/usage-and-billing/).

## Change your card

To replace the card your plan is charged to, run `chainctl plans add-card`. It opens a page where you save a new card, without charging anything:

```shell
chainctl plans add-card
```

If the page shows **I'm purchasing as a business**, which depends on your billing country, you can also enter a business tax ID, such as a VAT number. The tax ID is saved with your billing details and appears on later invoices.

## Cancel Team

To cancel Team, contact Chainguard support. Refer to [Get support](/get-started/get-support/). Your organization moves back to Starter, which includes up to five images, so support asks which images to keep.

To move to an Enterprise plan instead, [contact Chainguard](https://www.chainguard.dev/contact).
