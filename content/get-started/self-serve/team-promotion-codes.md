---
title: "Promotion codes for Chainguard Team"
date: 2026-12-10T12:00:00+00:00
lastmod: 2026-12-15T14:58:42+00:00
linktitle: "Team promotion codes"
description: "How a promotion code for Chainguard Team works: what it covers, how to redeem it with chainctl, which organizations and cards can use one, and what happens when Chainguard refuses a code"
type: "article"
draft: false
weight: 17
toc: true
tags: ["chainctl", "Procedural", "FAQ"]
---

A promotion code for [Chainguard Team](/get-started/self-serve/plans/) waives the monthly Team fee for a set number of months. You redeem it with `chainctl` when you upgrade a Chainguard Starter organization to Team. This page covers what a code gives you, how to redeem one, the rules a code follows, and what happens if Chainguard refuses a code.

## What a promotion code gives you

A promotion code waives the monthly Team fee for the number of months on the code. For the fee, refer to the [Chainguard pricing page](https://www.chainguard.dev/pricing). Your organization gets everything Team includes from the start. For details, refer to [What changes when you upgrade](/get-started/self-serve/upgrade-team/#what-changes-when-you-upgrade).

When the free months end, billing starts on its own. You don't need to do anything, and Chainguard charges the card you saved at checkout:

* The first charge covers the rest of that month, prorated by the hour.
* After that, Chainguard charges the full Team fee on the 1st of each month (UTC).

For example, if you save your card with a 3-month code on October 4, Team is free until January 4. On January 4, Chainguard charges your card for January 4 to February 1. From February 1, Chainguard charges the full fee on the 1st of each month. Each charge includes applicable tax.

To avoid the first charge, cancel at least five calendar days before the free months end. Refer to [Can I cancel during the free months?](#can-i-cancel-during-the-free-months)

Chainguard doesn't bill for usage past Team's included amounts, during the free months or after them. Chainguard starts enforcing Team limits on January 1, 2027. From then, usage stops at each limit, and you can buy Chainguard Credits to go past one. Refer to [Chainguard self-serve plans](/get-started/self-serve/plans/#plan-limits).

The code waives only the Team fee. Chainguard bills anything else you buy, such as Chainguard Credits, as usual from the start. For how Team is billed, refer to [How Team is billed](/get-started/self-serve/upgrade-team/#how-team-is-billed).

## Redeem a promotion code

You can redeem a promotion code only with `chainctl`. The Chainguard Console and the checkout page don't have a field for a code.

Before you begin, make sure you meet the requirements in [Upgrade to Chainguard Team](/get-started/self-serve/upgrade-team/#before-you-begin). You also need `chainctl` v0.2.428 or later, the first version with the `--promotion-code` flag. To check yours, run `chainctl version`. To update `chainctl`, run `sudo chainctl update`, or `brew upgrade chainctl` if you installed it with Homebrew. If you installed `chainctl` with Homebrew before November 24, 2026, you have the formula, which stays at version 0.2.407, so first [move to the cask](/platform/chainctl-usage/how-to-install-chainctl/#move-a-formula-installation-to-the-cask).

To redeem a code, complete the following steps:

1. Run `chainctl plans update` with `--plan team` and your code. Replace `[[CODE]]` with your promotion code, which isn't case-sensitive:

    ```shell
    chainctl plans update --plan team --promotion-code [[CODE]]
    ```

    `chainctl` checks the code, prints the terms of the promotion, and asks whether you accept them. If the code isn't valid, or your organization has already used this code, `chainctl` says so before it opens the checkout page.

    If you belong to more than one organization, add `--parent` with the name of the organization to upgrade.

    If you're working on a machine without a browser, for example over SSH, add `--no-browser`. The command prints the checkout page's URL, which you can open on another device.

1. On the checkout page that opens in your browser, enter your card's details and billing address, select the checkbox to accept the terms, then save your card. Type the card number in directly rather than choosing a saved wallet card, such as one from Apple Pay or Google Pay. Refer to [Cards you can't use](#cards-you-cant-use).

    Saving the card doesn't charge it.

1. Wait for your organization to move to Team. With a promotion code, the move happens once you save the card, not after a payment, and usually takes a minute or two. While you wait, `chainctl` checks for the upgrade and refreshes your credentials so they carry the `owner` role that the upgrade gives you.

    If your organization hasn't moved to Team 5 minutes after the checkout page opens, `chainctl` prints a note that Chainguard probably refused the code and keeps waiting. Refer to [If your code is refused after you save your card](#if-your-code-is-refused-after-you-save-your-card).

1. Confirm the upgrade:

    ```shell
    chainctl plans describe
    ```

    The output names the Team plan.

## Rules for promotion codes

Each promotion code follows these rules:

* **Each organization can use a code once.** An organization that has used a promotion code can't use the same code again, even if it has since canceled Team.
* **Each card works with a code once.** After someone uses a card with a promotion code, no one can use that card with the same code again, in any organization.
* **Only Starter organizations can use a code.** An organization that's already on Team can't add a promotion code.
* **Codes can expire.** After a code's end date, it's no longer valid.
* **Some codes have extra conditions.** For example, a code might be only for first-time customers.

### Cards you can't use

You can't use the following cards with a promotion code:

* Prepaid cards
* Cards that fail the security code (CVC) check
* Cards saved through Apple Pay, Google Pay, or another digital wallet

A digital wallet gives the checkout a card number that's specific to your device, not your card's own number. The same card added to two phones looks like two different cards, so Chainguard can't check whether someone already used it with a promotion code. To use a code, enter your card's details directly on the checkout page.

The checkout page refuses a prepaid card, so you can enter another card right away. If a prepaid card gets past the checkout page, Chainguard refuses the code after you save the card. Chainguard checks the other rules after you save your card.

These rules apply only when you check out with a promotion code. Without one, you can use any card the checkout page accepts.

## If your code is refused after you save your card

Chainguard checks most of the rules only after you save your card. If Chainguard refuses your code at that point:

* Your organization stays on Starter.
* Chainguard doesn't charge anything, and never switches you to the full price on its own.
* Chainguard emails your organization the reason it refused the code.

The checkout page still shows your card as saved, because the refusal happens afterward.

The email gives one of the following reasons:

* Your organization has already used this code.
* The card has already been used with this code.
* The card was added through Apple Pay, Google Pay, or another digital wallet.
* The card is a prepaid card.
* The card's security code (CVC) didn't match the card.
* Chainguard couldn't verify the card.
* The code ended before your checkout finished.

If the reason is about the card, run the same `chainctl plans update` command again and type in the details of a different credit or debit card. If your organization has already used the code, or the code has ended, [upgrade to Team](/get-started/self-serve/upgrade-team/) without the code, at the regular price.

## Frequently asked questions

### Can I cancel during the free months?

Yes. Cancel the same way as any Team plan. Refer to [Cancel Team](/get-started/self-serve/upgrade-team/#cancel-team). To avoid a charge, cancel at least five calendar days before the free months end. Your organization keeps Team until they end, then moves back to Starter, and Chainguard doesn't charge you the Team fee. If you cancel later than that, Chainguard can charge your card when the free months end. Your organization can't use the same code again.

### When is my card first charged?

Chainguard first charges your card when the free months end, counting to the hour from when you saved it. That first charge covers the rest of that month. After that, Chainguard charges the full Team fee on the 1st of each month. Refer to [What a promotion code gives you](#what-a-promotion-code-gives-you).

### Can I use a promotion code if my organization is already on Team?

No. Only a Starter organization can use a promotion code.

### Can I use a code in the Chainguard Console?

No. The Console's upgrade flow doesn't accept a promotion code. Use `chainctl plans update --plan team --promotion-code [[CODE]]`.
