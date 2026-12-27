---
title: "Overview of Security Report Triage"
linktitle: "Overview"
description: "How Chainguard checks a private security report about your open source project, what each verdict means, what gets posted to GitHub, and how your data is handled."
type: "article"
date: 2026-12-26T00:00:00+00:00
lastmod: 2026-12-26T23:50:50+00:00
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

If you maintain an open source project on GitHub, people can send you private security reports. Each one takes time to read and reproduce, and many turn out not to be vulnerabilities. Security Report Triage, also known as the Slop Shield, checks these reports for you. AI agents build your project in an isolated virtual machine (VM), try to reproduce what the report describes, and give you a verdict with the evidence behind it. They also draft a reply to the reporter and, for a vulnerability that affects your default branch, try to write a fix and test it.

You read the result and decide what to do with it. Chainguard never replies to the reporter for you, merges a fix, or publishes an advisory.

To try it, follow the [quickstart](/chainguard/guardener/security-report-triage/quickstart/).

{{< note >}}Security Report Triage is available by invitation. For `chainctl`, an invitation is for your GitHub account and names the repositories that you can send reports about, or covers all the repositories of one owner. Inviting Chainguard to an advisory isn't available yet.{{< /note >}}

## Two ways to use it {#ways}

The check is the same whichever way you choose. What differs is how a report reaches Chainguard, who approves the answer, and where you read it:

- **[`chainctl`](/chainguard/guardener/security-report-triage/check-a-report/):** You send reports from your terminal, read the exact reply and fix, and approve them. They're posted as you.
- **[Invite](/chainguard/guardener/security-report-triage/invite-chainguard/):** You add Chainguard's GitHub user to one advisory. Someone at Chainguard approves the answer, and the user files it as a separate private report on your repository. Invites aren't available yet.

![Comparison of the two ways to use Security Report Triage. With chainctl, you send the report from your terminal, you install chainctl, you approve before anything is posted, you read the answer in your terminal, your computer posts as you, and the reporter sees the reply and fix that you approve. With an invite, you add Chainguard's user to one advisory, you install nothing, Chainguard approves before you get the answer, you read it in a separate private report on GitHub, Chainguard's GitHub user posts it, and the reporter sees nothing until you act.](/diagrams/security-report-triage-modes.svg)

## What gets checked {#what-gets-checked}

Chainguard checks the private vulnerability reports of public GitHub repositories. With `chainctl` or an invite, it also checks draft security advisories that you created. On GitHub, both are repository security advisories in the **Triage** or **Draft** state. Reports about private repositories, and advisories that are closed or published, aren't checked.

Each check settles one report. It isn't an audit of your project. If the agents happen to notice another problem along the way, the result mentions it to you, but not to the reporter.

## How a check works {#how-a-check-works}

![Flow diagram of a private security report, from GitHub to an answer. The report arrives on GitHub, where you and the reporter can see it. It reaches Chainguard in one of two ways: you run a chainctl command to send it, or you add Chainguard's user to the advisory. Chainguard then checks it in private in four steps: compare it with known advisories and pull requests, reproduce it in an isolated virtual machine, test it again independently from a clean copy, and write a fix if one is needed and test that it works. The result is an answer with a verdict, a drafted reply, and any fix.](/diagrams/security-report-triage-flow.svg)

1. **The report reaches Chainguard.** `chainctl` sends it with your own GitHub credentials, or Chainguard's GitHub user reads it.
1. **The report is compared with what's known.** An AI model looks for the same problem among the repository's published advisories and open pull requests. If you use `chainctl`, it also looks at the other open reports that you sent for the repository. An earlier match makes this report a duplicate, and the check ends there.
1. **The project is built.** An agent builds your project's default branch in an isolated VM and looks for what the project says about its security boundary.
1. **The problem is reproduced, or not.** A second agent tries to make the reported effect happen. If the report covers an earlier version, the agent can test that version too.
1. **Someone else checks the work.** A third agent starts from a clean copy of the build and tests the claim again, without seeing what the second agent concluded. A report is called not real only if this agent also finds evidence that it's wrong.
1. **A fix is written.** If the report is real and affects your default branch, agents write a fix and run the exploit again with the fix in place. You're offered a fix only if the exploit worked before the change and didn't work after it. If the exploit ran out of time instead of failing, the fix's description says so, because that doesn't show that the problem is fixed.
1. **A person approves.** With `chainctl`, that's you. With an invite, someone at Chainguard approves the answer before it's filed, and you decide what to do with it.

A check runs for up to six hours. Writing a fix takes more time after that, and a check can also wait to start when a [daily limit](#limits) is reached.

## Your project decides what counts {#threat-model}

The same behavior can be a vulnerability in one project and expected in another. Reports are judged by what your project says about itself. The agents read the following on your default branch:

- Your security policy, such as `SECURITY.md`
- Your threat model, such as `THREAT_MODEL.md`
- The security sections of your README and documentation

If a passage clearly covers the case, it settles whether the report is in scope, whichever way it goes. The agents still test whether the behavior happens. If your project doesn't say, defaults settle the plain cases, and close calls come to you as a question.

If your project has no threat model, `chainctl` can help you [draft one](/chainguard/guardener/security-report-triage/check-a-report/#add-a-threat-model).

## Verdicts {#verdicts}

Each finished check has one of the following verdicts. The first column shows the verdict as `chainctl` prints it. An answer to an invite says the same in words, such as "it's a real vulnerability".

| Verdict | What it means | What you get |
| ------- | ------------- | ------------ |
| `real` | The reported effect was reproduced, an independent second test confirmed it, and it counts as a vulnerability in your project. | A severity of critical, high, medium, or low, a reply, and a fix if one was written and shown to stop the exploit. |
| `not_real` | There is evidence that the report is wrong, and the independent second test agreed. Examples are code that doesn't exist, an exploit that can't work, or behavior that your project puts out of scope. | A reply that gives the reason. |
| `already_fixed` | The problem was real in an earlier version that the report covers, and your default branch no longer has it. | A reply that names the version with the fix. |
| `duplicate` | The report has the same cause as a published advisory, an open pull request, or an earlier report. With `chainctl`, that's a report that you sent. | A short reply. It links to the match only if the match is public. The report itself isn't tested. |
| `your_call` | The behavior happens, but your project doesn't say whether it counts as a vulnerability. | A question for you, the best case for each answer, and a recommendation. |
| `not_sure` | The check couldn't settle the report. | A reply that asks the one question that would settle it, or a note that says why the check couldn't finish. |

Failing to reproduce a problem isn't treated as proof that the report is wrong. That ends as `not_sure`, not `not_real`.

## What gets posted, and by whom {#what-gets-posted}

Nobody merges a pull request, publishes an advisory, or replies to the reporter without you. Beyond that, what's posted to GitHub depends on the way that you use.

![Flow diagram of what happens to an answer. A person approves it first. With chainctl, you approve the exact reply and fix, and they are posted as you: the fix in the private fork, and the reply on the advisory, where the reporter sees it. With an invite, Chainguard approves the answer to you, and its GitHub user files it as a separate private report, with any fix in its private fork. The reporter can't see that report. In both cases, you decide what happens next: reply to the reporter if nobody has, merge the fix, then publish or close the original advisory.](/diagrams/security-report-triage-answer.svg)

**With `chainctl`,** Chainguard posts nothing. When you approve a result, `chainctl` posts it from your computer, with your GitHub credentials, as you. It posts the following, in this order:

1. The fix, if there is one, as a pull request in the advisory's temporary private fork. If the advisory has no private fork, `chainctl` creates one.
1. The reply, as a comment on the advisory. The reporter can see it.
1. If you ask for it, the advisory is closed. You can reopen it on GitHub.

Some of the result is never posted, so the reporter doesn't see it: the summary, the evidence, the notes, any related reports, other problems the agents noticed, and the reasons you give for a decision.

**With an invite,** Chainguard's GitHub user files the answer as a new private report on your repository, and puts the fix, if there is one, in that report's private fork. It never writes to the original advisory. The reporter can't see the new report. If you want to reply to them, you copy the drafted reply yourself.

## Review before you act {#review-before-you-act}

AI models write the verdicts, replies, and fixes, and they can be wrong. Read the reply before you post it under your name, and review the patch as you would any contribution. That holds even if someone at Chainguard read the answer first. The tests cover the reported exploit, not every way to reach the problem. Each fix's description says how it was tested, including whether your project's own tests were run.

## Data and privacy {#data-and-privacy}

### What Chainguard receives {#what-chainguard-receives}

For each report, Chainguard receives the advisory's title, description, state, and date, and the GitHub username and ID of the person who reported it. With `chainctl`, it also receives the severity and weakness types (CWEs), and your threat model file if you pass one. When you approve a result, `chainctl` sends the advisory's current text again. Your GitHub token stays on your computer and is never sent to Chainguard.

With the report, Chainguard stores what the check found and the approved answer. If you use `chainctl`, that includes any text of your own, your answer to a question and the reason you gave, your GitHub username and ID, and links to what you posted.

### Who can see an answer {#who-can-see}

- **`chainctl`:** Only the person who sent a report can get its result. The repository's other maintainers and administrators can't. If two maintainers send the same advisory, each gets a separate result, and Chainguard tells neither about the other. What either of them posts to GitHub is visible to everyone with access to the advisory.
- **Invite:** Everyone who can see your repository's private reports on GitHub can see Chainguard's report. The reporter of the original can't. Someone at Chainguard reads the answer first.

### How long it's kept {#how-long-its-kept}

With `chainctl` or an invite, Chainguard keeps a report and its result for up to 90 days from the day that it first received the report. Checking it again, or approving it, doesn't extend that time. Backup copies last up to a week longer. The evidence can expire before the rest of the report does.

After an invite, Chainguard also [keeps a record](/chainguard/guardener/security-report-triage/invite-chainguard/#retention) that it checked the advisory, without the report's text.

### How to delete it sooner {#delete-it-sooner}

- **`chainctl`:** You can [delete a report](/chainguard/guardener/security-report-triage/check-a-report/#delete-a-report) at any time. Its text and drafts are removed immediately, a running check is stopped, and what the check stored is erased after that.
- **Invite:** Before you get the answer, [remove Chainguard's user](/chainguard/guardener/security-report-triage/invite-chainguard/#stop-a-check) from the advisory.

Backup copies last up to a week longer. Deleting Chainguard's copy changes nothing on GitHub.

### The AI model provider {#ai-model-provider}

The models run on Google Cloud, which may keep what is sent to them for up to 30 days to check for abuse. Its authorized staff may review it. Deleting a report from Chainguard doesn't remove that copy.

## Limits {#limits}

- **Repositories:** The repository must be public. With `chainctl`, your invitation must cover it. With an invite, Chainguard must have approved it.
- **Text:** The title, description, and threat model file of a report have a size limit that they share. If a report is over the limit, `chainctl` says so. An invite to an advisory that's too long gets no answer.
- **Checks at once:** With `chainctl`, you can have a limited number of unfinished checks and fixes. At the limit, wait for one to finish or delete one. A check that starts with an invite might wait for other checks to finish.
- **Checks per day:** The number of checks that start each day is limited. A report over the limit is kept, and its check starts on a later day, counted in UTC. A repeated check counts toward the limit.
- **Network access:** The VM that builds your project can reach a limited set of hosts for source code and packages. If your build needs another host, such as a private package registry, the check might end as `not_sure`, and the evidence names the host that it couldn't reach.

## Next steps

- [Quickstart](/chainguard/guardener/security-report-triage/quickstart/): choose a way to use it, and check your first report.
- [Check a report with chainctl](/chainguard/guardener/security-report-triage/check-a-report/): send reports, read results, and approve replies and fixes.
- [Invite Chainguard to an advisory](/chainguard/guardener/security-report-triage/invite-chainguard/): how invites will work when they're available.
- [chainctl reports command reference](/chainguard/guardener/security-report-triage/chainctl-reports-reference/): every command, flag, state, and JSON field.
- [Troubleshoot Security Report Triage](/chainguard/guardener/security-report-triage/troubleshooting/): what common errors mean and how to fix them.
