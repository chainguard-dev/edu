---
title: "Invite Chainguard to a security advisory"
linktitle: "Invite Chainguard"
description: "Have one private security report checked by adding Chainguard's GitHub user to its advisory, and get the answer as a separate private report on your repository."
type: "article"
date: 2026-12-26T00:00:00+00:00
lastmod: 2026-12-27T04:58:05+00:00
draft: false
tags: ["GitHub", "Security", "AI", "Procedural"]
images: []
menu:
  docs:
    parent: "guardener-security-report-triage"
    identifier: "Security Report Triage Invite Chainguard"
weight: 12
toc: true
---

You can have a private security report checked without installing anything. Add Chainguard's GitHub user to the report's advisory, and Chainguard [checks the report](/chainguard/guardener/security-report-triage/overview/#how-a-check-works). The answer comes back as a separate private report on the same repository, which the person who sent the original can't see.

Use an invite when you want one report checked now and then. To approve each word yourself, [use `chainctl`](/chainguard/guardener/security-report-triage/check-a-report/) instead.

{{< note >}}Invites aren't available yet. This page describes how they will work. Until then, [use `chainctl`](/chainguard/guardener/security-report-triage/check-a-report/).{{< /note >}}

## Prerequisites {#prerequisites}

- **An approved repository.** Chainguard checks reports only for repositories that it has approved, and it approves each one by name. In a repository that isn't approved, adding the user does nothing. The repository must also be public.
- **Private vulnerability reporting, turned on.** Chainguard needs it to file the answer. If it's off, new advisories aren't checked. To turn it on, refer to [GitHub's documentation](https://docs.github.com/en/code-security/security-advisories/working-with-repository-security-advisories/configuring-private-vulnerability-reporting-for-a-repository).
- **Permission to add people to the advisory** on GitHub.
- **An open advisory**, in the **Triage** or **Draft** state.

You don't need `chainctl` or a Chainguard account. Chainguard's user reads only the advisories that you add it to.

## Ask for a check {#ask-for-a-check}

1. Open the advisory on GitHub.
1. Add Chainguard's GitHub user as a collaborator on the advisory. This page will give the username when invites are available.

That starts the check. Chainguard looks for new advisories every 10 minutes. It never comments on your advisory or changes it, so you won't see a confirmation there.

A check runs for up to six hours, and writing a fix takes longer. A check can also wait for another day when a [daily limit](/chainguard/guardener/security-report-triage/overview/#limits) is reached. When it's done, someone at Chainguard reads the answer and has to approve it before it's filed.

## Read the answer {#read-the-answer}

The answer is a new private vulnerability report on your repository, from Chainguard's GitHub user. Its title has the ID of the report that you asked about. This example is invented:

> **Chainguard checked GHSA-2222-3333-4444: it's a real vulnerability (high)**
>
> An archive with a symlink entry can write files outside the target folder.
>
> We reproduced it on `main`.
>
> **Fix:** the pull request in this report's private fork, which says how we tested it. GitHub runs no CI there, so please read it before merging.
>
> **Next:** accept this report and merge the fix here. Then publish GHSA-2222-3333-4444, so its reporter gets the credit, and close this report without publishing it.
>
> **A reply you can send the reporter:**
>
> Thank you for the report. We confirmed it on the main branch: extract.go:41 follows symlink entries, so an archive can write outside the target folder.

At the end, the answer says that AI models wrote it and that a person at Chainguard read it. If the check noticed other problems, they're under **We also noticed**. Those were checked less thoroughly and may be wrong, but read them before you close the answer.

Once you have the answer, you can remove Chainguard's user from the original advisory. If the answer asks you a question, wait until you've decided.

## Act on the answer {#act-on-the-answer}

What to do next depends on the [verdict](/chainguard/guardener/security-report-triage/overview/#verdicts):

| Verdict | What to do |
| ------- | ---------- |
| Real, with a fix | Accept Chainguard's report, review the pull request in its private fork, and merge it. Publish the **original** advisory, and close Chainguard's report without publishing it. |
| Real, without a fix | Fix the problem and publish the original advisory. Close Chainguard's report without publishing it. |
| Already fixed | If people still use the affected versions, publish the original advisory to tell them. Close Chainguard's report without publishing it. |
| Not a vulnerability, or a duplicate of something public | If you agree, close both reports. |
| Your decision | [Decide whether it's a vulnerability](#decide). |
| Not settled | The original report still needs someone to look at it. The answer says what would settle it, if the check knows. |

Publish the original advisory, not Chainguard's, so that the person who reported the problem gets the credit.

Chainguard doesn't reply to the reporter. The answer has a drafted reply that you can copy, change, and post on the original advisory yourself.

> **Warning**: AI models write the answers and fixes, and they can be wrong. Review a fix as you would any contribution. GitHub doesn't run your CI in the private fork.

### Decide whether it's a vulnerability {#decide}

Sometimes the behavior is real, but your project doesn't say whether it counts as a vulnerability. The answer then has the best case for each side, and a reply for each.

- **If it's a bug,** close Chainguard's report and reply to the reporter.
- **If it's a vulnerability,** the answer might offer a fix until a date that it names. To take the offer, accept Chainguard's report on GitHub by that date. Chainguard then tries to write a fix. Someone at Chainguard approves the result, and it's posted as a comment on Chainguard's report, with a pull request in the private fork if there's a fix. If the answer offers no fix, write your own and publish the original advisory.

## Who can see what {#who-can-see-what}

- **The person who reported the problem** can't see Chainguard's report. They still see the original advisory and what you write there.
- **People who can see your repository's private reports** can see Chainguard's report, as with any other private report on GitHub.
- **Chainguard** reads the original advisory's title, description, state, and date, and the GitHub username and ID of the person who reported it.
- **Other maintainers who use Security Report Triage** aren't told about your report. Your report isn't compared with your other private reports either, only with the repository's published advisories and open pull requests.

## Stop a check {#stop-a-check}

To stop before you get an answer, remove Chainguard's user from the advisory, or close or publish the advisory. Chainguard looks for such changes every 10 minutes. The next time that it looks, it stops the check, files nothing, and starts to delete what it stored. If the answer was filed before then, it stays on GitHub. If you add the user again later, or reopen the advisory while the user is still on it, that asks for a new check.

After the answer is filed, close Chainguard's report if you don't want a fix that hasn't been posted yet.

## How long data is kept {#retention}

Chainguard keeps its copy of the report and the answer for up to 90 days from when it first took in the advisory. Backup copies last up to a week longer. There's no command to delete them sooner after the answer is filed. Chainguard's report on GitHub stays in your repository, and is yours to manage.

To avoid checking the same advisory twice, Chainguard keeps the advisory's URL, the outcome, and the date after that. This record has none of the report's text. While it exists, [the advisory isn't checked again](/chainguard/guardener/security-report-triage/troubleshooting/#invite-again). If you stop a check before it's answered, the record is deleted too.

For what the AI model providers receive, refer to [Data and privacy](/chainguard/guardener/security-report-triage/overview/#data-and-privacy).

## If you don't get an answer {#no-answer}

Refer to [Invites](/chainguard/guardener/security-report-triage/troubleshooting/#invites) in the troubleshooting page.
