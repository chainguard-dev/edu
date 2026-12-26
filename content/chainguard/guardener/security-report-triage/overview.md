---
title: "Overview of Security Report Triage"
linktitle: "Overview"
description: "How Chainguard checks a private security report about your open source project, what each verdict means, what gets posted to GitHub, and how your data is handled."
type: "article"
date: 2026-12-26T00:00:00+00:00
lastmod: 2026-12-26T22:27:45+00:00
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

You read the result and decide what to do with it. Nothing is posted to GitHub until you approve it.

{{< note >}}Security Report Triage is available by invitation. An invitation is for your GitHub account, and it names the repositories that you can send reports about. It can also cover all the repositories of one owner.{{< /note >}}

You send reports, read results, and approve replies with the `chainctl reports` commands. To try it, refer to [Check a security report](/chainguard/guardener/security-report-triage/check-a-report/).

## What gets checked {#what-gets-checked}

You can send the private vulnerability reports and draft security advisories of a public GitHub repository. On GitHub, these are the repository's security advisories in the **Triage** and **Draft** states. You can't send reports about private repositories, or advisories that are closed or published.

Each check settles one report. It isn't an audit of your project. If the agents happen to notice another problem along the way, the result mentions it to you, but not to the reporter.

## How a check works {#how-a-check-works}

1. **You send the report.** `chainctl` reads the advisory with your own GitHub credentials and sends its text to Chainguard.
1. **The report is compared with what you already have.** An AI model looks for another report of the same problem among the other open reports that you sent for the repository, its published advisories, and its open pull requests. An earlier report, a published advisory, or a pull request with the same cause makes this report a duplicate, and the check ends there.
1. **The project is built.** An agent builds your project's default branch in an isolated VM and looks for what the project says about its security boundary.
1. **The problem is reproduced, or not.** A second agent tries to make the reported effect happen. If the report covers an earlier version, the agent can test that version too.
1. **Someone else checks the work.** A third agent starts from a clean copy of the build and tests the claim again, without seeing what the second agent concluded. A report is called not real only if this agent also finds evidence that it's wrong.
1. **A fix is written.** If the report is real and affects your default branch, agents write a fix and run the exploit again with the fix in place. You're offered a fix only if the exploit worked before the change and didn't work after it. If the exploit ran out of time instead of failing, the fix's description says so, because that doesn't show that the problem is fixed.
1. **You decide.** You read the verdict, the evidence, the exact reply, and the exact patch, then approve them or don't.

A check runs for up to six hours. Writing a fix takes more time after that, and a check can also wait to start when a [daily limit](#limits) is reached.

## Your project decides what counts {#threat-model}

The same behavior can be a vulnerability in one project and expected in another. Reports are judged by what your project says about itself. The agents read the following on your default branch:

- Your security policy, such as `SECURITY.md`
- Your threat model, such as `THREAT_MODEL.md`
- The security sections of your README and documentation

If a passage clearly covers the case, it settles whether the report is in scope, whichever way it goes. The agents still test whether the behavior happens. If your project doesn't say, defaults settle the plain cases, and close calls come to you as a question.

If your project has no threat model, `chainctl` can help you [draft one](/chainguard/guardener/security-report-triage/check-a-report/#add-a-threat-model).

## Verdicts {#verdicts}

Each finished check has one of the following verdicts. The first column shows the verdict as `chainctl reports list` and JSON output print it.

| Verdict | What it means | What you get |
| ------- | ------------- | ------------ |
| `real` | The reported effect was reproduced, an independent second test confirmed it, and it counts as a vulnerability in your project. | A severity of critical, high, medium, or low, a reply, and a fix if one was written and shown to stop the exploit. |
| `not_real` | There is evidence that the report is wrong, and the independent second test agreed. Examples are code that doesn't exist, an exploit that can't work, or behavior that your project puts out of scope. | A reply that gives the reason. |
| `already_fixed` | The problem was real in an earlier version that the report covers, and your default branch no longer has it. | A reply that names the version with the fix. |
| `duplicate` | The report has the same cause as an earlier report that you sent, a published advisory, or an open pull request. | A short reply. It links to the match only if the match is public. The report itself isn't tested. |
| `your_call` | The behavior happens, but your project doesn't say whether it counts as a vulnerability. | A question for you, the best case for each answer, and a recommendation. |
| `not_sure` | The check couldn't settle the report. | A reply that asks the one question that would settle it, or a note that says why the check couldn't finish. |

Failing to reproduce a problem isn't treated as proof that the report is wrong. That ends as `not_sure`, not `not_real`.

## What gets posted, and by whom {#what-gets-posted}

Chainguard doesn't post to GitHub for you. When you approve a result, `chainctl` posts it from your computer, with your GitHub credentials, as you. It posts the following, in this order:

1. The fix, if there is one, as a pull request in the advisory's temporary private fork. If the advisory has no private fork, `chainctl` creates one.
1. The reply, as a comment on the advisory. The reporter can see it.
1. If you ask for it, the advisory is closed. You can reopen it on GitHub.

`chainctl` never merges a pull request, publishes an advisory, or pushes to your public repository. You do those things yourself on GitHub, when you're ready.

Some of the result is never posted, so the reporter doesn't see it: the summary, the evidence, the notes, any related reports, other problems the agents noticed, and the reasons you give for a decision.

## Review before you approve {#review-before-you-approve}

AI models write the verdicts, replies, and fixes, and they can be wrong. Read the reply before you post it under your name, and review the patch as you would any contribution. The tests cover the reported exploit, not every way to reach the problem. Each fix's description says how it was tested, including whether your project's own tests were run.

## Data and privacy {#data-and-privacy}

**What you send.** For each report, Chainguard receives the advisory's title, description, severity, weakness types (CWEs), state, and date, and the GitHub username and ID of the person who reported it. If you pass a threat model file, Chainguard receives that too. When you approve a result, `chainctl` sends the advisory's current text again. Your GitHub token stays on your computer and is never sent to Chainguard.

**What else is stored.** With the report, Chainguard stores what the check found, your answer to a question and the reason you gave, the text that you approved, including any reply, title, or description of your own, your GitHub username and ID, and links to what you posted.

**Which maintainers can see it.** Only the person who sent a report can get its result with `chainctl`. The repository's other maintainers and administrators can't. If two maintainers send the same advisory, each gets a separate result, and Chainguard tells neither about the other. What either of them posts to GitHub is visible to everyone with access to the advisory.

**How long it's kept.** Chainguard keeps a report and its result for up to 90 days from the day that you first sent it. Checking it again, or approving it, doesn't extend that time. Backup copies last up to a week longer. The evidence can expire before the rest of the report does.

**Deleting it sooner.** You can [delete a report](/chainguard/guardener/security-report-triage/check-a-report/#delete-a-report) at any time. Its text and drafts are removed immediately, a running check is stopped, and what the check stored is erased after that. Backup copies last up to a week longer. Deleting a report changes nothing on GitHub.

**The AI model provider.** The models run on Google Cloud, which may keep what is sent to them for up to 30 days to check for abuse. Its authorized staff may review it. Deleting a report from Chainguard doesn't remove that copy.

## Limits {#limits}

- **Repositories:** The repository must be public, and your invitation must cover it.
- **Text:** The title, description, and threat model file of a report have a size limit that they share. If a report is over the limit, the error says so.
- **Checks at once:** You can have a limited number of unfinished checks and fixes. At the limit, wait for one to finish or delete one.
- **Checks per day:** The number of checks that start each day is limited. A report over the limit is kept, and its check starts on a later day, counted in UTC. A repeated check counts toward the limit.
- **Network access:** The VM that builds your project can reach a limited set of hosts for source code and packages. If your build needs another host, such as a private package registry, the check might end as `not_sure`, and the evidence names the host that it couldn't reach.

## Next steps

- [Check a security report](/chainguard/guardener/security-report-triage/check-a-report/): send your first report, read the result, and approve a reply.
- [chainctl reports command reference](/chainguard/guardener/security-report-triage/chainctl-reports-reference/): every command, flag, state, and JSON field.
- [Troubleshoot Security Report Triage](/chainguard/guardener/security-report-triage/troubleshooting/): what common errors mean and how to fix them.
