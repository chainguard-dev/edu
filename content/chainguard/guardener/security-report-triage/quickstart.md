---
title: "Quickstart: Check your first security report"
linktitle: "Quickstart"
description: "Go from a private security report on GitHub to an approved reply with four chainctl commands, and choose between chainctl and an invite."
type: "article"
date: 2026-12-26T00:00:00+00:00
lastmod: 2026-12-27T00:23:54+00:00
draft: false
tags: ["chainctl", "GitHub", "Security", "Getting Started"]
images: []
menu:
  docs:
    parent: "guardener-security-report-triage"
    identifier: "Security Report Triage Quickstart"
weight: 3
toc: true
---

Security Report Triage, also known as the Slop Shield, checks the private security reports that people send to your open source project. This quickstart takes one report from GitHub to an approved reply with `chainctl`.

## Which way should I use? {#which-way}

| | `chainctl` | [Invite](/chainguard/guardener/security-report-triage/invite-chainguard/) |
| --- | --- | --- |
| **Use it when** | You want to read and approve every word before it's posted. | You want one report checked and don't want to install anything. |
| **You start a check by** | Running a command. | Adding Chainguard's GitHub user to the advisory. |
| **Who approves** | You. | Someone at Chainguard, before you get the answer. |
| **Who posts** | Your computer, as you. | Chainguard's GitHub user, in a separate private report. |
| **What the reporter gets** | The reply that you approve. | Nothing from Chainguard. You reply. |

Invites aren't available yet, so use `chainctl` for now. The rest of this page does.

## Prerequisites {#prerequisites}

- An invitation that covers your GitHub account and the repository. The repository must be public.
- An open private report that you can see on GitHub, as an administrator or security manager of the repository.
- [`chainctl`](/platform/chainctl-usage/how-to-install-chainctl/), [`git`](https://git-scm.com/), and the [GitHub CLI](https://cli.github.com/). If you already have `chainctl`, [update it](/platform/chainctl-usage/chainctl-version-update/).

The examples use an invented project, `tinyzip/tinyzip`, and an invented report, `GHSA-2222-3333-4444`. Replace them with your own.

## Step 1: Send the report {#send-the-report}

Sign in to the GitHub CLI if you haven't, and then send the report:

```shell
gh auth login
```

```shell
chainctl reports submit tinyzip/tinyzip GHSA-2222-3333-4444
```

If your project has no threat model or security policy, `chainctl` first offers to help you draft one. Press **Enter** to continue without one.

The command lists the report, explains what happens to your data, and asks you to confirm. Enter `y`. If your browser opens, sign in to Chainguard with the same GitHub account. The output ends like this:

```
Do you want to continue? [y,N]: y
Sent GHSA-2222-3333-4444.

To see how the checks are going:
  chainctl reports list tinyzip/tinyzip
```

## Step 2: Wait for the check {#wait-for-the-check}

A check can take up to six hours, and writing a fix takes longer. You can close your terminal in the meantime. `chainctl` doesn't notify you, so list your reports to see where they are:

```shell
chainctl reports list tinyzip/tinyzip
```

When the check is done, the `STATE` column says `ready`. The sample output from here on is for a real report with a fix, so yours might look different:

```
       REPORT        | STATE |  NEXT   | VERDICT | SEVERITY | AGE  |              TITLE
---------------------|-------|---------|---------|----------|------|---------------------------------
 GHSA-2222-3333-4444 | ready | approve | real    | high     | 3d1h | Path traversal through symlinks

To read the first one:
  chainctl reports show GHSA-2222-3333-4444
```

If it says `question`, the check needs a decision from you first. Refer to [Answer a question](/chainguard/guardener/security-report-triage/check-a-report/#answer-a-question).

## Step 3: Read the result {#read-the-result}

```shell
chainctl reports show GHSA-2222-3333-4444
```

The output has the verdict, a part that only you see, the exact reply, the fix if there is one, and the command to run next. This sample is shortened:

```
REAL, high: Path traversal through symlinks
GHSA-2222-3333-4444  tinyzip/tinyzip  reported by @mallory  2026-12-20
https://github.com/tinyzip/tinyzip/security/advisories/GHSA-2222-3333-4444
Ready for you to approve. Nothing is posted yet.

=== Only you see this ===
  An archive with a symlink entry can write files outside the target folder.
[...]
=== This would be posted as you, and the reporter will see it ===
Reply:
  | Thank you for the report. We confirmed it on the main branch: extract.go:41 follows symlink entries, so an archive can write outside the target folder.
[...]
=== Next: approve and post exactly this ===
  chainctl reports approve GHSA-2222-3333-4444 --digest 9f2c41d7a05be8363c1f7e92b4d80a6e5521c3f9078bd46ea1390c5df7268b14
```

If there's no `approve` command at the end, there's nothing to approve yet. Follow the step that the output gives instead, or refer to [Troubleshoot Security Report Triage](/chainguard/guardener/security-report-triage/troubleshooting/#nothing-to-approve).

AI models wrote the reply and the fix. Read both before you continue. The complete output is in [Read the result](/chainguard/guardener/security-report-triage/check-a-report/#read-the-result).

## Step 4: Approve and post {#approve-and-post}

If you agree, copy the `approve` command from the end of your own output, with its digest:

```shell
chainctl reports approve GHSA-2222-3333-4444 --digest [[DIGEST]]
```

`chainctl` posts the reply, and the fix if there is one, to GitHub from your computer, as you. In your output, links replace the `[[LINK]]` placeholders:

```
Approved. Posting as ana.
Posted:
  Private pull request: [[LINK]]
  Reply: [[LINK]]

Last step: https://github.com/tinyzip/tinyzip/security/advisories/GHSA-2222-3333-4444
Press "Merge pull request" there, then publish.
```

The reporter now has your reply. In this sample, nothing is public until you merge the fix and publish the advisory on GitHub. If a report isn't a vulnerability, there's nothing to merge or publish.

## Next steps

- [Overview of Security Report Triage](/chainguard/guardener/security-report-triage/overview/): what a check does, what each verdict means, and how your data is handled.
- [Check a report with chainctl](/chainguard/guardener/security-report-triage/check-a-report/): change the reply, leave out the fix, or ask for another check.
