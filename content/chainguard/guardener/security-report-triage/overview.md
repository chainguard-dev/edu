---
title: "Overview of Security Report Triage"
linktitle: "Overview"
description: "How Chainguard checks the private security reports sent to your open source project, what each verdict means, what gets posted to GitHub, and how your data is handled."
type: "article"
date: 2026-12-26T00:00:00+00:00
lastmod: 2026-12-30T19:09:38+00:00
draft: false
tags: ["GitHub", "Security", "AI", "Overview"]
images: []
menu:
  docs:
    parent: "guardener-security-report-triage"
    identifier: "Security Report Triage Overview"
weight: 5
toc: true
---

If you maintain an open source project on GitHub, people can send you private security reports. Each one takes time to read and reproduce, and many turn out not to be vulnerabilities. Security Report Triage, also known as the Slop Shield, checks new reports for you. AI agents build your project in an isolated virtual machine (VM), try to reproduce what the report describes, and give you a verdict with the evidence behind it. They also draft a reply to the reporter and, for a vulnerability that affects your default branch, try to write a fix and test it.

You read the result and decide what to do with it. Nothing is posted to GitHub until an administrator of the repository approves it. Chainguard never merges a fix or publishes an advisory.

Security Report Triage is free, and works on public GitHub repositories. Any administrator of one can [turn it on](/chainguard/guardener/security-report-triage/quickstart/).

## How you use it {#how-you-use-it}

- **The [Chainguard App](https://github.com/apps/chainguard)**, a GitHub App, reads new private reports in the repositories where you turned on checks. For this feature, it only reads. It never comments on an advisory, and doesn't open the fix. When you install the App, GitHub also asks you to allow it to write, because other Guardener features need that. Refer to [Permissions Guardener requests](/chainguard/guardener/github/getting-started/#permissions-guardener-requests).
- **[`chainctl`](/chainguard/guardener/security-report-triage/manage-reports/)**, Chainguard's command-line tool, is where you turn on checks, read results, and approve what gets posted. There's no page for them in the Chainguard Console yet.

You aren't notified when a result is ready. To see new results, [list the repository's reports](/chainguard/guardener/security-report-triage/manage-reports/#follow-the-checks).

## What gets checked {#what-gets-checked}

Checks are off until an administrator turns them on for a repository. After that, Chainguard checks each new vulnerability report that someone sends privately to the repository on GitHub. The following aren't checked:

- Reports that arrived before you turned on checks
- Draft advisories that you create yourself
- Reports that are closed or published before their check starts
- Reports about private repositories

Each check settles one report. It isn't an audit of your project. If the agents happen to notice another problem along the way, the result mentions it to you, but not to the reporter.

## How a check works {#how-a-check-works}

![Flow diagram of a private security report, from GitHub to a result. Someone sends a private report on GitHub. If checks are on for the repository, the Chainguard App reads it. Chainguard then checks it in private in four steps: compare it with the repository's advisories and open pull requests, reproduce it in an isolated virtual machine, test it again independently from a clean copy, and write a fix if one is needed and test that it works. The result has a verdict, a drafted reply, and any fix, and every administrator of the repository can read it.](/diagrams/security-report-triage-flow.svg)

1. **The report arrives.** GitHub tells the Chainguard App about the new report, and the App reads it.
1. **The report is compared with what's known.** An AI model looks for the same problem among the repository's other private reports, draft and published advisories, and open pull requests. An earlier match makes this report a duplicate, and the check ends there.
1. **The project is built.** An agent builds your project's default branch in an isolated VM and looks for what the project says about its security boundary.
1. **The problem is reproduced, or not.** A second agent tries to make the reported effect happen. If the report covers an earlier version, the agent can test that version too.
1. **Another agent checks the work.** A third agent starts from a clean copy of the build and tests the claim again, without seeing what the second agent concluded. A report is called not real only if this agent also finds evidence that it's wrong.
1. **A fix is written.** If the report is real and affects your default branch, agents write a fix and run the exploit again with the fix in place. You're offered a fix only if the exploit worked before the change and didn't work after it. If the exploit ran out of time instead of failing, the fix's description says so, because that doesn't show that the problem is fixed.
1. **You get the result.** Every administrator of the repository can read it as soon as it's ready. Nobody at Chainguard reviews it first.

A check runs for up to six hours. Writing a fix takes more time after that, and a check can also wait to start when a [daily limit](#limits) is reached.

## Your project decides what counts {#threat-model}

The same behavior can be a vulnerability in one project and expected in another. Reports are judged by what your project says about itself. The agents read the following on your default branch:

- Your security policy, such as `SECURITY.md`
- Your threat model, such as `THREAT_MODEL.md`
- The security sections of your README and documentation

If a passage clearly covers the case, it settles whether the report is in scope, whichever way it goes. The agents still test whether the behavior happens. If your project doesn't say, defaults settle the plain cases, and close calls come to you as a question.

If your repository has no `SECURITY.md`, `chainctl reports settings` tells you so. To get verdicts that match your own view, add one that says what your project counts as a vulnerability and what it doesn't.

## Verdicts {#verdicts}

Each finished check has one of the following verdicts:

| Verdict | What it means | What you get |
| ------- | ------------- | ------------ |
| `real` | The reported effect was reproduced, an independent second test confirmed it, and it counts as a vulnerability in your project. | A severity of critical, high, medium, or low, a reply, and a fix if one was written and shown to stop the exploit. If there's no fix, the result says why. Usually, also an [advisory draft](#advisory-draft). |
| `not_real` | There is evidence that the report is wrong, and the independent second test agreed. Examples are code that doesn't exist, an exploit that can't work, or behavior that your project puts out of scope. | A reply that gives the reason. |
| `already_fixed` | The problem was real in an earlier version that the report covers, and your default branch no longer has it. | A reply that names the version with the fix, and usually an [advisory draft](#advisory-draft). |
| `duplicate` | The report has the same cause as an earlier private report or draft advisory in the repository, a published advisory, or an open pull request. | A short reply, and a link to the match that only you see. The reply links to the match only if the match is public. The report isn't tested, and no fix is written. |
| `your_call` | The behavior happens, but your project doesn't say whether it counts as a vulnerability. | A question for you, the best case for each answer, and a recommendation. The reply follows your answer. If you answer that it's a vulnerability, you usually also get an [advisory draft](#advisory-draft). |
| `not_sure` | The check couldn't settle the report. | Usually, a reply that asks the one question that would settle it. |

Failing to reproduce a problem isn't treated as proof that the report is wrong. That ends as `not_sure`, not `not_real`.

## The advisory draft {#advisory-draft}

If a report can end in a published advisory, the check also tries to draft the advisory's public entry for you to copy into GitHub's form. The draft has a title, a description, each affected package with its affected and patched versions, a severity, and a weakness type (CWE). It has no CVSS score, and doesn't request a CVE. None of it is posted for you.

To find the affected versions, an agent looks for the commit that introduced the problem and works out which releases contain it. It lists a range for each affected release line, and might run the exploit on some releases. For each version that it names, the draft says how it knows:

- **Tested:** The exploit was run on that version.
- **Read in source:** The version's code was read, but not run.
- **Inferred:** Neither. This also holds for every version that the draft doesn't name.

> **Warning**: An AI model wrote the draft, and these labels are its own account of what it did. Unlike the verdict, the draft isn't checked by a second agent. The ranges are a best effort, and can be too wide or too narrow. If you publish a wrong range, it alerts people who aren't affected, or misses people who are.

You check the draft, and decide what to publish and when. Once a release has the fix, both the patched version and the end of the affected range have to say so. To read and copy the draft, refer to [Copy the advisory draft](/chainguard/guardener/security-report-triage/manage-reports/#copy-the-advisory-draft).

## What gets posted, and by whom {#what-gets-posted}

![Flow diagram of what happens to a result. First, every administrator of the repository can read it, and nothing is posted. If the verdict is your call, an administrator answers whether the report is a vulnerability. Then an administrator approves the exact reply and fix. Their computer posts both as them: the fix as a pull request in the advisory's private fork, and the reply on the advisory, where the reporter sees it. Finally, a maintainer finishes on GitHub: merge the fix and publish the advisory, or close it.](/diagrams/security-report-triage-answer.svg)

Chainguard posts nothing itself. When an administrator approves a result, `chainctl` posts it from that person's computer, with their GitHub credentials, as them. It posts the following, in this order:

1. The fix, if there is one, as a pull request in the advisory's temporary private fork. If the advisory has no private fork, `chainctl` creates one.
1. The reply, as a comment on the advisory. The reporter can see it.
1. If the approval says so, the advisory is closed. You can reopen it on GitHub.

The pull request and the reply stay private to the people who have access to the advisory. The fix becomes public when you merge it, and the advisory when you publish it.

Some of the result is never posted, so the reporter doesn't see it: the summary, the evidence, the notes, the advisory draft, any related reports, other problems the agents noticed, and the reasons you give for a decision.

## Review before you act {#review-before-you-act}

AI models write the verdicts, replies, and fixes, and they can be wrong. Read the reply before you post it under your name, and review the patch as you would any contribution. The tests cover the reported exploit, not every way to reach the problem. Each fix's description says how it was tested, including whether your project's own tests were run. Your continuous integration (CI) isn't run on a fix.

## Data and privacy {#data-and-privacy}

### What Chainguard receives {#what-chainguard-receives}

For each new report, the App reads the advisory's title, description, affected versions, state, and date, and the GitHub username and ID of the person who reported it.

To look for duplicates, the App also reads the repository's other open private reports, draft and published advisories, and open pull requests. That includes reports that arrived before you turned on checks, although those aren't checked themselves.

With the report, Chainguard stores what the check found, the reply and fix that were approved, the answer to a question and the reason for it, the GitHub usernames or IDs of the administrators who did these things, and links to what was posted. Your GitHub token stays on your computer and is never sent to Chainguard.

### Who can see a result {#who-can-see}

Everyone with the admin role on the repository can read its results, and they all share the same one. When one administrator answers a question or approves a reply, that counts for all of them. Each time that someone runs a command, Chainguard asks GitHub whether they're an administrator at that moment.

Other GitHub users can't read results through Chainguard, even if they can see the advisory on GitHub. That includes the reporter, and security managers who aren't administrators. Chainguard staff who operate the service can access stored reports and results when they need to, to run and debug it. What an administrator posts to GitHub is visible to everyone with access to the advisory.

### How long it's kept {#how-long-its-kept}

Chainguard deletes a report and its result at the earliest of the following times:

- **30 days after it's closed.** A report is closed when its advisory is closed or published on GitHub, or when an administrator [closes it](/chainguard/guardener/security-report-triage/manage-reports/#close-a-report) with `chainctl`. If its check hasn't ended, the check is stopped, and what it stored is erased.
- **83 days after the last activity on it,** such as the end of the check, an answer, an approval, or a post.
- **7 days after the App is removed from the repository,** unless you install it again before then. Renaming or moving the repository counts as removing the App for the reports that it already has, so you can't read them anymore. If the App still has access under the new name, checks stay on for new reports. Suspending the App doesn't count as removing it.

Backup copies last up to a week longer. The settings of a repository aren't deleted, and have the GitHub ID of the administrator who last changed them. If you remove the App and install it again later, checks that were on are still on.

### How to delete it sooner {#delete-it-sooner}

An administrator can [delete a report](/chainguard/guardener/security-report-triage/manage-reports/#delete-a-report) at any time, for all administrators. The result is gone immediately, a running check is stopped, and what the check stored is erased after that. Backup copies last up to a week longer. Deleting Chainguard's copy changes nothing on GitHub.

If you plan to remove the App, delete the reports first. Without the App, Chainguard can't confirm that you're an administrator, so you can't read or delete them.

### The AI model providers {#ai-model-provider}

The providers of the AI models receive what is sent to the models, and may keep and review it under their own terms. That includes the following:

- Each report that's checked
- The text of the repository's other open private reports, draft and published advisories, and open pull requests, which a model compares with the report. This includes ones from before you turned on checks.
- The source code and pull request changes that the models read

Deleting a report from Chainguard doesn't remove the providers' copies. Your use of Security Report Triage has to comply with the [Code Analysis Terms](https://www.chainguard.dev/legal/code-analysis-terms), including what they say about AI models from other companies.

### Tell the people who report to you {#tell-reporters}

The people who send you reports might not know that Chainguard and the providers of the AI models receive them. Tell them before they write to you, for example in your `SECURITY.md`. You can adapt this text:

```
We use Chainguard's Security Report Triage to check private reports. Chainguard
receives your report and your GitHub username, and sends the report's text to
the providers of the AI models it uses, who may keep and review it. Leave out
passwords, tokens, and personal data.

How it works:
https://edu.chainguard.dev/chainguard/guardener/security-report-triage/overview/
```

## Limits {#limits}

- **Repositories:** The repository must be public.
- **Checks per day:** Up to 10 checks start each day for a repository. There's also a daily limit over all repositories. The day starts at 00:00 UTC. A report over a limit is kept, and its check starts on a later day. Duplicates count toward the limits.
- **One check per report:** You can't ask for a second check of the same report. If the reporter adds details later, or you disagree with the result, you can still write your own reply.
- **Network access:** The VM that builds your project can reach a limited set of hosts for source code and packages. If your build needs another host, such as a private package registry, the check might end as `not_sure`, and the evidence names the host that it couldn't reach.

## Terms and support {#terms-and-support}

Security Report Triage is an Optional Feature of Guardener in Early Access. It's subject to the [Guardener terms](https://www.chainguard.dev/legal/guardener-terms) and the [Code Analysis Terms](https://www.chainguard.dev/legal/code-analysis-terms), under which it's a Technology Preview. For how Chainguard handles your account's personal data, refer to the [Privacy Notice](https://www.chainguard.dev/legal/privacy-notice).

For questions or feedback, email [support@chainguard.dev](mailto:support@chainguard.dev). Don't include the details of a private report.

## Next steps

- [Quickstart](/chainguard/guardener/security-report-triage/quickstart/): install the App, turn on checks, and handle your first report.
- [Manage security reports with chainctl](/chainguard/guardener/security-report-triage/manage-reports/): read results, answer questions, and approve replies and fixes.
- [chainctl reports command reference](/chainguard/guardener/security-report-triage/chainctl-reports-reference/): every command, flag, state, and JSON field.
- [Troubleshoot Security Report Triage](/chainguard/guardener/security-report-triage/troubleshooting/): what common errors mean and how to fix them.
