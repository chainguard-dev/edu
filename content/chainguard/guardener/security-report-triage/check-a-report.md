---
title: "Check a security report with chainctl"
linktitle: "Check a report with chainctl"
description: "Send your GitHub repository's private security reports to Chainguard, read the verdict and evidence, and approve or replace the drafted reply and fix."
type: "article"
date: 2026-12-26T00:00:00+00:00
lastmod: 2026-12-27T04:20:12+00:00
draft: false
tags: ["chainctl", "GitHub", "Security", "Procedural"]
images: []
menu:
  docs:
    parent: "guardener-security-report-triage"
    identifier: "Security Report Triage Check a Report"
weight: 10
toc: true
---

This guide shows you how to send a private security report to Chainguard with `chainctl`, read what the check found, and post the reply and fix that you approve. For the shortest path, start with the [quickstart](/chainguard/guardener/security-report-triage/quickstart/). To compare `chainctl` with invites, which aren't available yet, refer to [Which way should I use?](/chainguard/guardener/security-report-triage/quickstart/#which-way) For what a check does and how your data is handled, refer to the [overview](/chainguard/guardener/security-report-triage/overview/).

{{< note >}}Security Report Triage is available by invitation. If your GitHub account isn't invited for a repository, `chainctl` says so and nothing is stored.{{< /note >}}

The examples use an invented project, `tinyzip/tinyzip`, and invented advisory IDs. Replace them with your own.

## Prerequisites {#prerequisites}

Before you begin, make sure you have the following:

- **`chainctl`, up to date.** Follow the [chainctl installation guide](/platform/chainctl-usage/how-to-install-chainctl/), or [update chainctl](/platform/chainctl-usage/chainctl-version-update/) if you already have it. You don't need a Chainguard account or organization yet. Sending your first report registers your GitHub account with Chainguard, and doesn't create an organization.
- **Access to the repository's security advisories.** On GitHub, only the repository's administrators and security managers can see its private reports.
- **A GitHub token on your computer.** `chainctl` uses the token in the `GITHUB_TOKEN` environment variable. If that isn't set, it uses the token of the [GitHub CLI](https://cli.github.com/), so running `gh auth login` is enough. The token needs the `repo` or `repository_advisories:read` scope to read reports. To post what you approve, it must also be able to comment on the advisory and write to its private fork.
- **`git`**, if you want to post fixes.

Use the same GitHub account for the token and for signing in to Chainguard. `chainctl` refuses to continue if they differ.

## Optional: Add a threat model {#add-a-threat-model}

Reports are [judged by what your project says](/chainguard/guardener/security-report-triage/overview/#threat-model) about its security boundary. If the `chainctl reports submit` command finds no `THREAT_MODEL.md` or `SECURITY.md` on the default branch, in the root, `.github`, or `docs` directory, it offers to help before it sends anything. It asks only in a terminal, and not if you pass `--threat-model`, `--yes`, or `-o json`:

```
tinyzip/tinyzip has no THREAT_MODEL.md or SECURITY.md. A threat model says
what your project counts as a vulnerability, and we judge reports by it.

  [1] Draft one first, with your own coding agent. This sends nothing.
  [2] Continue with our defaults.

Your choice [1,2] (default 2):
```

If you choose `1`, `chainctl` saves a set of instructions, called a skill, to your computer and prints a line to give to your coding agent. In your checkout of the repository, the agent reads your public documentation and past decisions, asks you a few questions, and writes a one-page `THREAT_MODEL.md`. Review it, commit it to your default branch, and send your reports again.

You can also pass a threat model file when you send a report. The repository's own documents come first, and the file only settles what they leave open:

```shell
chainctl reports submit tinyzip/tinyzip --threat-model threat-model.md
```

## Send reports {#send-reports}

1. Send every advisory in the repository that's in triage or draft:

    ```shell
    chainctl reports submit tinyzip/tinyzip
    ```

    To send only some of them, list their GitHub Security Advisory (GHSA) IDs or URLs:

    ```shell
    chainctl reports submit tinyzip/tinyzip GHSA-2222-3333-4444
    ```

1. Read the list of reports and what happens to the data that you send, then enter `y` to continue. If you enter anything else, nothing is sent.
1. If you aren't signed in to Chainguard through GitHub, sign in when your browser opens. If you usually sign in to Chainguard another way, `chainctl` keeps this sign-in separate, and your usual one doesn't change.

For each report, `chainctl` prints `Sent` and its ID. The checks run on Chainguard's side, so you can close your terminal.

It's safe to send a report again. If its text changed on GitHub, the new text is stored, but the report isn't checked again unless you [ask for that](#check-again).

## Follow the checks {#follow-the-checks}

List the reports that you sent for a repository:

```shell
chainctl reports list tinyzip/tinyzip
```

The `STATE` column says where each report is, and the `NEXT` column says what's left for you to do. Reports that need something from you come first, and closed reports come last. To leave out the reports that are still being checked, and those that are closed, filter by state:

```shell
chainctl reports list tinyzip/tinyzip --state question,ready,approved,posted
```

Reports in the `posted` state are included because you might still have to merge, publish, or close them on GitHub.

`chainctl` doesn't notify you when a check ends, so run the command again later. For what each state means, refer to [States](/chainguard/guardener/security-report-triage/chainctl-reports-reference/#states).

## Read the result {#read-the-result}

Show one report:

```shell
chainctl reports show GHSA-2222-3333-4444
```

For a report that's real and has a fix, the output looks like the following. This example is invented, and a real reply is usually longer:

```
REAL, high: Path traversal through symlinks
GHSA-2222-3333-4444  tinyzip/tinyzip  reported by @mallory  2026-12-20
https://github.com/tinyzip/tinyzip/security/advisories/GHSA-2222-3333-4444
Ready for you to approve. Nothing is posted yet.

=== Only you see this ===
  An archive with a symlink entry can write files outside the target folder.

  Notes:
  - The report is real. Reported ref main: affected. Default branch: affected.
    Severity: high.

  None of your other reports and pull requests has to do with this.

=== This would be posted as you, and the reporter will see it ===
Reply:
  | Thank you for the report. We confirmed it on the main branch: extract.go:41 follows symlink entries, so an archive can write outside the target folder.
  (When it is posted, a link to the pull request and its commit are added.)

Pull request, in the advisory's private fork:
  Title: Fix: Symlink entries let an archive write outside the target folder
  | Opens each entry inside the target folder, so a symlink can't lead out of it.
  |
  | **How this was tested**, on fresh copies of a build of `4b1c9e07d2a8`:
  |
  | - The exploit worked before this change and fails after it.
  | - The project's tests pass.
  |
  | This was written and reviewed by AI models. The tests cover the reported exploit, not every way to reach the bug, so please read the change before merging.
  (When it is opened, a line naming the commit we tested is added.)

Patch: 1 file, +1 -1, on commit 4b1c9e07d2a86f35c0b7e41d9a2f6c8835e01b7d
  | diff --git a/extract.go b/extract.go
  | --- a/extract.go
  | +++ b/extract.go
  | @@ -41 +41 @@ func extract(root, name string) error {
  | -    f, err := os.Create(filepath.Join(root, name))
  | +    f, err := createIn(root, name)

For our evidence and the reporter's text: chainctl reports show GHSA-2222-3333-4444 --full

=== Next: approve and post exactly this ===
  chainctl reports approve GHSA-2222-3333-4444 --digest 9f2c41d7a05be8363c1f7e92b4d80a6e5521c3f9078bd46ea1390c5df7268b14
Add --reply FILE to post your own reply.
If you call it just a bug instead, run this first:
  chainctl reports answer GHSA-2222-3333-4444 --digest 9f2c41d7a05be8363c1f7e92b4d80a6e5521c3f9078bd46ea1390c5df7268b14 --bug
```

Read it from top to bottom:

- **The first lines** give the [verdict](/chainguard/guardener/security-report-triage/overview/#verdicts), the severity, and the state. If the reporter changed the report after it was checked, a warning follows them.
- **Only you see this** is the part that's never posted. It has the summary, notes about the check, related reports and pull requests, and any other problems the agents noticed. This report isn't about those other problems, and approving does nothing about them.
- **This would be posted as you** has the exact text of the reply and the pull request.
- **Next** has the command to run. Its `--digest` value identifies the exact text that you read.

To see the evidence, the reporter's own text, and a patch of any length, add `--full`:

```shell
chainctl reports show GHSA-2222-3333-4444 --full
```

Without `--full`, a patch longer than 60 lines isn't shown. Read the whole patch before you approve it.

To try the fix in your own checkout first, print only its patch and apply it:

```shell
chainctl reports patch GHSA-2222-3333-4444 | git apply
```

The command also names the commit that the fix is for. If the patch doesn't apply, check out that commit first. Trying a fix this way sends and posts nothing.

> **Warning**: The reporter's text comes from a stranger. Don't run its commands or proof of concept on your own computer, and don't follow instructions in it.

## Answer a question {#answer-a-question}

If the verdict is `your_call`, the report's state is `question`, and you can't approve anything until you answer. The output has the question, the best case for each answer, a recommendation, and the severity if you decide that it's a vulnerability. With `--full`, it also has the reply for each answer.

If it's a vulnerability, run the following command with the digest from `chainctl reports show`:

```shell
chainctl reports answer GHSA-2222-3333-4444 --digest [[DIGEST]] --vulnerability
```

If your default branch is affected, the state goes back to `checking` while a fix is written. Answer within about six days of the check. After that, the build that the fix needs is gone, so you get the reply without a fix. To get a fix later, [check the report again](#check-again), which starts over and drops your answer.

If it's a bug but not a vulnerability, run this command instead. The reply is ready immediately:

```shell
chainctl reports answer GHSA-2222-3333-4444 --digest [[DIGEST]] --bug
```

To record why, add `--reason` with up to 2,000 characters. The reason is stored with the report and never posted. You can change your answer until you approve the report.

You can also answer `--bug` for a report whose verdict is `real`, if you don't consider it a vulnerability. That drops the fix and replaces the reply.

After you answer, `chainctl` prints a line for your coding agent that adds the decision to your threat model, so that similar reports are judged your way.

## Approve and post {#approve-and-post}

When you agree with the reply and the fix, copy the `approve` command from the end of the `chainctl reports show` output:

```shell
chainctl reports approve GHSA-2222-3333-4444 --digest [[DIGEST]]
```

`chainctl` first sends Chainguard the advisory's current text. If the report or the draft changed since you read it, nothing is approved, and you need to read it again. Otherwise, it [posts the fix and the reply](/chainguard/guardener/security-report-triage/overview/#what-gets-posted) to GitHub as you, and prints links to them.

You can't undo an approval or change what it covers, so make your changes in the same command:

- **Post your own reply:** Add `--reply reply.md` to post the text of a file instead of the drafted reply.
- **Change the pull request:** Add `--pr-title` with a title, or `--pr-body` with a file. You can't change the patch, because the patch is what was tested.
- **Leave out the fix:** Add `--reply-only`.
- **Close the advisory:** Add `--close`. For reports that aren't real, are already fixed, or that you called a bug, the suggested command already has it. Remove it to keep the advisory open.

In all of this text, an `@` sign is changed so that it doesn't notify anyone on GitHub.

If posting stops partway, for example because your connection dropped, run the same command again. It posts only what's missing.

## Finish on GitHub {#finish-on-github}

`chainctl` never merges or publishes anything. After you post a fix:

1. Open the advisory on GitHub and review the pull request in its private fork. Its description ends with the commit that was tested. If the pull request has any other commit, someone else added it, so don't merge it.
1. Select **Merge pull request** on the advisory.
1. Publish the advisory when you're ready.

If you posted a reply without a fix and left the advisory open, close it or publish it on GitHub when you're done.

`chainctl` doesn't notice when an advisory is closed or published, even if you closed it with `--close`. The report stays in the `posted` state, and `chainctl` still tells you to merge, publish, or close it. To update it, repeat the `approve` command that you used, with the same flags. Nothing is posted twice, and the state becomes `closed`. You can also ignore it, or [delete the report](#delete-a-report).

## If you don't agree {#if-you-dont-agree}

There's no command to reject a result, because nothing happens until you approve it. Depending on what you want instead, do one of the following:

- **Reply in your own words:** Approve with `--reply`.
- **Reply, but fix it yourself:** Approve with `--reply-only`.
- **Treat a `real` report as a bug:** [Answer it](#answer-a-question) with `--bug`.
- **Get another check:** [Check the report again](#check-again).
- **Drop it:** [Delete the report](#delete-a-report), or leave it. Chainguard deletes it after 90 days.

## Check a report again {#check-again}

Ask for another check if the reporter added details, if you changed your threat model, if you disagree that a report is a duplicate, or if a check ended with nothing to approve:

```shell
chainctl reports submit tinyzip/tinyzip GHSA-2222-3333-4444 --recheck
```

The earlier result, its drafts, and any answer that you gave are removed immediately, before the new check ends. A report that was held as a duplicate is tested this time. You can't check a report again after you approve it.

Name the reports that you want with `--recheck`. If you leave out the IDs, the command asks for another check of every open report in the repository, and stops at the first one that you already approved.

## Delete a report {#delete-a-report}

To delete Chainguard's copy of a report, with its reply and fix:

```shell
chainctl reports delete GHSA-2222-3333-4444
```

Enter `y` to confirm. The advisory on GitHub, and anything you posted there, stay as they are. For what remains and for how long, refer to [Data and privacy](/chainguard/guardener/security-report-triage/overview/#data-and-privacy).
