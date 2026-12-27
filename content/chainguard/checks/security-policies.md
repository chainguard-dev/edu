---
title: "Security policies for pull requests"
linktitle: "Security policies"
description: "Learn how a security policy sets which GitHub repositories and finding severities matter to the Chainguard Checks security review, and how to require its result on GitHub."
type: "article"
date: 2026-12-27T00:00:00+00:00
lastmod: 2026-12-27T00:00:00+00:00
draft: true
preview: true
tags: ["Chainguard Checks", "GitHub", "Security", "Configuration"]
images: []
menu:
  docs:
    parent: "checks"
toc: true
weight: 44
---

A security policy tells the Chainguard Checks [security review](/chainguard/checks/security-review/) which of your organization's GitHub repositories it applies to, and how severe a finding must be to matter there. Pull requests in those repositories get a **Chainguard Security Policy** check that says whether they meet the policy. This page is for security teams that plan or manage these policies.

{{< alert context="warning" >}}
**You can't create a security policy yourself yet.** The API for policies isn't released, and neither `chainctl` nor the Chainguard Console can manage them. Policies can only comment on pull requests, so nothing described here blocks a merge today. To ask about access, contact your Chainguard account team.
{{< /alert >}}

## What a policy covers {#what-a-policy-covers}

A policy belongs to your whole Chainguard organization, not to a folder, and names GitHub repositories. It covers a repository only if the GitHub account that owns the repository is linked to your organization.

A policy doesn't turn on the review. For a covered repository to be reviewed, all of the following must also be true:

- Chainguard staff turned on the security review for the repository.
- The repository has at least one `.chainguard/reviewers.yaml` file on its default branch, at the root or in another directory. Without one, its pull requests get no review and no **Chainguard Security Policy** check. Your account team can tell you what the file needs.
- The repository is private or internal. A covered public repository gets the check, but its result is always neutral.

The check appears on pull requests into the default branch that aren't drafts. For what each result means, refer to [Chainguard Security Policy](/chainguard/checks/security-review/#security-policy-check).

## Policy fields {#policy-fields}

| Field | Required | Description |
| ----- | -------- | ----------- |
| `name` | Yes | Identifies the policy in your organization. Up to 63 lowercase letters, digits, and hyphens, starting with a letter. You can't change it later. |
| `repos` | Yes | The repositories to cover, each as `owner/repo`, or `owner/*` for all of an owner's repositories. Case doesn't matter. |
| `exclude` | No | Repositories to leave out of `repos`, in the same form. They're left out of this policy only, so another policy can still cover them. |
| `block_at` | Yes | The lowest severity that the policy acts on: `SECURITY_POLICY_SEVERITY_LOW`, `SECURITY_POLICY_SEVERITY_MEDIUM`, or `SECURITY_POLICY_SEVERITY_HIGH`. |
| `rulesets` | Yes | The rules to review with, and the mode for each. The only ruleset is `chainguard/default`, which is Chainguard's own, and the only mode is `SECURITY_POLICY_MODE_COMMENT`. |
| `revision` | To change or delete a policy | The number of the change that last wrote the policy. Chainguard sets it. |

### Comment mode {#comment-mode}

In comment mode, the review posts its findings on the pull request, and the **Chainguard Security Policy** check says what the policy would block. The check is neutral when the pull request doesn't meet the policy, and GitHub treats a neutral check as passing.

### Severity and block_at {#severity-and-block-at}

The review rates each finding high, medium, or low. The policy acts on findings at `block_at` and above, so `SECURITY_POLICY_SEVERITY_MEDIUM` includes medium and high findings. Less severe findings still appear as comments, but they don't affect the check. Neither do problems that the pull request didn't introduce.

## Example: Two policies {#example}

In this example, a security team wants to know about high-severity findings in every repository that the `acme` GitHub organization owns, except a sandbox:

```json
{
  "name": "baseline",
  "repos": ["acme/*"],
  "exclude": ["acme/sandbox"],
  "block_at": "SECURITY_POLICY_SEVERITY_HIGH",
  "rulesets": {
    "chainguard/default": "SECURITY_POLICY_MODE_COMMENT"
  }
}
```

The team holds its payments repository to a stricter standard, so it adds a second policy:

```json
{
  "name": "payments",
  "repos": ["acme/payments"],
  "block_at": "SECURITY_POLICY_SEVERITY_MEDIUM",
  "rulesets": {
    "chainguard/default": "SECURITY_POLICY_MODE_COMMENT"
  }
}
```

Together, the policies have the following effect:

| Repository | Covered by | The check shows **Would block** for |
| ---------- | ---------- | ----------------------------------- |
| `acme/web` | `baseline` | High findings |
| `acme/payments` | `baseline` and `payments` | Medium and high findings |
| `acme/sandbox` | No policy | Nothing, because the check doesn't appear |

When several policies cover a repository, the lowest `block_at` applies. Adding a policy can therefore make the check stricter for a repository, but never more lenient. To make it more lenient, change or delete the policy with the lower `block_at`, or add the repository to that policy's `exclude` list.

## Permissions {#permissions}

Policies have two capabilities of their own:

| Capability | What it allows |
| ---------- | -------------- |
| `harness.security_policies.list` | Read policies and the history of changes to them. |
| `harness.security_policies.manage` | Create, change, and delete policies. |

The `owner` role includes both. The `editor` role includes neither, because a policy applies to the people who write the code. The [built-in roles reference](/platform/administration/iam-organizations/roles-role-bindings/capabilities-reference/) doesn't list these capabilities yet.

Give `harness.security_policies.manage` only to people you trust to decide what the review acts on, because it lets them loosen or delete any policy in the organization.

## Change or undo a policy {#change-or-undo-a-policy}

You can't make these changes yourself yet. When you plan how your team will manage policies, keep the following in mind:

- Every change creates a revision, numbered from 1 across all of your organization's policies. The history keeps each revision, with the whole policy after the change, who made the change, and when. If an agent made the change for someone, the history names both.
- To change or delete a policy, you send the revision that you read. If someone else changed the policy since then, the request fails, so that you don't overwrite their work. Read the policy again, and make your change to that version.
- Changing a list, such as `repos`, replaces the whole list.
- There's no separate undo. Find the earlier version in the history, and write it back as a new change.
- Deleting a policy keeps its history, and you can use the name again.
- A change reaches an open pull request the next time something happens on it, such as a push or a comment. Until then, the check keeps its earlier result.

## Require the check on GitHub {#require-the-check}

A policy alone doesn't make GitHub wait for the check. For that, a repository administrator requires **Chainguard Security Policy** in a GitHub ruleset. While policies only comment, requiring the check makes a pull request wait until the review finishes. It doesn't stop a merge because of a finding. If the review doesn't finish, an [override label](/chainguard/checks/security-review/#override-a-result) clears the check.

Before you require the check, confirm that it appears on pull requests in every repository that the ruleset covers. GitHub waits indefinitely for a required check that never appears, such as in a repository without a `.chainguard/reviewers.yaml` file, or one that a policy no longer covers.

To require the check in a repository, do the following:

1. On GitHub, open the repository's **Settings**, and then select **Rulesets** in the sidebar.
1. Create a branch ruleset, or open an existing one. Set its enforcement status to **Active**, because GitHub doesn't enforce a disabled ruleset.
1. Under **Target branches**, make the default branch the only entry. The check doesn't appear on pull requests into other branches.
1. Select **Require status checks to pass**, and add **Chainguard Security Policy**. GitHub lists the check only if it passed in the repository within the past week. A neutral result counts.
1. Choose the Chainguard GitHub App as the check's source. If you allow any source, another app or a workflow in the repository can report a passing check with the same name.
1. Decide who can bypass the ruleset if the check can't report a result, and add them to the bypass list.
1. Save the ruleset.

Don't require the check on a branch that uses a merge queue. The check doesn't report on merge queue entries, so the queue would wait for it until its timeout expires.

For more about these settings, refer to GitHub's [Creating rulesets for a repository](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository).

## Turn off the review for a repository {#turn-off-the-review}

To turn off the security review for one repository, add a `.chainguard/security-review.yaml` file to its default branch:

```yaml {title=".chainguard/security-review.yaml"}
enabled: false
```

The review reads this file only from the default branch, so a pull request can't turn off its own review. If a policy covers the repository, its check then shows **Would block**, with the reason that the review is off. To turn the review back on, delete the file. A mistake in the file also turns the review off, and the **Security Review** check then fails with the title **Invalid config**.

Anyone who can merge to the default branch can add this file. To control who approves changes to it, add it to your `CODEOWNERS` file and require code owner review.

## Limits {#limits}

- An organization can have up to 100 policies.
- A policy can have up to 200 entries in `repos` and `exclude` together.
- Each GitHub organization has a limit on how many security passes its repositories can start in 24 hours. One review uses at least one pass, plus one for each focus area. When a review doesn't fit, the check gives the limit, and Chainguard [tries again](/chainguard/checks/security-review/#security-policy-check) later.

## Next steps

- [Security review of pull requests](/chainguard/checks/security-review/) explains the results that engineers see, and how they fix, answer, or override a finding.
- [Require checks before merging](/chainguard/checks/github/#require-checks-before-merging) explains how to require your other checks.
