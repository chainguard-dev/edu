---
title: "Chainguard Libraries policies"
linktitle: "Library policies"
aliases:
  - /chainguard/chainguard-repository/libraries-policies/
description: "Configure and enforce policies that control which Chainguard Libraries package versions your organization can pull, in the Chainguard Console or with chainctl"
type: "article"
date: 2026-07-31T00:00:00+00:00
lastmod: 2026-12-16T16:21:11+00:00
draft: false
tags: ["Chainguard Libraries"]
menu:
  docs:
    parent: "libraries"
    weight: 003
toc: true
---

Chainguard Libraries policies enable you to filter and restrict package versions pulled through Chainguard Repository.

Policies can delay newly published upstream packages, block specific packages or versions, and allow deliberate exceptions to an otherwise denied package. Policies apply to an ecosystem and are evaluated when packages are pulled. Users with the `owner` role can create, enable, disable, and list library policies. Policies only take effect for an ecosystem when [upstream fallback](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls) is enabled for it. They then apply to all packages pulled through Chainguard Repository, Chainguard-built and upstream alike.

Enabling a policy, changing its mode, and disabling it each act on the policy's *binding*. The `owner` role includes every capability you need. Otherwise, each task needs these capabilities:

* View policies: `policies.policy.list`
* Create a policy: `policies.policy.create`
* Delete a policy: `policies.policy.delete`
* View bindings: `policies.binding.list`
* Enable a policy: `policies.binding.create`
* Change a policy's mode, such as from preview to enforce: `policies.binding.update` and `policies.binding.delete`. Changing the mode updates the binding; it doesn't delete the policy.
* Disable a policy: `policies.binding.delete`

A policy enabled for your organization applies to its default repository and
to every named repository that has no policy of its own. A JavaScript or Java
repository can have its own policy, enabled with `--parent` set to the
repository, such as `example.com/prod`. The organization's block list and
malware blocking still apply in that repository. Named repositories are in
beta; refer to [Repositories](/chainguard/libraries/repositories/overview/#policies-and-access).
In the Console, you can't set a policy on a named repository. Use `chainctl`
with `--parent` instead.

> **Note**: [Upstream fallback](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls) must be enabled for an ecosystem before you can use library policies. Library policies require `chainctl` v0.2.313 or newer; refer to the [`chainctl` documentation](/get-started/getting-started-with-chainctl/#update-chainctl-to-the-latest-release) for instructions on updating.

## Choose the commands for your plan

Your organization's plan determines which `chainctl` commands manage its library policies:

* **Starter and Team**: Use `chainctl policy`, the same commands that manage [container image policies](/chainguard/chainguard-repository/container-policies/). On the Team plan, you turn on Chainguard-managed policies, such as `cooldown`, for each ecosystem. On the Starter plan, you can view library policies, including the 7-day cooldown, but not change them. Refer to [Manage policies on the Starter and Team plans](#manage-policies-on-the-starter-and-team-plans).
* **Enterprise**: Use `chainctl libraries policy`. One custom policy per ecosystem can be enabled at a time, and it holds every rule you need: a cooldown period, block rules, and allow rules. Refer to [Manage policies on the Enterprise plan](#manage-policies-on-the-enterprise-plan).

If you run `chainctl libraries policy` in a Starter or Team organization, the command prints a deprecation warning that names the `chainctl policy` command to use instead.

<!-- TODO(starter-team): chainctl libraries policy doesn't refuse changes after an organization moves to chainctl policy, though that change is under consideration. If it ships, say so here and in the FAQ. Confirm what happens to a change made with chainctl libraries policy after the move. -->

Some parts of this page apply to every plan: [checking blocked packages](#check-blocked-packages) and [cooldown limits by plan](#cooldown-limits-by-plan). [Overrides](#exceptions-to-a-policy) apply to the Team and Enterprise plans.

## Manage policies in the Chainguard Console or with chainctl

{{< beta feature="Managing policies in the Chainguard Console" >}}

You can manage library policies in the [Chainguard Console](https://console.chainguard.dev) or with `chainctl`. Each task on this page shows both methods, where the Console supports the task. In the Console, policies are on the **Repositories** page. To open it, click **Repositories** in the left sidebar. The page has three tabs:

* **Policies**: Create and view your organization's policies, turn them on or off, switch between preview and enforce mode, and change settings such as the cooldown period.
* **Overrides**: View, create, and delete [overrides](#exceptions-to-a-policy).
* **Activities**: Review the decisions your policies made, including the packages a policy in preview mode would have blocked.

The Console's **Repositories** page also lists container image policies, but this docs page covers only library policies. For container image policies, refer to [Container pull policies](/chainguard/chainguard-repository/container-policies/).

## Policy types and definitions

This page uses the following terms:

* **Policy**: A reusable set of rules that defines how a package or version is allowed or blocked.
* **Ecosystem**: The package ecosystem to which a policy applies: Java, JavaScript, or Python.
* **Preview mode**: Records what a policy would block without preventing package installs. In the Console and in `chainctl policy`, this mode is called *dry run* (`DRY_RUN`).
* **Enforce mode**: Blocks packages that violate the policy.
* **Override**: A standalone waiver that lets one package, or one package version, through one policy. Creating an override doesn't change the policy.

Chainguard Libraries supports the following types of policy rules:

* **Cooldown**: Delays newly published package versions for a set number of days after the upstream registry publish date. The cooldown only applies when upstream fallback is enabled, and then to Chainguard-built and upstream packages alike. Cooldowns end at 00:00 UTC, as described in [When a version becomes available](#when-a-version-becomes-available).
* **Block**: Deny a package or version outright. Use a block rule when your organization never wants to allow a package or version.
* **Allow**: Permit a package or version that would otherwise be denied by a malware policy. An allow rule is an entry in the policy's allow list. Only `chainctl libraries policy` policies, on the Enterprise plan, have allow rules. On the Team plan, use an [override](#exceptions-to-a-policy) instead.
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

## Manage policies on the Starter and Team plans

Organizations on the Starter and Team plans manage library policies with `chainctl policy`. Instead of writing one custom policy per ecosystem, you turn on Chainguard-managed policies for each ecosystem and set their parameters:

* `cooldown`: Delays newly published package versions. Its `days` parameter sets the cooldown period.
* `blocklist`: Blocks the packages and versions you list. Its `blocked_purls` parameter holds the list.
* `malware`: Blocks packages that Chainguard flags as malware or greyware. This policy is always enforced. You can't turn it off or run it in dry run mode.

Every policy you turn on for an ecosystem applies at the same time, and a package is allowed only when each of them allows it.

On the Starter plan, you can view your organization's library policies, but you can't change them or create overrides. A Starter organization's library policies are the default 7-day cooldown and malware blocking. The organization's owner has the `limited_owner` role, which can't change policies, as described in [Libraries access](/chainguard/libraries/introduction/access/#policy). The tasks in this section that change a policy or create an override need the Team plan.

Each command in this section takes `--resource-type`, which names the ecosystem: `DotNet`, `Go`, `Java`, `Javascript`, or `Python`. These values are case-sensitive. If you leave out `--resource-type`, a policy name such as `cooldown` refers to the container image policy, not a library policy.

> **Note**: Update `chainctl` to the latest release before you use these commands. Refer to [Update chainctl to the latest release](/get-started/getting-started-with-chainctl/#update-chainctl-to-the-latest-release).

<!-- TODO(starter-team): confirm which bindings a Starter or Team organization has by default: cooldown with days=7 and malware for each entitled ecosystem? -->

### View policies and bindings

See which policies are available for an ecosystem, inspect a policy's parameters, and see which policies are on.

{{< tabs label="Method for viewing policies on Starter and Team" >}}

{{< tab title="chainctl" >}}

To list the policies available for an ecosystem, run the following command:

```bash
chainctl policy list --resource-type=Javascript
```

To see a policy's parameters and their defaults, describe it:

```bash
chainctl policy describe --policy=cooldown --resource-type=Javascript
```

To see which policies are on, with their modes and parameters, list your bindings:

```bash
chainctl policy binding list --resource-type=Javascript
```

To see every binding, for container images and all ecosystems, leave out `--resource-type`.

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. To show only one ecosystem's policies, filter the list by resource type and select the ecosystem.
1. To see a policy's details, click its row.

<!-- TODO(console): confirm that the Policies tab lists cooldown, blocklist, and malware for each library ecosystem in a Starter or Team organization. -->

{{< /tab >}}

{{< /tabs >}}

### Set the cooldown period

To set the cooldown period for an ecosystem, enable the `cooldown` policy with a `days` value. The value must be 1 or more.

{{< tabs label="Method for setting the cooldown period on Team" >}}

{{< tab title="chainctl" >}}

For example, the following command sets a 5-day cooldown for JavaScript and enforces it:

```bash
chainctl policy enable --policy=cooldown --resource-type=Javascript \
  --mode=ENFORCE --param=days=5
```

When you enable a policy that's already on, the command replaces every parameter of its binding. If you leave out `--param`, the cooldown returns to its default of 7 days. To change only the mode, include the current `days` value.

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. In the row of the `cooldown` policy for the ecosystem, click the three-dot menu, then click **Edit**.
1. Scroll down to the **Mode** drop-down, and select **Enforce**.
1. Set the `days` parameter to the cooldown period.
1. Click **Update binding**.

<!-- TODO(console): confirm the label of the days field for a library cooldown policy. -->

{{< /tab >}}

{{< /tabs >}}

### Preview a policy before you enforce it

To see what a policy would block without blocking anything, enable it in dry run mode. `DRY_RUN` replaces the `PREVIEW` mode of `chainctl libraries policy`.

{{< tabs label="Method for previewing a policy on Team" >}}

{{< tab title="chainctl" >}}

```bash
chainctl policy enable --policy=cooldown --resource-type=Javascript \
  --mode=DRY_RUN --param=days=5
```

To see what the policy would have blocked, refer to [Review policy decisions](#review-policy-decisions). To enforce the policy, run the command again with `--mode=ENFORCE`.

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. In the policy's row, click the three-dot menu, then click **Edit**.
1. Scroll down to the **Mode** drop-down, and select **Dry run**.
1. Click **Update binding**.

To enforce the policy, follow the same steps and select **Enforce**.

{{< /tab >}}

{{< /tabs >}}

### Turn off the cooldown

> **Warning**: Turning off the `cooldown` policy for an ecosystem removes the cooldown entirely. It doesn't restore the 7-day default. To return to the default, [set the cooldown period](#set-the-cooldown-period) to 7 days instead. Malware and greyware scanning still applies when the cooldown is off.

To turn off the cooldown, you need the `owner` role or the `policies.binding.delete` capability.

{{< tabs label="Method for turning off the cooldown on Team" >}}

{{< tab title="chainctl" >}}

Replace `[[ORGANIZATION]]` with your organization's name:

```bash
chainctl policy disable --policy=cooldown --resource-type=Javascript \
  --parent=[[ORGANIZATION]]
```

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. In the row of the `cooldown` policy for the ecosystem, click the three-dot menu, then click **Edit**.
1. Scroll down to the **Mode** drop-down, and select **Off**.
1. Click **Update binding**.
1. To confirm, click **Turn off**.

{{< /tab >}}

{{< /tabs >}}

### Block packages

To block packages or versions, enable the `blocklist` policy with a `blocked_purls` value: a comma-separated list of [purls](#identify-packages-with-a-purl). For example, the following command blocks `colourama`, a typosquat of the `colorama` package, and one version of `requests`:

```bash
chainctl policy enable --policy=blocklist --resource-type=Python \
  --mode=ENFORCE --param=blocked_purls=pkg:pypi/colourama,pkg:pypi/requests@2.31.0
```

Keep the following in mind when you change the block list:

* Each command replaces the whole list. To add an entry, include every existing entry along with the new one. To remove an entry, send the list without it. To see the current list, run `chainctl policy binding list --policy=blocklist --resource-type=Python`.
* Each entry must be a valid purl, with the purl type for the ecosystem: `pkg:pypi/colourama`, not `pkg:python/colourama`.
* In an ecosystem with namespaces, such as npm scopes or Maven groups, an entry without a namespace blocks that name in every namespace.

<!-- TODO(console): can you edit blocked_purls on the Policies tab, and in what form? -->

### Let a package through

To let one package, or one package version, through a policy that blocks it, such as `cooldown`, `malware`, or `blocklist`, create an override with `--policy` set to that policy. Organizations on the Starter plan can't create overrides. For example, the following command lets one version of `undici` through the JavaScript cooldown:

```bash
chainctl policy override create --policy=cooldown --resource-type=Javascript \
  --artifact-id=pkg:npm/undici@8.4.1 \
  --reason="urgent patch, approved in SEC-1234"
```

An override replaces the allow rules of `chainctl libraries policy`. For details, and for the Console steps, refer to [Exceptions to a policy](#exceptions-to-a-policy).

### Check whether a package is allowed

To find out whether your active policies allow a package version, check it with `chainctl policy check`. Replace `[[ORGANIZATION]]` with your organization's name:

```bash
chainctl policy check pkg:npm/left-pad@1.3.0 --parent=[[ORGANIZATION]]
```

The command checks only versions that Chainguard has already recorded. It doesn't query the upstream registry, so a version published recently, such as one still inside the cooldown, can return an error like the following:

```output
Error: [NotFound] "pkg:npm/[[NAME]]@[[VERSION]]" was not found in the checked tiers
```

A `NotFound` error means that Chainguard hasn't recorded the version yet. It doesn't mean that your policies allow it.

The output lists each policy that applies, with its mode and result. The command exits with a non-zero status when any policy blocks the package or returns an error, whatever the policy's mode, so you can use it to gate a CI pipeline.

### Review policy decisions

Each time a package is pulled and evaluated against an active policy, Chainguard records the result as a *decision*. To list the packages your policies blocked in the last day, run the following command:

```bash
chainctl policy decision list --resource-type=Javascript --result=BLOCKED --since=1d
```

To see what a dry run policy would have blocked, add `--mode=DRY_RUN`. For more filters, refer to [`chainctl policy decision list`](/platform/chainctl/chainctl-docs/chainctl_policy_decision_list/). In the Console, decisions are on the **Activities** tab, as described in [Check blocked packages](#check-blocked-packages).

### Commands that replace chainctl libraries policy

If you used `chainctl libraries policy` before, the following table lists the `chainctl policy` command for each task. Add `--resource-type` to each `enable`, `disable`, and `override create` command.

| Task | `chainctl libraries policy` | `chainctl policy` |
| --- | --- | --- |
| Set the cooldown | `update --cooldown-days=N` | `enable --policy=cooldown --param=days=N` |
| Turn off the cooldown | `disable` or `delete` | `disable --policy=cooldown` |
| Allow a package | `update --allow=PURL` | `override create --policy=cooldown --artifact-id=PURL --reason="…"` |
| Remove an allowed package | `update --remove-allow=PURL` | `override delete OVERRIDE_ID` |
| Block packages | `update --block=PURL` | `enable --policy=blocklist --param=blocked_purls=PURL,PURL` |
| Inspect a policy | `describe POLICY` | `list`, `describe`, `binding list`, and `override list` |
| Preview a policy | `enable --mode=PREVIEW` | `enable --mode=DRY_RUN` |

## Manage policies on the Enterprise plan

The tasks in this section use `chainctl libraries policy`, for organizations on the Enterprise plan. On the Starter and Team plans, refer to [Manage policies on the Starter and Team plans](#manage-policies-on-the-starter-and-team-plans).

### Create a policy

When you create a policy, you give it a name and set its rules. With `chainctl`, you set a cooldown period, block rules, and allow rules with flags. In the Console, you write the rules as a policy expression. You use the name to enable the policy, to describe it, and to [create overrides](#create-an-override) for it. Creating a policy doesn't enable it. A new policy has no effect until you edit it to add a binding, as described in [Enable a policy](#enable-a-policy).

{{< tabs label="Method for creating a policy" >}}

{{< tab title="chainctl" >}}

Use `chainctl libraries policy create`. Set the policy's name with `--name`, and its rules with `--cooldown-days`, `--block`, and `--allow`. For example, the following command creates a policy named `team-policy` with a 2-day cooldown and a block rule:

```bash
chainctl libraries policy create --name=team-policy \
  --cooldown-days=2 \
  --block=purl=pkg:pypi/colourama
```

For more examples, refer to [Cooldown policies](#cooldown-policies), [Block policies](#block-policies), and [Add an allow rule to a policy](#add-an-allow-rule-to-a-policy).

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. Click **Create custom policy**.
1. In the resource drop-down, select the ecosystem the policy applies to: **Java**, **JavaScript**, **Python**, or **.NET**.
1. Enter a name and a description for the policy.
1. Enter the policy expression, written in Rego.
1. Optional: Declare the parameters the policy accepts.
1. Click **Create policy**.

The Console uses the same form for library and container image policies. For the structure of a policy expression, refer to [Writing custom policies](/chainguard/chainguard-repository/container-policies/#writing-custom-policies).

{{< /tab >}}

{{< /tabs >}}

### Preview a policy

To understand the impact of a policy before you enforce it, enable it in preview mode. In preview mode, installs continue to succeed, but Chainguard records *what would have been blocked* over the last 30 days if the policy had been enforced.

{{< tabs label="Method for previewing a policy" >}}

{{< tab title="chainctl" >}}

Use `--mode=PREVIEW` with the `chainctl libraries policy enable` command. In the following example, a policy called `3day-cooldown` has already been created. To preview what would have been blocked if that policy had been enforced, run this command:

```bash
chainctl libraries policy enable 3day-cooldown --ecosystem=JAVASCRIPT --mode=PREVIEW
```

This returns a list of successful installs that would have been blocked by this policy over the last 30 days.

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. In the policy's row, click the three-dot menu, then click **Edit**.
1. Scroll down to the **Mode** drop-down, and select **Dry run**. The Console calls preview mode *dry run*.
1. Click **Update binding**.

To see what the policy would have blocked, refer to [Check blocked packages](#check-blocked-packages).

{{< /tab >}}

{{< /tabs >}}

### Enable a policy

After creating a policy, enable it in enforce mode for the ecosystem where you want to apply it.

{{< tabs label="Method for enabling a policy" >}}

{{< tab title="chainctl" >}}

Use `--mode=ENFORCE` with the `chainctl libraries policy enable` command. For example:

```bash
chainctl libraries policy create --name=disable-cooldown --cooldown-days=0
chainctl libraries policy enable disable-cooldown --ecosystem=JAVASCRIPT --mode=ENFORCE
```

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. In the policy's row, click the three-dot menu, then click **Edit**.
1. Scroll down to the **Mode** drop-down, and select **Enforce**.
1. Click **Update binding**.

To move a policy from preview mode to enforce mode, follow the same steps.

{{< /tab >}}

{{< /tabs >}}

### Disable a policy

Disabling a policy deletes its binding, so the policy no longer applies to package pulls. The policy itself stays available, and you can enable it again later. To disable a policy, you need the `owner` role or the `policies.binding.delete` capability.

{{< tabs label="Method for disabling a policy" >}}

{{< tab title="chainctl" >}}

Use `chainctl libraries policy disable`. For example, to disable a policy named `team-policy` for JavaScript:

```bash
chainctl libraries policy disable team-policy --ecosystem=JAVASCRIPT
```

If you omit `--mode`, the command deletes both the enforce and preview bindings for the ecosystem. To delete only one, add `--mode=ENFORCE` or `--mode=PREVIEW`.

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. In the policy's row, click the three-dot menu, then click **Edit**.
1. Scroll down to the **Mode** drop-down, and select **Off**.
1. Click **Update binding**.
1. To confirm, click **Turn off**.

{{< /tab >}}

{{< /tabs >}}

### Describe a policy

To see a policy in detail, open its details in the Console or describe it with `chainctl`.

{{< tabs label="Method for describing a policy" >}}

{{< tab title="chainctl" >}}

Use `chainctl libraries policy describe`. For example, to see the details of a policy named `disable-cooldown`:

```bash
chainctl libraries policy describe disable-cooldown
```

This command returns a list of what is included in the policy, such as [blocked packages](#block-a-package-or-version), [packages on your allow list](#add-an-allow-rule-to-a-policy), and the [cooldown policy](#create-and-enable-a-cooldown-policy).

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. Click the policy's row.

The details show the policy's mode, its parameters, its resource type, the organization or folder it applies to, and when it was last updated.

{{< /tab >}}

{{< /tabs >}}

### List policies and verify bindings

List your policies to see which ones are active and how each is configured.

{{< tabs label="Method for listing policies" >}}

{{< tab title="chainctl" >}}

To verify which policy is active and its cooldown settings, run the following:

```bash
chainctl libraries policy binding list
```

To list all available policies, including policies that are not active, run the following:

```bash
chainctl libraries policy list
```

The list includes the Chainguard-managed cooldown policy, which sets the [default cooldown period](#cooldown-policies), and every custom policy you've created.

Prior to `chainctl` version 0.2.291, cooldown policies were enabled via the `chainctl entitlements command`. Cooldown policies configured prior to this version of `chainctl` are migrated under the new `chainctl libraries policies` system.

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

On the **Repositories** page, open the **Policies** tab. The tab lists every policy for your organization and shows whether each one is enforcing or in preview mode. A policy you created has a **Custom** label next to its name.

You can't change or delete a Chainguard-managed policy, but you can change its binding: whether it's enabled and its mode. To change a binding, or to change or delete a custom policy, click the three-dot menu in the policy's row, then click **Edit** or **Delete**.

To show only the policies for one ecosystem, filter the list by resource type and select **Java**, **JavaScript**, **Python**, or **.NET**. To show every policy again, select **All**.

{{< /tab >}}

{{< /tabs >}}

### Delete a policy

You can delete a custom policy, but not a Chainguard-managed policy. Deleting a policy also removes its bindings and every override for it. You can't recover a deleted policy.

{{< tabs label="Method for deleting a policy" >}}

{{< tab title="chainctl" >}}

Use `chainctl libraries policy delete`. For example, to delete a policy named `team-policy`:

```bash
chainctl libraries policy delete team-policy
```

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Policies** tab.
1. Find the policy. A policy you created has a **Custom** label next to its name.
1. In the policy's row, click the three-dot menu, then click **Delete**.
1. To confirm, click **Delete policy**.

{{< /tab >}}

{{< /tabs >}}

## Cooldown policies

The default cooldown period is 7 days. It applies only when upstream fallback is enabled for the ecosystem, and then to Chainguard-built and upstream packages alike. You can change the cooldown period within the range your plan allows. On the Team plan, refer to [Set the cooldown period](#set-the-cooldown-period). On the Enterprise plan, create and enable a policy that replaces the default, as described in [Create and enable a cooldown policy](#create-and-enable-a-cooldown-policy).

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

The Starter plan is the free plan described in [Chainguard self-serve plans](/get-started/self-serve/plans/).

On the Team plan, the `cooldown` policy's `days` value must be at least 1. For no cooldown, [turn off the cooldown](#turn-off-the-cooldown).

<!-- TODO(starter-team): chainctl policy doesn't check plan limits on cooldown bindings yet, only the 1 to 365 day schema bounds (REP-1728). Restore the plan limits for chainctl policy once that's fixed. -->

Chainguard checks the cooldown limits in the table when you use `chainctl libraries policy` to create a policy, change a policy's cooldown period, add a cooldown override, or enable a policy in enforce mode. The limits don't change a cooldown that's already in force.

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

This task applies to the Enterprise plan. On the Team plan, refer to [Set the cooldown period](#set-the-cooldown-period).

When upstream fallback is enabled, users with the `owner` role can set a cooldown period. The cooldown period provides an additional layer of defense on top of malware and greyware scanning, giving the broader security community time to surface threats that may not be immediately detectable.

{{< tabs label="Method for setting a cooldown period" >}}

{{< tab title="chainctl" >}}

In the following example, a 10-day cooldown policy is created, then it is enforced on the JavaScript ecosystem:

```bash
chainctl libraries policy create --name=js-cooldown --cooldown-days=10
chainctl libraries policy enable js-cooldown --ecosystem=JAVASCRIPT --mode=ENFORCE
```

To see the effect before you enforce it, use `--mode=PREVIEW`. In preview mode, installs continue to succeed, but Chainguard records what *would have been blocked* if the policy were enforced.

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

In the Console, you set a cooldown period in a custom policy's expression.

1. On the **Repositories** page, open the **Policies** tab.
1. Click **Create custom policy**.
1. In the resource drop-down, select the ecosystem the policy applies to.
1. Enter a name and a description for the policy.
1. Enter a policy expression that sets the cooldown period.
1. Click **Create policy**.

To change the cooldown period of an existing policy, click the three-dot menu in the policy's row, then click **Edit**. Change the cooldown period in the policy expression, then click **Update policy**.

Then [enable the policy](#enable-a-policy). To see the effect before you enforce it, set the policy's mode to **Dry run**, as described in [Preview a policy](#preview-a-policy).

{{< /tab >}}

{{< /tabs >}}

### Disable cooldown

On the Enterprise plan, you disable the cooldown by setting it to 0. On the Team plan, refer to [Turn off the cooldown](#turn-off-the-cooldown).

{{< tabs label="Method for disabling the cooldown" >}}

{{< tab title="chainctl" >}}

In the following example, the policy is created, then it is enforced on the Java ecosystem:

```bash
chainctl libraries policy create --name=no-cooldown --cooldown-days=0
chainctl libraries policy enable no-cooldown --ecosystem=JAVA --mode=ENFORCE
```

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

Follow the steps in [Create and enable a cooldown policy](#create-and-enable-a-cooldown-policy), with a policy expression that sets the cooldown period to 0 days.

{{< /tab >}}

{{< /tabs >}}

## Block policies

### Block a package or version

This task applies to the Enterprise plan. On the Team plan, refer to [Block packages](#block-packages).

Create a custom policy with one or more `--block` entries to deny packages explicitly. Block rules are helpful if your organization has deliberately decided not to allow certain packages. To understand the impact before enforcing a block, [preview the policy](#preview-a-policy).

In the Console, you add block rules in the policy expression when you [create a custom policy](#create-a-policy).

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

{{< tab title="chainctl" >}}

Use `chainctl libraries packages blocked` to review what has been blocked by your organization's policy. By default, this shows pull events that were blocked under any enforced policies. For example:

```bash
chainctl libraries packages blocked --ecosystem=JAVASCRIPT
```

For versions blocked by a cooldown, the output shows when each version becomes available. The `UNBLOCKS` column in the default table output shows the date, and the `unblocksAt` field in `--output json` shows the exact time, which is 00:00 UTC on that date. Versions blocked by malware detection or a block rule show `never (flagged)` or `never (policy)`, because they don't become available on their own.

On the Starter and Team plans, you can also list decisions with `chainctl policy decision list`, as described in [Review policy decisions](#review-policy-decisions).

On the Enterprise plan, if you have policies enabled in preview mode, you can check successful pulls that *would have been blocked* in the last 30 days if the policy were to be enforced. For example:

```bash
chainctl libraries policy enable example-policy --ecosystem=JAVASCRIPT --mode=PREVIEW
chainctl libraries packages blocked --mode=PREVIEW --ecosystem=JAVASCRIPT
```

Replace `example-policy` with the name of the policy you want to preview.

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

On the **Repositories** page, open the **Activities** tab. The tab lists the decisions your policies made. Each decision shows the artifact, the policy, the result, the reason, and when the decision was made. The result is one of the following:

* **Blocked**: A policy in enforce mode blocked the package.
* **Would block**: A policy in preview mode would have blocked the package.
* **Allowed**: The policy allowed the package.

To narrow the list, filter it by resource, mode, result, or time period. For example, to see what your preview policies would have blocked, filter by the **Dry run** mode and the **Would block** result.

To let a blocked package through, you can create an override from its row. Each row's **Actions** column shows **+ Create override**. If you don't have permission to create overrides, the button is disabled. Refer to [Create an override](#create-an-override).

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
| Managed in | The Console **Overrides** tab, or `chainctl policy override` | A custom policy's expression in the Console, or `chainctl libraries policy` |
| Plans | Team and Enterprise | Enterprise |

Both identify the package with a purl. A purl with a version targets that version, and a purl without a version targets all versions of the package.

Because an allow rule is part of a policy, `chainctl policy override list` doesn't list it. To see a policy's allow rules, [describe the policy](#describe-a-policy).

<!-- TODO(console): what happens when you create a second override for the same policy and purl? The container page says a policy and artifact can carry at most one override. -->

If a version you let through pulls in transitive dependencies that a cooldown also blocks, those dependencies need exceptions too.

Organizations on the Starter plan can't create overrides. For the cooldown limits on each plan, refer to [Cooldown limits by plan](#cooldown-limits-by-plan). <!-- TODO(console): confirm whether Starter can add allow rules with override-malware=true. -->

### Create an override

An override lets one package, or one package version, through one policy without changing the policy. A reason is required.

{{< tabs label="Method for creating an override" >}}

{{< tab title="chainctl" >}}

Use `chainctl policy override create`. On the Team plan, set `--policy` to the policy that blocks the package, such as `cooldown`, `malware`, or `blocklist`. On the Enterprise plan, set it to the name of your custom policy. For example, to let one version of a package through a JavaScript policy named `team-policy`:

```bash
chainctl policy override create \
  --policy=team-policy \
  --resource-type=Javascript \
  --artifact-id=pkg:npm/undici@8.4.1 \
  --reason="urgent patch, approved in SEC-1234"
```

* `--policy`: The name of the policy to waive.
* `--resource-type`: The policy's ecosystem: `DotNet`, `Go`, `Java`, `Javascript`, or `Python`. `chainctl` uses it to identify the policy you refer to by name. These values are case-sensitive.
* `--artifact-id`: The package's purl. Include a version to target one version, or omit it to target all versions.
* `--reason`: Why you're making the exception.

{{< /tab >}}

{{< tab title="Chainguard Console" >}}

1. On the **Repositories** page, open the **Overrides** tab.
1. Click **Create override**.
1. Enter the artifact, which is the package's purl.
1. Select the policy to waive.
1. Enter a reason.
1. Click **Create override**.

You can also create an override for a blocked package from the **Activities** tab. In the package's row, under **Actions**, click **+ Create override**.

{{< /tab >}}

{{< /tabs >}}

### List and delete overrides

Review your organization's overrides to see what has been waived, by whom, and why. Delete an override when you no longer need it, so the policy applies to that package again.

{{< tabs label="Method for listing and deleting overrides" >}}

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

{{< tab title="Chainguard Console" >}}

On the **Repositories** page, open the **Overrides** tab. Each row shows the resource, the artifact, the policy it waives, the reason, who created it, and when. The newest overrides appear first. To change the order, sort by the **Created** column.

To delete an override, click the three-dot menu in its row, then click **Delete**.

{{< /tab >}}

{{< /tabs >}}

### Add an allow rule to a policy

This task applies to the Enterprise plan. On the Team plan, policies have no allow list; [create an override](#create-an-override) instead.

Use `--allow` with `chainctl libraries policy update` to add an entry to a policy's allow list. The entry permits a package that a policy would otherwise block, such as a package flagged as malware. If the allow list already has an entry for the same purl, the new entry replaces it. Allow rules take precedence over block rules.

In the Console, you set allow rules in the policy expression of a [custom policy](#create-a-policy).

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

### Why does `chainctl libraries policy` print a deprecation warning?

Your organization is on the Starter or Team plan, and manages library policies with `chainctl policy`. The warning names the `chainctl policy` command that replaces the one you ran. Refer to [Manage policies on the Starter and Team plans](#manage-policies-on-the-starter-and-team-plans).

The warning prints to standard error, so `-o json` output on standard output stays parseable. A script that redirects standard error into a JSON parser, such as with `2>&1`, sees the warning line.

### Why does `chainctl` return "Invalid argument: enable takes no arguments"?

Prior to `chainctl` v0.2.313, when enabling a policy, you needed to include the `--policy` flag to pass in the policy name. In v.0.2.313 and later, you do not need to include a flag. For example, to enable a policy called `3day-cooldown`, run the following command: `chainctl libraries policy enable 3day-cooldown`. [Update `chainctl` to the latest version](/get-started/getting-started-with-chainctl/#update-chainctl-to-the-latest-release) to use this functionality.
