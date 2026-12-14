---
title: "Promotion codes for Chainguard Team"
date: 2026-12-10T12:00:00+00:00
lastmod: 2026-12-14T12:00:00+00:00
linktitle: "Team promotion codes"
description: "How a promotion code for Chainguard Team works: what it covers, how to redeem it with chainctl, which organizations and cards can use one, and what happens when a code is refused"
type: "article"
draft: false
weight: 17
toc: true
tags: ["chainctl", "Procedural", "FAQ"]
---

A promotion code for [Chainguard Team](/get-started/self-serve/plans/) waives the monthly Team fee for a set number of months. You redeem it with `chainctl` when you upgrade a Chainguard Starter organization to Team. This page covers what a code gives you, how to redeem one, the rules a code follows, and what happens if a code is refused.

## What a promotion code gives you

A promotion code waives the monthly Team fee for the number of months on the code. For the fee, refer to the [Chainguard pricing page](https://www.chainguard.dev/pricing). Your organization gets everything Team includes from the start. Refer to [What changes when you upgrade](/get-started/self-serve/upgrade-team/#what-changes-when-you-upgrade).

When the free months end, billing starts on its own. You don't need to do anything, and the card you saved at checkout is charged:

* The first charge covers the rest of that month, prorated by the hour.
* After that, the full Team fee is charged on the 1st of each month (UTC).

For example, if you redeem a 3-month code on October 4, Team is free until January 4. On January 4, your card is charged for January 4 to February 1. From February 1, you're charged the full fee on the 1st of each month. Applicable tax is added to each charge.

Usage past Team's included amounts isn't billed, during the free months or after them. When your organization reaches a limit, that usage stops until you buy more Chainguard Credits.

The code waives only the Team fee. Anything else you buy, such as Chainguard Credits, is billed as usual from the start. For how Team is billed, refer to [How Team is billed](/get-started/self-serve/upgrade-team/#how-team-is-billed).

## Redeem a promotion code

You can redeem a promotion code only with `chainctl`. The Chainguard Console and the checkout page don't have a field for a code.

Before you begin, make sure you meet the requirements in [Upgrade to Chainguard Team](/get-started/self-serve/upgrade-team/#before-you-begin). You also need `chainctl` v0.2.428 or later, the first version with the `--promotion-code` flag. To check yours, run `chainctl version`. To update `chainctl`, run `sudo chainctl update`, or `brew upgrade chainctl` if you installed it with Homebrew.

To redeem a code, complete the following steps:

1. Run `chainctl plans update` with `--plan team` and your code. Replace `[[CODE]]` with your promotion code. Codes aren't case-sensitive:

    ```shell
    chainctl plans update --plan team --promotion-code [[CODE]]
    ```

    `chainctl` checks the code, prints the terms of the promotion, and asks whether you accept them. If the code isn't valid, or your organization has already used a promotion code, `chainctl` says so before it opens the checkout page.

    If you belong to more than one organization, add `--parent` with the name of the organization to upgrade.

1. In the checkout page that opens in your browser, enter your card's details and billing address, select the checkbox to accept the terms, then save your card. Type the card number in directly rather than choosing a saved wallet card, such as one from Apple Pay or Google Pay. Refer to [Cards you can use](#cards-you-can-use).

    Saving the card doesn't charge it.

1. Wait for your organization to move to Team. With a promotion code, the move happens once the card is saved, not after a payment, and usually takes a minute or two. While you wait, `chainctl` checks for the upgrade and refreshes your credentials so they carry the `owner` role that the upgrade gives you.

    If your organization hasn't moved to Team after 5 minutes, `chainctl` prints a note that the code was probably refused and keeps waiting. Refer to [If your code is refused after you save your card](#if-your-code-is-refused-after-you-save-your-card).

1. Confirm the upgrade:

    ```shell
    chainctl plans describe
    ```

    The output names the Team plan.

If you're working on a machine without a browser, such as over SSH, add `--no-browser`. The command prints the checkout page's URL, which you can open on another device.

## Rules for promotion codes

Each promotion code follows these rules:

* **One promotion per organization, ever.** An organization that has used a promotion code can't use another one, even if it cancelled Team since.
* **One promotion per card, ever.** A card that has been used with a promotion code can't be used with another one, in any organization.
* **New Team purchases only.** An organization that's already on Team can't add a promotion code.
* **Codes can expire.** After a code's end date, it's no longer valid.

### Cards you can use

The following cards can't be used with a promotion code:

* Prepaid cards.
* Cards that fail the security code (CVC) check.
* Cards saved through Apple Pay, Google Pay, or another digital wallet.

A digital wallet gives the checkout a card number that's specific to your device, not your card's own number. The same card added to two phones looks like two different cards, so Chainguard can't check that it hasn't been used with a promotion code before. To use a code, enter your card's details directly on the checkout page.

These rules apply only when you check out with a promotion code. Without one, you can use any card the checkout page accepts.

## If your code is refused after you save your card

Some checks can only run once your card is saved, such as whether the card has been used with a promotion code before, or whether it was saved through a digital wallet. If your code is refused at that point:

* Your organization stays on Starter.
* Nothing is charged. Chainguard never switches you to the full price on its own.
* Chainguard emails your organization the reason the code was refused.

The checkout page still shows that your card was saved, because the refusal happens afterward.

To try again, [upgrade to Team](/get-started/self-serve/upgrade-team/) with another card that meets the rules, or without the promotion code at the regular price. If your organization has already used a promotion code, check out without one.

## Frequently asked questions

### Can I cancel during the free months?

Yes. Cancel the same way as any Team plan. Refer to [Cancel Team](/get-started/self-serve/upgrade-team/#cancel-team). If you cancel before the free months end, your organization keeps Team until they end, then moves back to Starter. You aren't charged the Team fee. Your organization can't use another promotion code later.

### When is my card first charged?

Your card is first charged when the free months end, counted to the hour from when you saved your card. That first charge covers the rest of that month. After it, the full Team fee is charged on the 1st of each month. Refer to [What a promotion code gives you](#what-a-promotion-code-gives-you).

### Can I use a promotion code if my organization is already on Team?

No. Promotion codes are only for organizations moving to Team for the first time. An organization that had Team before and cancelled can't use one either.

### Can I use a code in the Chainguard Console?

No. The Console's upgrade doesn't take a promotion code. Use `chainctl plans update --plan team --promotion-code [[CODE]]`.
