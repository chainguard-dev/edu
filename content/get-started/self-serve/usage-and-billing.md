---
title: "Usage, limits, and billing"
date: 2026-11-03T16:40:38+00:00
lastmod: 2026-12-22T18:03:12+00:00
linktitle: "Usage and billing"
description: "Check your Chainguard Starter or Chainguard Team organization's usage against its plan limits, respond to a refused request, and buy Chainguard Credits"
type: "article"
draft: false
weight: 18
toc: true
tags: ["Procedural"]
---

Every Chainguard Starter and Chainguard Team organization has [plan limits](/get-started/plan-types/self-serve-plans/#plan-limits). This page covers checking your usage against them, what to do when a request is refused, buying Chainguard Credits, and what Chainguard charges you for.

## Check your usage

To see your organization's plan, the products it can use, and any limits it's close to, run `chainctl plans describe`:

```shell
chainctl plans describe
```

To list every limit with its current usage, run `chainctl plans quotas list`:

```shell
chainctl plans quotas list
```

The following options narrow the list:

* `--near` shows only the limits you're close to or have reached.
* `--product` shows only the products you name, separated by commas, such as `images`, `libraries`, `checks`, `workspaces`, and `platform`.
* `--parent` names the organization to check, if you belong to more than one.

Usage figures include anything above an included amount. Until Chainguard enforces Team's storage limit on January 1, 2027, Team storage shows as unlimited. Image egress is shown in bytes. Checks and Workspaces compute is shown in vCPU-hours, rounded up. For each monthly allowance, such as image egress or compute, **Left** shows what remains this month, or how far you're over, and **Resets** shows the date the allowance starts again. In JSON, what's left is `max` minus `used`. If Chainguard can't measure a figure yet, the list shows a dash. Both commands accept `--output json`.

### Check usage from a script

Chainguard doesn't send you alerts as you approach a limit. To watch for limits from a scheduled job, run `chainctl plans quotas list` with `--near` and `--output json`, and read the JSON:

```shell
chainctl plans quotas list --near --output json
```

Don't rely on the exit status alone. Both `plans` commands exit with status 1 when usage is unavailable, even if `--near` shows no rows. With usage available, an empty `--near` list exits with status 0, which means no limit is near.

## When a request is refused

When a request would go past a plan limit, Chainguard refuses it and returns an error that names your plan and the limit, and what you've used or what you asked for. `chainctl` follows it with the `chainctl plans quotas list` command that shows the related limits. For example, the error message for a cooldown outside Team's range reads as follows:

```output
Team plan allows a library cooldown of 0 to 7 days (14 days requested). Upgrade: https://www.chainguard.dev/pricing or run: chainctl plans update --plan enterprise
```

To respond to a refusal, do one of the following:

* **Stay within the limit.** For example, if you're at the pull-token limit, revoke a token you no longer use before you create another one.
* **Wait for the monthly reset.** Monthly limits, such as image egress and package pulls, reset at the start of each calendar month, in UTC.
* **Upgrade.** On Starter, [upgrade to Chainguard Team](/get-started/self-serve/upgrade-team/). Team doesn't raise every limit, so check [Plan limits](/get-started/plan-types/self-serve-plans/#plan-limits) first. For example, Team has the same Workspaces session limits as Starter, and the same limits on Checks runs and VM sizes. On Team, [contact Chainguard](https://www.chainguard.dev/contact) about an Enterprise plan.
* **Ask Chainguard.** On either plan, to have more Workspaces sessions at a time, [contact Chainguard](https://www.chainguard.dev/contact).
* **Buy Chainguard Credits.** To go past a usage limit, such as image egress, storage, package pulls, Checks or Workspaces compute, or Guardener tokens, [buy Chainguard Credits](#buy-chainguard-credits).

A refusal stops only the next request. Work that's already running, such as an image pull, finishes.

## Buy Chainguard Credits

Chainguard Credits are a prepaid US dollar balance that pays for usage past your plan's monthly allowance. Your plan's allowance is always used first. Buying Credits is called a top-up.

Credits pay for image egress, storage, package pulls, Checks and Workspaces compute, and Guardener tokens. They don't lift limits on how many of something your organization can have, such as Checks runs or Workspaces sessions at a time, pull tokens, or unique library versions.

To buy Credits, run `chainctl plans top-up` with `--amount` set to the number of US dollars to spend:

```shell
chainctl plans top-up --amount 100
```

`--amount` takes whole US dollars from 25 to 5,000, and defaults to 100. Applicable tax is added. The following options also apply:

* `--parent` names the organization to buy Credits for, if you belong to more than one.
* `--no-browser` prints the checkout page's URL instead of opening it in a browser.
* `--yes` skips the confirmation prompt on later purchases.

What happens next depends on whether your organization has bought Credits before:

* **First purchase.** `chainctl` opens a checkout page where an owner of the organization enters a card. The page states the terms you agree to, and the card is charged once for the balance. It isn't charged again to refill the balance.
* **Later purchases.** `chainctl` states what it will charge the card on file and asks you to confirm. Your balance grows once the payment succeeds. Usage that ran past an earlier balance is deducted from the new balance first.

Unused Credits expire a year after purchase.

If the connection drops or the outcome of a charge is otherwise unclear, `chainctl` prints a request ID. Rerun the command with the same `--amount` and that request ID so you're charged at most once, replacing `REQUEST_ID` with the ID `chainctl` printed:

```shell
chainctl plans top-up --amount 100 --request-id REQUEST_ID
```

## What Chainguard charges for

Chainguard charges the Team plan fee to the card you save, monthly in advance. Refer to [How Team is billed](/get-started/self-serve/upgrade-team/#how-team-is-billed). Each purchase of [Chainguard Credits](#buy-chainguard-credits) is charged once to the card on file.

Starter is free. Applicable tax is added to every charge. For prices, refer to the [Chainguard pricing page](https://www.chainguard.dev/pricing).
