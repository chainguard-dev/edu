---
title: "Chainguard Libraries policies"
linktitle: "Library policies"
aliases:
  - /chainguard/chainguard-repository/libraries-policies/
description: "Configure and enforce policies that control which Chainguard Libraries package versions your organization can pull, in the Chainguard Console or with chainctl"
type: "article"
date: 2026-07-31T00:00:00+00:00
lastmod: 2026-12-04T16:37:21+00:00
draft: false
tags: ["Chainguard Libraries"]
menu:
  docs:
    parent: "libraries"
    weight: 003
toc: true
---

Chainguard Libraries policies enable you to filter and restrict package versions pulled through Chainguard Repository.

Policies can delay newly published upstream packages, block specific packages or versions, and allow deliberate exceptions to an otherwise denied package. Policies apply to an ecosystem and are evaluated when packages are pulled. Users with the Owner role can create, enable, disable, and list library policies. Enabling, changing, and disabling a policy each act on the policy's binding. To enable a policy, you need the Owner role or the `policies.binding.create` capability. To change a binding, such as to switch a policy from preview to enforce mode, you need `policies.binding.update`, and to disable a policy, `policies.binding.delete`. The Owner role includes all three. Policies only take effect for an ecosystem when [upstream fallback](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls) is enabled for it. They then apply to all packages pulled through Chainguard Repository, Chainguard-built and upstream alike.
<!-- TODO(console): confirm the capabilities for creating, deleting, and viewing policies. -->

A policy enabled for your organization applies to its default repository and
to every named repository that has no policy of its own. A JavaScript or Java
repository can have its own policy, enabled with `--parent` set to the
repository, such as `example.com/prod`. The organization's block list and
malware blocking still apply in that repository. Named repositories are in
beta; refer to [Repositories](/chainguard/libraries/repositories/overview/#policies-and-access).
In the Console, you can't set a policy on a named repository. Use `chainctl`
with `--parent` instead.

One custom policy per ecosystem can be enabled at a time. This policy should include all the rules you need, which may include a cooldown period, package block rules, and any allow rules.

> **Note**: [Upstream fallback](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls) must be enabled for an ecosystem before you can use library policies. Library policies require `chainctl` v0.2.313 or newer; refer to the [`chainctl` documentation](/get-started/getting-started-with-chainctl/#update-chainctl-to-the-latest-release) for instructions on updating.

## Manage policies in the Chainguard Console or with chainctl

{{< beta feature="Managing policies in the Chainguard Console" >}}

You can manage library policies in the [Chainguard Console](https://console.chainguard.dev) or with `chainctl`. Each task on this page shows both methods, where the Console supports the task. In the Console, policies are on the **Repositories** page. To open it, click **Repositories** in the left sidebar. The page has three tabs:

* **Policies**: Create and view your organization's policies, turn them on or off, switch between preview and enforce mode, and change settings such as the cooldown period.
* **Overrides**: View, create, and delete [overrides](#exceptions-to-a-policy).
* **Activities**: Review the decisions your policies made, including the packages a policy in preview mode would have blocked.

The **Repositories** page covers container image policies as well as library policies. For container image policies, refer to [Container pull policies](/chainguard/chainguard-repository/container-policies/).

## Policy types and definitions

This page uses the following terms:

* **Policy**: A reusable set of rules that determines whether a package or version is allowed.
* **Ecosystem**: The package ecosystem to which a policy applies: Java, JavaScript, or Python.
* **Preview mode**: Records what a policy would block without preventing package installs. In the Console, this mode is called **Dry run**.
* **Enforce mode**: Blocks packages that violate the policy.
* **Override**: A standalone waiver that lets one package, or one package version, through one policy. Creating an override doesn't change the policy.

Chainguard Libraries supports the following types of policy rules:

* **Cooldown**: Delays newly published package versions for a set number of days after the upstream registry publish date. The cooldown only applies when upstream fallback is enabled, and then to Chainguard-built and upstream packages alike. Cooldowns end at 00:00 UTC, as described in [When a version becomes available](#when-a-version-becomes-available).
* **Block**: Deny a package or version outright. Use a block rule when your organization never wants to allow a package or version.
* **Allow**: Permit a package or version that would otherwise be denied by a cooldown policy or malware and greyware blocking. An allow rule is an entry in the policy's allow list.
    * An allow rule takes precedence over a block rule.

To let a package through without changing your policy, create an [override](#exceptions-to-a-policy) instead.

## Identify packages with a purl

Library policies use [package URLs](https://spdx.github.io/spdx-spec/v3.0.1/annexes/pkg-url-specification/), or purls, to identify packages across ecosystems:

* Python: `pkg:pypi/[[NAME]]`
    * Example: `pkg:pypi/requests`
* JavaScript: `pkg:npm/[[NAME]]` or `pkg:npm/%40[[SCOPE]]/[[NAME]]` for scoped packages
    * Example: `pkg:npm/lodash` or `pkg:npm/%40angular/core`
* Java: `pkg:maven/[[GROUP]]/[[ARTIFACT]]`
    * Example: `pkg:maven/com.fasterxml.jackson.core/jackson-databind`

Omit the version to match all versions of the package.

Append `@[[VERSION]]` to target one version. For example:

* `pkg:pypi/requests@2.31.0`
* `pkg:npm/lodash@4.17.20`, `pkg:npm/%40angular/core@17.0.0`
* `pkg:maven/com.fasterxml.jackson.core/jackson-databind@2.15.0`

## Manage policies

### Create a policy

When you create a policy, you give it a name and set its rules. With `chainctl`, you set a cooldown period, block rules, and allow rules with flags. In the Console, you write the rules as a policy expression. You use the name to enable the policy, to describe it, and to [create overrides](#create-an-override) for it. A new policy has no effect until you [enable it](#enable-a-policy).

{{< tabs label="Method for creating a policy" >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. Click **Create custom policy**.
1. In the resource drop-down, select the ecosystem the policy applies to: **Java**, **JavaScript**, **Python**, or **.NET**.
1. Enter a name and a description for the policy.
1. Enter the policy expression, written in Rego.
1. Optional: Declare the parameters the policy accepts.
1. Click **Create policy**.

The Console uses the same form for library and container image policies. For the structure of a policy expression, refer to [Writing custom policies](/chainguard/chainguard-repository/container-policies/#writing-custom-policies). <!-- TODO(console): the input fields documented there are for container images. Confirm which input fields a library policy expression can read. -->

{{< /tab >}}

{{< tab title="chainctl" >}}

Use `chainctl libraries policy create`. Set the policy's name with `--name`, and its rules with `--cooldown-days`, `--block`, and `--allow`. For example, the following command creates a policy named `team-policy` with a 2-day cooldown and a block rule:

```bash
chainctl libraries policy create --name=team-policy \
  --cooldown-days=2 \
  --block=purl=pkg:pypi/colourama
```

For more examples, refer to [Cooldown policies](#cooldown-policies), [Block policies](#block-policies), and [Add an allow rule to a policy](#add-an-allow-rule-to-a-policy).

{{< /tab >}}

{{< /tabs >}}

### Preview a policy

To understand the impact of a policy before you enforce it, enable it in preview mode. In preview mode, installs continue to succeed, but Chainguard records *what would have been blocked* over the last 30 days if the policy had been enforced.

{{< tabs label="Method for previewing a policy" >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. In the policy's row, click the three-dot menu, then click **Edit**.
1. Scroll down to the **Mode** drop-down, and select **Dry run**. The Console calls preview mode *dry run*.
1. Click **Update binding**.

To see what the policy would have blocked, refer to [Check blocked packages](#check-blocked-packages).

{{< /tab >}}

{{< tab title="chainctl" >}}

Use `--mode=PREVIEW` with the `chainctl libraries policy enable` command. In the following example, a policy called `3day-cooldown` has already been created. To preview what would have been blocked if that policy had been enforced, run this command:

```bash
chainctl libraries policy enable 3day-cooldown --ecosystem=JAVASCRIPT --mode=PREVIEW
```

This returns a list of successful installs that would have been blocked by this policy over the last 30 days.

{{< /tab >}}

{{< /tabs >}}

### Enable a policy

After creating a policy, enable it in enforce mode for the ecosystem where you want to apply it.

{{< tabs label="Method for enabling a policy" >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. In the policy's row, click the three-dot menu, then click **Edit**.
1. Scroll down to the **Mode** drop-down, and select **Enforce**.
1. Click **Update binding**.

To move a policy from preview mode to enforce mode, follow the same steps.

{{< /tab >}}

{{< tab title="chainctl" >}}

Use `--mode=ENFORCE` with the `chainctl libraries policy enable` command. For example:

```bash
chainctl libraries policy create --name=disable-cooldown --cooldown-days=0
chainctl libraries policy enable disable-cooldown --ecosystem=JAVASCRIPT --mode=ENFORCE
```

{{< /tab >}}

{{< /tabs >}}

### Disable a policy

Disabling a policy deletes its binding, so the policy no longer applies to package pulls. The policy itself stays available, and you can enable it again later. To disable a policy, you need the Owner role or the `policies.binding.delete` capability.

{{< tabs label="Method for disabling a policy" >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. In the policy's row, click the three-dot menu, then click **Edit**.
1. Scroll down to the **Mode** drop-down, and select **Off**.
1. Click **Update binding**.
1. To confirm, click **Turn off**.

{{< /tab >}}

{{< tab title="chainctl" >}}

Use `chainctl libraries policy disable`. For example, to disable a policy named `team-policy` for JavaScript:

```bash
chainctl libraries policy disable team-policy --ecosystem=JAVASCRIPT
```

If you omit `--mode`, the command deletes both the enforce and preview bindings for the ecosystem. To delete only one, add `--mode=ENFORCE` or `--mode=PREVIEW`.

{{< /tab >}}

{{< /tabs >}}

<!-- TODO(console): a policy can have both an ENFORCE and a PREVIEW binding for one ecosystem (chainctl disable deletes both when --mode is omitted). Confirm what selecting Off in the Console deletes, and how the Mode drop-down shows a policy with both bindings. -->

### Describe a policy

To see a policy in detail, open its details in the Console or describe it with `chainctl`.

{{< tabs label="Method for describing a policy" >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. Click the policy's row.

The details show the policy's mode, its parameters, its resource type, the organization or folder it applies to, and when it was last updated. <!-- TODO(console): confirm field list (EXP-636). Does the drawer also show the block and allow lists? -->

{{< /tab >}}

{{< tab title="chainctl" >}}

Use `chainctl libraries policy describe`. For example, to see the details of a policy named `disable-cooldown`:

```bash
chainctl libraries policy describe disable-cooldown
```

This command returns a list of what is included in the policy, such as [blocked packages](#block-a-package-or-version), [packages on your allow list](#add-an-allow-rule-to-a-policy), and the [cooldown policy](#create-and-enable-a-cooldown-policy).

{{< /tab >}}

{{< /tabs >}}

### List policies and verify bindings

List your policies to see which ones are active and how each is configured.

{{< tabs label="Method for listing policies" >}}

{{< tab title="Chainguard Console" >}}

On the **Repositories** page, open the **Policies** tab. The tab lists every policy for your organization and shows whether each one is enforcing or in preview mode. A policy you created has a **Custom** label next to its name.

You can't change or delete a Chainguard-managed policy, but you can change its binding: whether it's enabled and its mode. To change a binding, or to change or delete a custom policy, click the three-dot menu in the policy's row, then click **Edit** or **Delete**.

To show only the policies for one ecosystem, filter the list by resource type and select **Java**, **JavaScript**, **Python**, or **.NET**. To show every policy again, select **All**.

{{< /tab >}}

{{< tab title="chainctl" >}}

To verify which policy is active and its cooldown settings, run the following:

```bash
chainctl libraries policy binding list
```

To list all available policies, including policies that are not active, run the following:

```bash
chainctl libraries policy list
```

Prior to `chainctl` version 0.2.291, cooldown policies were enabled via the `chainctl entitlements command`. Cooldown policies configured prior to this version of `chainctl` are migrated under the new `chainctl libraries policies` system.

{{< /tab >}}

{{< /tabs >}}

### Delete a policy

You can delete a custom policy, but not a Chainguard-managed policy. Deleting a policy also removes its bindings and every override for it. You can't recover a deleted policy.

{{< tabs label="Method for deleting a policy" >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. Find the policy. A policy you created has a **Custom** label next to its name.
1. In the policy's row, click the three-dot menu, then click **Delete**.
1. To confirm, click **Delete policy**.

{{< /tab >}}

{{< tab title="chainctl" >}}

Use `chainctl libraries policy delete`. For example, to delete a policy named `team-policy`:

```bash
chainctl libraries policy delete team-policy
```

{{< /tab >}}

{{< /tabs >}}

## Cooldown policies

The default cooldown period is 7 days. It applies only when upstream fallback is enabled for the ecosystem, and then to Chainguard-built and upstream packages alike. You cannot change the default policy, but you can create and enable a new policy to replace the default, within the range your plan allows.

> **Note**: While a version is inside the cooldown window, Chainguard withholds it from the package's metadata, not only from installs. The version does not appear in version listings, and metadata such as its publish time is absent. Only a request for the exact version returns the block reason. Automated tooling that reads version metadata to decide whether a fix is available can misread a withheld version as one that does not exist. For how this surfaces in each package manager, see [Error messages](/chainguard/libraries/troubleshooting/errors/).

### When a version becomes available

The cooldown cutoff moves forward once a day, at 00:00 UTC. A version becomes available at the first 00:00 UTC after its cooldown period has fully passed, counted from its upstream publish time. Every version whose cooldown ends on the same UTC day becomes available at the same moment, rather than one by one throughout the day.

As a result, a version can wait up to 24 hours longer than the configured number of days. With the default 7-day cooldown, a version waits at least 7 days and up to 8 days.

For example, with a 7-day cooldown, a version published upstream at 14:00 UTC on October 15 completes its cooldown at 14:00 UTC on October 22. It becomes available at 00:00 UTC on October 23.

To check when a blocked version becomes available, see [Check blocked packages](#check-blocked-packages). To get a version sooner, [make an exception for that version](#exceptions-to-a-policy), except on the Starter plan, which doesn't allow overrides.

### Cooldown limits by plan

Your organization's plan sets the cooldown periods you can choose and whether you can [make an exception to the cooldown](#exceptions-to-a-policy) for a package version. These limits apply from November 4, 2026, to every organization on each plan, whatever its creation date.

| Plan | Cooldown period | Cooldown overrides |
| ---- | --------------- | ------------------ |
| Starter | Fixed at 7 days | Not allowed |
| Team | 0 to 7 days | Allowed |
| Enterprise | 0 to 30 days | Allowed |

The Starter plan is the free plan described in [Chainguard plans](/get-started/self-serve/plans/).

Chainguard checks the limits when you create a policy, change a policy's cooldown period, add a cooldown override, or enable a policy in enforce mode. The limits don't change a cooldown that's already in force.

If a request falls outside your plan's limits, Chainguard refuses it. The error message names your plan's limit and what you requested. For example, a Team organization that tries to set a 14-day cooldown gets this message:

```output
Team plan allows a library cooldown of 0 to 7 days (14 days requested). Upgrade: https://www.chainguard.dev/pricing or run: chainctl plans update --plan enterprise
```

A Starter organization that tries to add a cooldown override gets this message:

```output
Starter plan allows only a library cooldown of 7 days (a cooldown bypass for pkg:npm/undici@8.4.1 requested). Upgrade: https://www.chainguard.dev/pricing or run: chainctl plans update --plan team
```
<!-- TODO(console): does a Starter organization see the same message in the Console, or is the Create override button unavailable? -->

### Create and enable a cooldown policy

When upstream fallback is enabled, users with the Owner role can set a cooldown period. The cooldown period provides an additional layer of defense on top of malware and greyware scanning, giving the broader security community time to surface threats that may not be immediately detectable.

{{< tabs label="Method for setting a cooldown period" >}}

{{< tab title="Chainguard Console" >}}

To set the cooldown period in a new policy, enter the number of cooldown days when you [create the policy](#create-a-policy).

To change the cooldown period of an existing policy:

1. On the **Repositories** page, open the **Policies** tab.
1. Find the policy. A policy you created has a **Custom** label next to its name.
1. In the policy's row, click the three-dot menu, then click **Edit**.
1. Enter the number of cooldown days. <!-- TODO(console): the Console form takes a policy expression and optional parameters, not a cooldown field. Confirm how to set or change a cooldown period in the Console, then rewrite this tab and the Disable cooldown tab. -->
1. Click **Update policy**.

Then [enable the policy](#enable-a-policy). To see the effect before you enforce it, set the policy's mode to **Dry run**, as described in [Preview a policy](#preview-a-policy).

{{< /tab >}}

{{< tab title="chainctl" >}}

In the following example, a 10-day cooldown policy is created, then it is enforced on the JavaScript ecosystem:

```bash
chainctl libraries policy create --name=js-cooldown --cooldown-days=10
chainctl libraries policy enable js-cooldown --ecosystem=JAVASCRIPT --mode=ENFORCE
```

To see the effect before you enforce it, use `--mode=PREVIEW`. In preview mode, installs continue to succeed, but Chainguard records what *would have been blocked* if the policy were enforced.

{{< /tab >}}

{{< /tabs >}}

### Disable cooldown

To disable the cooldown, set it to 0.

{{< tabs label="Method for disabling the cooldown" >}}

{{< tab title="Chainguard Console" >}}

Follow the steps in [Create and enable a cooldown policy](#create-and-enable-a-cooldown-policy), and set the number of cooldown days to `0`.

{{< /tab >}}

{{< tab title="chainctl" >}}

In the following example, the policy is created, then it is enforced on the Java ecosystem:

```bash
chainctl libraries policy create --name=no-cooldown --cooldown-days=0
chainctl libraries policy enable no-cooldown --ecosystem=JAVA --mode=ENFORCE
```

{{< /tab >}}

{{< /tabs >}}

## Block policies

### Block a package or version

Create a custom policy with one or more `--block` entries to deny packages explicitly. Block rules are helpful if your organization has deliberately decided not to allow certain packages. To understand the impact before enforcing a block, [preview the policy](#preview-a-policy). <!-- TODO(console): if the Console's policy form sets block rules, add Console tabs to this section. -->

For example, if your organization standardizes on React and wants to prevent teams from pulling in Angular, you can add a `--block` entry for each Angular package you want to deny. In the following example, a policy called `team-policy` has previously been created, and this command is run to update the policy to add blocks of specific Angular packages:

```bash
chainctl libraries policy update team-policy \
  --block=purl=pkg:npm/%40angular/core \
  --block=purl=pkg:npm/%40angular/common \
  --block=purl=pkg:npm/%40angular/router
chainctl libraries policy enable team-policy --ecosystem=JAVASCRIPT --mode=ENFORCE
```

To block one specific version, include the version in the purl. For example, if a particular release is flagged with a known vulnerability that you want to block within your organization, you can block just the affected version while allowing the other versions. Use a command like the following:

```bash
chainctl libraries policy update team-policy \
  --block=purl=pkg:npm/ua-parser-js@0.7.29
chainctl libraries policy enable team-policy --ecosystem=JAVASCRIPT --mode=ENFORCE
```

To block all versions of a package, omit the version. For example, the following command updates the existing `team-policy` to add a block of all versions of a package. Replace `[[NAME]]` with the package's name:

```bash
chainctl libraries policy update team-policy \
  --block=purl=pkg:pypi/[[NAME]]
chainctl libraries policy enable team-policy --ecosystem=PYTHON --mode=ENFORCE
```

You can also combine `block` rules with a custom cooldown in the same policy. The following example creates a policy that blocks `colourama`, a typosquat of the `colorama` package. In addition, a cooldown is included:

```bash
chainctl libraries policy create --name=team-policy \
  --cooldown-days=2 \
  --block=purl=pkg:pypi/colourama
chainctl libraries policy enable team-policy --ecosystem=PYTHON --mode=ENFORCE
```

### Check blocked packages

Review what your organization's policies have blocked, and what a policy in preview mode would have blocked.

{{< tabs label="Method for checking blocked packages" >}}

{{< tab title="Chainguard Console" >}}

On the **Repositories** page, open the **Activities** tab. The tab lists the decisions your policies made. Each decision shows the artifact, the policy, the result, the reason, when the decision was made, and the identity that requested the package. <!-- TODO(console): the PRD rated the identity column "Should", so confirm it shipped. --> The result is one of the following:

* **Blocked**: A policy in enforce mode blocked the package.
* **Would block**: A policy in preview mode would have blocked the package.
* **Allowed**: The policy allowed the package.

To narrow the list, filter it by resource, mode, result, or time period. For example, to see what your preview policies would have blocked, filter by the **Dry run** mode and the **Would block** result.

To let a blocked package through, you can create an override from its row. When you can create an override for an artifact, the **Actions** column shows **+ Create override**. Refer to [Create an override](#create-an-override).

{{< /tab >}}

{{< tab title="chainctl" >}}

Use `chainctl libraries packages blocked` to review what has been blocked by your organization's policy. By default, this shows pull events that were blocked under any enforced policies. For example:

```bash
chainctl libraries packages blocked --ecosystem=JAVASCRIPT
```

For versions blocked by a cooldown, the output shows when each version becomes available. The `UNBLOCKS` column in the default table output shows the date, and the `unblocksAt` field in `--output json` shows the exact time, which is 00:00 UTC on that date. Versions blocked by malware detection or a block rule show `never (flagged)` or `never (policy)`, because they don't become available on their own.

If you have policies enabled in preview mode, you can check successful pulls that *would have been blocked* in the last 30 days if the policy were to be enforced. For example:

```bash
chainctl libraries policy enable example-policy --ecosystem=JAVASCRIPT --mode=PREVIEW
chainctl libraries packages blocked --mode=PREVIEW --ecosystem=JAVASCRIPT
```

Replace `example-policy` with the name of the policy you want to preview.

{{< /tab >}}

{{< /tabs >}}

To check packages that have been blocked by [Chainguard's global malware/greyware blocklist](/chainguard/libraries/introduction/overview/#malware-and-greyware-detection), use [`chainctl libraries packages malware list`](/platform/chainctl/chainctl-docs/chainctl_libraries_packages_malware_list/).

## Exceptions to a policy

You can let a package or version through a policy that would otherwise deny it in two ways: with an override or with an allow rule. The two aren't interchangeable:

| | Override | Allow rule |
| --- | --- | --- |
| What it is | A standalone waiver for one named policy and one package | An entry in a library policy's allow list |
| Effect on the policy | None. The override is a separate object. | Changes the policy's rules |
| Reason | Required | Required only for malware and greyware exceptions |
| Managed in | The Console **Overrides** tab, or `chainctl policy override` | `chainctl libraries policy` <!-- TODO(console): add the Console if its policy form sets allow rules. --> |

Both identify the package with a purl. A purl with a version targets that version, and a purl without a version targets all versions of the package.

<!-- TODO(console): what happens when you create a second override for the same policy and purl? The container page says a policy and artifact can carry at most one override. -->

If a version you let through pulls in transitive dependencies that a cooldown also blocks, those dependencies need exceptions too.

Organizations on the Starter plan can't create overrides. For the cooldown limits on each plan, refer to [Cooldown limits by plan](#cooldown-limits-by-plan). <!-- TODO(console): confirm whether Starter can add allow rules with override-malware=true. -->

### Create an override

An override lets one package, or one package version, through one policy without changing the policy. A reason is required.

{{< tabs label="Method for creating an override" >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Overrides** tab.
1. Click **Create override**.
1. Enter the artifact, which is the package's purl.
1. Select the policy to waive.
1. Enter a reason.
1. Click **Create override**.

You can also create an override for a blocked package from the **Activities** tab. In the package's row, under **Actions**, click **+ Create override**.

{{< /tab >}}

{{< tab title="chainctl" >}}

Use `chainctl policy override create`. For example, to let one version of a package through a JavaScript policy named `team-policy`:

```bash
chainctl policy override create \
  --policy=team-policy \
  --resource-type=Javascript \
  --artifact-id=pkg:npm/undici@8.4.1 \
  --reason="urgent patch, approved in SEC-1234"
```

* `--policy`: The name of the policy to waive, which you chose when you [created the policy](#create-a-policy).
* `--resource-type`: The policy's ecosystem: `Java`, `Javascript`, or `Python`. `chainctl` uses it to identify the policy you refer to by name.
* `--artifact-id`: The package's purl. Include a version to target one version, or omit it to target all versions.
* `--reason`: Why you're making the exception.

{{< /tab >}}

{{< /tabs >}}

### List and delete overrides

Review your organization's overrides to see what has been waived, by whom, and why. Delete an override when you no longer need it, so the policy applies to that package again.

{{< tabs label="Method for listing and deleting overrides" >}}

{{< tab title="Chainguard Console" >}}

On the **Repositories** page, open the **Overrides** tab. Each row shows the resource, the artifact, the policy it waives, the reason, who created it, and when. The newest overrides appear first. To change the order, sort by the **Created** column.

To delete an override, click the three-dot menu in its row, then click **Delete**.

{{< /tab >}}

{{< tab title="chainctl" >}}

To list overrides:

```bash
chainctl policy override list
```

To delete an override, replace `[[OVERRIDE_ID]]` with an ID from the list:

```bash
chainctl policy override delete [[OVERRIDE_ID]]
```

{{< /tab >}}

{{< /tabs >}}

### Add an allow rule to a policy

Use `--allow` with `chainctl libraries policy update` to add an entry to a policy's allow list. The entry permits a package that a cooldown or malware and greyware scanning would otherwise block. If the allow list already has an entry for the same purl, the new entry replaces it. Allow rules take precedence over block rules. <!-- TODO(console): if the Console's policy form sets allow rules, add Console tabs to this section. -->

#### Allow a version during its cooldown

An allow rule for the cooldown is useful when a newly published version includes an urgent fix and you need it before the cooldown window expires. For example:

```bash
chainctl libraries policy update team-policy \
    --allow='purl=pkg:npm/undici@8.4.1,override-cooldown=true,justification="urgent patch"'
```

#### Allow a package flagged as malware or greyware

An allow rule for malware should be used sparingly and only after your security team has explicitly reviewed the package. A justification is required when you set `override-malware=true`.

```bash
chainctl libraries policy update team-policy \
  --allow='purl=pkg:npm/node-ipc@10.1.3,override-malware=true,justification="approved in SEC-1234"'
```

## Troubleshooting and FAQ

### Why does `chainctl` return "Invalid argument: enable takes no arguments"?

Prior to `chainctl` v0.2.313, when enabling a policy, you needed to include the `--policy` flag to pass in the policy name. In v.0.2.313 and later, you do not need to include a flag. For example, to enable a policy called `3day-cooldown`, run the following command: `chainctl libraries policy enable 3day-cooldown`. [Update `chainctl` to the latest version](/get-started/getting-started-with-chainctl/#update-chainctl-to-the-latest-release) to use this functionality.
