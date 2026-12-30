---
title: "Security review of pull requests"
linktitle: "Security review"
description: "Learn what the Chainguard Checks security review looks for in a GitHub pull request, what its results mean, and how to fix, answer, or override a finding."
type: "article"
date: 2026-12-27T00:00:00+00:00
lastmod: 2026-12-29T00:00:00+00:00
draft: true
preview: true
tags: ["Chainguard Checks", "GitHub", "Security", "AI"]
images: []
menu:
  docs:
    parent: "checks"
toc: true
weight: 42
---

The security review uses AI models to look for vulnerabilities that a GitHub pull request introduces. It comments on the lines it has a concern about and reports its results as GitHub checks. If your organization's security team requires the review, a finding can block your pull request. This page is for engineers whose pull requests it reviews. To choose what the review covers and blocks, refer to [Security policies for pull requests](/chainguard/checks/security-policies/).

{{< alert context="warning" >}}
**The security review isn't available yet.** What this page describes doesn't work until Chainguard releases it. To ask about access, contact your Chainguard account team.
{{< /alert >}}

## What the review does {#what-the-review-does}

The review runs on open pull requests in the private and internal repositories that your organization's [security policies](/chainguard/checks/security-policies/) cover. It runs again when you push a new commit. It reads the change, and can read the rest of the repository for context.

One pass looks at the whole change for problems such as injection, weakened authentication or authorization, exposed secrets, unsafe handling of untrusted data, and dependency changes that weaken your supply chain. A model can also pick focus areas, such as path traversal or server-side request forgery. Each focus area gets a pass of its own. Your security team can also add [rules of its own](/chainguard/checks/security-rulesets/), or replace Chainguard's.

The review has the following limits:

- It never runs on a public repository, because its findings would be public there.
- It skips a draft pull request until you mark it ready for review. To have a draft reviewed, add the `code-review:draft` label. Create the label first if your repository doesn't have it.
- It skips a change that only edits documentation or images, unless the change touches a file that the review treats as configuration, such as `AGENTS.md`, or one that your security team's own rules apply to.
- It doesn't build your code or run your tests.
- It doesn't merge pull requests, and its comments never request changes.
- It can miss a vulnerability, and it can report a problem that isn't real. A result with no findings doesn't mean that the change is safe, so keep your own code review and scanners.

## Read the results {#read-the-results}

The Chainguard App posts each finding as a review comment. The comment's first line names the pass and the severity, such as **reviewer/security** · high. If the line ends with "pre-existing", your change didn't introduce the problem. A summary comment on the pull request lists the passes that ran and what they found.

A finding that isn't about a line in the diff can't have a comment of its own. Instead, the pass quotes up to five of these findings in its own review.

The review rates each finding high, medium, or low, by how much harm an attacker could do and how realistic the attack is.

The results also appear as two GitHub checks.

### Security Review {#security-review-check}

**Security Review** says what the review found. It appears when the review finishes. If the review is off, or the change has nothing that it covers, the check might not appear.

| Result | Title | What it means |
| ------ | ----- | ------------- |
| Successful | **No findings** | The review finished and has nothing to report. |
| Successful | **Nothing to review** | The change has nothing that the review covers. |
| Neutral | A title that starts with a number, such as **2 findings** or **1 concern in the summary** | The review found problems, but none of its comments is about a high-severity problem that your change introduced. |
| Neutral | A title that starts with **Incomplete** | Part of the review didn't finish or didn't have what it needed. The rest of the title says what's missing. |
| Neutral | **Disabled** or **Not run** | The review is off for this repository, or it couldn't run. The check's output gives the reason. |
| Failed | A number of high findings, such as **1 high finding** | Your change introduces at least one high-severity problem. |
| Failed | **Invalid config**, or **Invalid .chainguard/security-review.yaml in this change** | The [file that turns the review off](/chainguard/checks/security-policies/#turn-off-the-review) has a mistake, on the default branch or in your pull request. |

A failed **Security Review** check blocks merging only if your repository requires that check.

### Chainguard Security Policy {#security-policy-check}

**Chainguard Security Policy** says whether the pull request meets your organization's [security policy](/chainguard/checks/security-policies/). It appears only on pull requests into the default branch that aren't drafts. If your repository requires this check, you can't merge while it's failed or in progress. A neutral check doesn't stop you.

| Result | Title | What it means |
| ------ | ----- | ------------- |
| Successful | A title that starts with **No blocking findings** | The review finished, and no finding is severe enough to block. There can still be less severe findings to read. |
| Successful | **Nothing to review** | The change has nothing that the review covers. |
| Successful | **Cleared by a label** | Someone added an [override label](#override-a-result). |
| Failed | A title that starts with **Blocked** | A finding blocks the pull request, or the review is off or [didn't run in full](#when-the-review-cant-run). The rest of the title says which. |
| Failed | A title that starts with **Not reviewed** | The review [couldn't run](#when-the-review-cant-run). The rest of the title says why. |
| Neutral | A title that starts with **Would block** | The change doesn't meet the policy, but the policy only comments. The rest of the title gives the reason. |
| Neutral | **Not reviewed: public repository** | The review doesn't run on public repositories. |
| In progress | **Waiting for the security review** | The review of the latest commit hasn't finished. |

The check's output also says which rules the review used and which ones your security team left out. If a finding from an earlier commit still counts, the output says where it is.

When your security team changes the policy, Chainguard checks open pull requests again, so this result can change without a new commit.

### When the review can't run or finish {#when-the-review-cant-run}

- **Your organization reached its limit of security passes for 24 hours, or the rules that your security team wrote don't load.** The review tries again every 15 minutes, until the pull request has had no activity for a day. After that, it tries less often. To start it sooner, comment on the pull request or push a commit.
- **Part of the review didn't finish.** In most cases, it runs once more by itself. If the result doesn't change, push a commit to start a new review.
- **The change is too large.** The review doesn't cover a very large change, such as one with more than 3,000 files. Split the change into smaller pull requests.
- **The title says "reviewed without a checkout".** The review counts, but it could only read files one at a time. It couldn't search the repository. This can happen when your branch left the default branch long ago. To get a full review, rebase onto the default branch. Merging the default branch into yours doesn't help.
- **The Chainguard Security Policy check disappeared.** GitHub removes a commit's checks after about a week. To bring this check back, comment on the pull request or push a commit. Otherwise, Chainguard restores it, which can take many hours. The **Security Review** check comes back only with a new review.

If none of these help and the change must merge, use an [override label](#override-a-result).

If Chainguard can't read your organization's policy, the check keeps the result it already had on that commit. If it had none, it doesn't appear until Chainguard can read the policy.

## Fix or answer a finding {#fix-or-answer-a-finding}

- **If the finding is right,** push a commit that fixes it. The review runs again on the new commit.
- **If the finding is wrong,** reply in its comment thread and explain why. A reply doesn't start a new review. The next review, after your next push, takes into account replies from people with write or admin access to the repository. It checks each reply against the code, so give a reason that the code supports.

Resolving the comment thread doesn't resolve the finding.

A finding that's severe enough to block stays with the pull request after you push. **Chainguard Security Policy** counts it until one of the following happens:

- A later review of the whole change decides that the problem is resolved.
- Someone clears it with a label. If a later review reports the problem again, it counts again.
- The pull request no longer changes anything that the review covers.

## Override a result with a label {#override-a-result}

Two labels clear the **Chainguard Security Policy** check. They have the same effect, and the one you choose records your reason:

| Label | Use it when |
| ----- | ----------- |
| `security:dismiss` | The findings are wrong. |
| `security:force` | The change must merge anyway. |

Anyone who can label the pull request can use these labels, including its author. On GitHub, that takes the triage role or higher. A label that a GitHub App adds has no effect. Chainguard records each use: which label, who added it, and which findings it cleared.

To clear the check, wait for the review to finish, and reply in the finding's thread with your reason. Then add the label on GitHub, or with the GitHub CLI. Replace `[[NUMBER]]` with the pull request's number and `[[OWNER]]/[[REPO]]` with the repository:

```shell
gh pr edit [[NUMBER]] --repo [[OWNER]]/[[REPO]] --add-label security:dismiss
```

The check then shows **Cleared by a label**. The Chainguard App creates both labels in the repository the first time that the check has something to clear.

A label works as follows:

- It clears the result that the check shows when you add it, whatever the reason for that result.
- It doesn't clear a later result. If a review finishes after you add the label, or you push a new commit, and the new result doesn't meet the policy, the check needs the label again.
- To use a label that's already on the pull request, remove it and add it again.
- If you remove the label, the check goes back to its earlier result.
- It doesn't change the **Security Review** check or delete any comments.
- It doesn't tell your security team that a finding was wrong. They [label findings](/chainguard/checks/security-policies/#label-findings) separately.

## Next steps

- [Security policies for pull requests](/chainguard/checks/security-policies/) explains how your security team chooses repositories and severities.
- [Write your own security review rules](/chainguard/checks/security-rulesets/) explains how your security team changes what the review looks for.
- [Use Chainguard Checks on GitHub](/chainguard/checks/github/) describes the other results that Chainguard Checks reports.
