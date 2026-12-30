---
title: "Security policies for pull requests"
linktitle: "Security policies"
description: "Set which GitHub repositories the Chainguard Checks security review covers, choose which findings block a pull request, and read and label what the review finds."
type: "article"
date: 2026-12-27T00:00:00+00:00
lastmod: 2026-12-29T00:00:00+00:00
draft: true
preview: true
tags: ["Chainguard Checks", "GitHub", "Security", "chainctl"]
images: []
menu:
  docs:
    parent: "checks"
toc: true
weight: 44
---

A security policy says which of your organization's GitHub repositories the Chainguard Checks [security review](/chainguard/checks/security-review/) covers, which rules it uses there, and how severe a finding must be to block a pull request. Each pull request in those repositories gets a **Chainguard Security Policy** check with the answer. This page is for security teams.

{{< alert context="warning" >}}
**Security policies aren't available yet.** The commands and permissions on this page don't work until Chainguard releases them. To ask about access, contact your Chainguard account team.
{{< /alert >}}

## Before you start {#before-you-start}

A policy that covers a repository turns on the security review there. The repository needs no configuration file, but the following must be true:

- Chainguard Checks is turned on for your Chainguard organization, and the GitHub account that owns the repository is linked to it, with the Chainguard App installed. Refer to [Set up Chainguard Checks and Chainguard Workspaces](/get-started/checks-and-workspaces/set-up/).
- The repository is private or internal. The review never runs on a public repository, and the check there is always neutral.

## Get access {#get-access}

People with the `owner` role in your Chainguard organization can manage policies and findings. To let someone else do so, an owner gives them the `harness.security_policy_admin` role. Bind the role at the organization, not at a folder. Replace `[[ORGANIZATION]]` with the name of your Chainguard organization, and `[[IDENTITY_ID]]` with the person's Chainguard identity. If you leave out `--identity`, `chainctl` lets you choose from a list:

```shell
chainctl iam role-bindings create --parent=[[ORGANIZATION]] --identity=[[IDENTITY_ID]] --role=harness.security_policy_admin
```

Someone with this role can loosen or delete any policy in the organization. They can also read every finding, including findings in repositories that they can't open on GitHub. The `editor` role doesn't include this access, because a policy applies to the people who write the code. The `limited_owner` role doesn't include it either.

## Create a policy {#create-a-policy}

Start with a policy that only comments, so that you can judge the findings before they block anyone.

1. Write the policy in a YAML file. This one covers every repository that the `acme` GitHub organization owns, except a sandbox:

    ```yaml {title="company.yaml"}
    name: company
    repos: [acme/*]
    exclude: [acme/sandbox]
    block_at: high
    rulesets:
      chainguard/default: comment
    ```

1. Apply the file. `chainctl` asks you to confirm before it creates the policy:

    ```shell
    chainctl harness policies apply --parent [[ORGANIZATION]] --file company.yaml
    ```

1. Check that the policy is there:

    ```shell
    chainctl harness policies list --parent [[ORGANIZATION]]
    ```

Chainguard then reviews every open pull request that the policy covers, except drafts. If there are many, this takes a while and can use up your [limit on security passes](#limits). To spread it out, name a few repositories in `repos` first, and add the rest later. The **Chainguard Security Policy** check appears on pull requests into the default branch that aren't drafts. For what its results mean, refer to [Chainguard Security Policy](/chainguard/checks/security-review/#security-policy-check).

The other commands on this page also take `--parent`. If you leave it out, `chainctl` uses your default organization or asks you to choose one.

### Policy fields {#policy-fields}

| Field | Description |
| ----- | ----------- |
| `name` | Identifies the policy in your organization. Up to 63 lowercase letters, digits, and hyphens, starting with a letter. |
| `repos` | The repositories to cover, each as `owner/repo`, or `owner/*` for all of an owner's repositories, including ones you add later. |
| `exclude` | Optional. Repositories to leave out of this policy, in the same form. Another policy can still cover them. |
| `block_at` | The lowest severity that blocks: `high`, `medium`, or `low`. With `medium`, medium and high findings block. |
| `rulesets` | The rules to review with, and the mode for each. Use `chainguard/default` for Chainguard's rules, or [write your own](/chainguard/checks/security-rulesets/). |

### Modes {#modes}

| Mode | What happens |
| ---- | ------------ |
| `shadow` | The review records what it finds and posts nothing. A repository with only shadow rulesets doesn't get the **Chainguard Security Policy** check. Use it to [try rules](/chainguard/checks/security-rulesets/#try-rules-in-shadow). |
| `comment` | The review posts its findings, and the check says what would block. The check never fails. |
| `block` | The review posts its findings. The check fails on a finding at `block_at` or above, or when the review can't finish. |

In every mode, problems that the pull request didn't introduce don't affect the check.

## Read and label findings {#read-and-label-findings}

List what the review found in the last 30 days, or in another period with `--days`:

```shell
chainctl harness findings list --min-severity high
```

To see only the findings that a pull request merged with, add `--merged`. To look at one repository, add `--repo` with its name, such as `acme/web`. The command shows the 50 newest findings. To see more, set `--limit`.

To count findings by week, by rule, or by version of the rules, use `stats`:

```shell
chainctl harness findings stats --by rule
```

### Say whether a finding was right {#label-findings}

Label findings to keep track of how often the review is right, and look at the results before you block. Replace `[[FINDING_ID]]` with an ID from `chainctl harness findings list`:

```shell
chainctl harness findings label [[FINDING_ID]] true-positive
chainctl harness findings label [[FINDING_ID]] false-positive --reason "The input is a constant"
```

A false positive needs a reason. The output of the **Chainguard Security Policy** check has these commands ready to copy for findings that block or would block.

You can also record a problem that the review missed. This example uses pull request 123 in `acme/web`:

```shell
chainctl harness findings label "acme/web#123" missed --path api/refund.go --line 42 --severity high --reason "No permission check"
```

The `stats` command counts these labels as `RIGHT`, `WRONG`, and `MISSED`. `MISSED` is always 0 when you group by rule.

Before you label a finding, [connect your GitHub account](/chainguard/workspaces/github-as-you/) with `chainctl develop github login`. You can't label a review of your own pull request, and an agent can't label findings for you.

These labels are your team's records and don't change anything on GitHub. To clear a blocked pull request, use one of the [two GitHub labels](/chainguard/checks/security-review/#override-a-result) instead.

## Block pull requests {#block-pull-requests}

Blocking takes two steps: the policy makes the check fail, and a GitHub ruleset makes GitHub wait for the check. Try both in a test repository first.

### Require the check on GitHub {#require-the-check}

Before you require the check, confirm that a policy covers the repository and that the check appears on its pull requests. GitHub waits indefinitely for a required check that never appears. A repository administrator then does the following:

1. On GitHub, open the repository's **Settings**, and then select **Rulesets** in the sidebar.
1. Create a branch ruleset, or open an existing one. Set its enforcement status to **Active**.
1. Under **Target branches**, make the default branch the only entry. The check doesn't appear on pull requests into other branches.
1. Select **Require status checks to pass**, and add **Chainguard Security Policy**. GitHub lists the check only if it passed in the repository within the past week. A neutral result counts.
1. Choose the Chainguard GitHub App as the check's source. If you allow any source, another app or a workflow in the repository can report a passing check with the same name.
1. Decide who can bypass the ruleset if the check can't report a result, and add them to the bypass list.
1. Save the ruleset.

Don't require the check on a branch that uses a merge queue. The check doesn't report on merge queue entries, so the queue would wait for it until its timeout expires.

For more about these settings, refer to GitHub's [Creating rulesets for a repository](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository).

### Change the policy to block {#change-to-block}

1. Save the current policy to a file:

    ```shell
    chainctl harness policies describe company > company.yaml
    ```

1. In the file, change the mode from `comment` to `block`.
1. Apply the file. `chainctl` shows the policy that you're about to replace, and asks you to confirm:

    ```shell
    chainctl harness policies apply --file company.yaml
    ```

To stop blocking, change the mode back to `comment` the same way.

## Change, undo, or delete a policy {#change-or-undo-a-policy}

To change a policy, edit its file and apply it again. The file replaces the whole policy. If someone else changes the policy while you're confirming, the command fails, so that you don't overwrite their work.

### When a change takes effect {#when-a-change-takes-effect}

Chainguard checks every open pull request that a change can affect, except drafts. That includes ones that already passed and ones with no recent activity. In a large organization, this can take a while. To follow it, list the changes and who made them:

```shell
chainctl harness policies history
```

**RECHECKS QUEUED** says `yes` when every affected pull request is waiting to be checked. Until its own check updates, a pull request that passed before the change can still merge.

### Undo a change {#undo-a-change}

There's no undo command. Instead, find the earlier version of the policy in the history. JSON output shows each version in full:

```shell
chainctl harness policies history --output json
```

Write that version to a policy file, and apply the file. The JSON writes some things differently from the file. For example, `"blockAt": "SECURITY_POLICY_SEVERITY_HIGH"` in the JSON is `block_at: high` in the file, and `SECURITY_POLICY_MODE_BLOCK` is `block`.

### Delete a policy {#delete-a-policy}

If a GitHub ruleset requires the **Chainguard Security Policy** check, remove that requirement before you delete the policy or take a repository out of it. Otherwise, GitHub waits for a check that no longer appears. Then delete the policy:

```shell
chainctl harness policies delete company
```

The history keeps the deleted policy, and you can use its name again.

## Use more than one policy {#use-more-than-one-policy}

Add a second policy to hold some repositories to a stricter standard. This policy blocks on medium and high findings in one repository:

```yaml {title="payments.yaml"}
name: payments
repos: [acme/payments]
block_at: medium
rulesets:
  chainguard/default: block
```

Together with the `company` policy in [Create a policy](#create-a-policy), it has the following effect:

| Repository | Covered by | Result |
| ---------- | ---------- | ------ |
| `acme/web` | `company` | Comments, and says that high findings would block |
| `acme/payments` | `company` and `payments` | Blocks on medium and high findings |
| `acme/sandbox` | No policy | No check |

When several policies cover a repository, the strictest mode applies. If more than one policy sets that mode, the lowest `block_at` among them applies.

Only one ruleset can comment or block on a repository. If a policy would give a repository a second one, `chainctl harness policies apply` fails and names both policies. Exclude the repository from one of them, or set one of the rulesets to `shadow`.

## Turn off the review for a repository {#turn-off-the-review}

To stop reviewing a repository, take it out of the policy. In an emergency, someone who can merge to the repository's default branch can also turn off the review there, by adding this file:

```yaml {title=".chainguard/security-review.yaml"}
enabled: false
```

The review reads this file only from the default branch, so a pull request can't turn off its own review. While the review is off, a policy in `block` mode still blocks, and the check says that the review is off. To turn the review back on, delete the file. A mistake in the file also turns the review off, and the **Security Review** check then fails with the title **Invalid config**.

To control who approves changes to this file, add it to your `CODEOWNERS` file and require code owner review.

## Limits {#limits}

- An organization can have up to 100 policies.
- A policy can have up to 200 entries in `repos` and `exclude` together, and up to 10 rulesets.
- Each GitHub organization has a limit on how many security passes its repositories can run in 24 hours. One review uses at least one pass. When a review doesn't fit, the check gives the limit, and the review [tries again](/chainguard/checks/security-review/#when-the-review-cant-run) later.

## Next steps

- [Write your own security review rules](/chainguard/checks/security-rulesets/) to add your organization's rules or leave out some of Chainguard's.
- [Security review of pull requests](/chainguard/checks/security-review/) explains what engineers see, and how they fix, answer, or override a finding.
