---
title: "Manage security reports with chainctl"
linktitle: "Manage reports with chainctl"
description: "Turn on checks for your GitHub repository's private security reports, read the verdict and evidence, and approve or replace the drafted reply and fix."
type: "article"
date: 2026-12-26T00:00:00+00:00
lastmod: 2026-12-30T19:09:38+00:00
draft: false
tags: ["chainctl", "GitHub", "Security", "Procedural"]
images: []
menu:
  docs:
    parent: "guardener-security-report-triage"
    identifier: "Security Report Triage Manage Reports"
weight: 10
toc: true
---

This guide shows you how to turn on checks for a repository's private security reports, read what a check found, and post the reply and fix that you approve. For the shortest path, start with the [quickstart](/chainguard/guardener/security-report-triage/quickstart/). For what a check does and how your data is handled, refer to the [overview](/chainguard/guardener/security-report-triage/overview/).

The examples use an invented project, `tinyzip/tinyzip`, and invented advisory IDs. Replace them with your own.

## Prerequisites {#prerequisites}

Before you begin, make sure you have the following:

- **The admin role on a public GitHub repository.** All of the repository's administrators can use these commands, and they share the same reports and results.
- **The Chainguard App, installed on the repository,** with permission to read its contents and security advisories. Refer to [Install the Chainguard App](/chainguard/guardener/security-report-triage/quickstart/#install-the-app).
- **`chainctl` 0.2.435 or later.** Follow the [chainctl installation guide](/platform/chainctl-usage/how-to-install-chainctl/), or [update chainctl](/platform/chainctl-usage/chainctl-version-update/) if you already have it. You sign in to Chainguard through GitHub. You don't need a Chainguard organization. The output and error messages of your version can differ slightly from the ones on these pages.

To post what you approve, you also need the following:

- **A GitHub token on your computer.** `chainctl` uses the token in the `GITHUB_TOKEN` environment variable. If that isn't set, it uses the token of the [GitHub CLI](https://cli.github.com/), so running `gh auth login` is enough. The token must be able to comment on the advisory and write to its private fork. It must belong to the GitHub account that you signed in to Chainguard with.
- **`git`**, if there's a fix to post.

## Turn on checks {#turn-on-checks}

Show a repository's settings:

```shell
chainctl reports settings tinyzip/tinyzip
```

Checks are off at first:

```
tinyzip/tinyzip
  Check new private reports: off
  Write fixes: on

It has no SECURITY.md. If you add one that says what counts as a vulnerability,
checks go by it.

To check new reports:
  chainctl reports settings tinyzip/tinyzip --check-reports
```

Turn them on:

```shell
chainctl reports settings tinyzip/tinyzip --check-reports
```

The change applies to the reports that arrive from then on. The settings belong to the repository, so any of its administrators can change them.

By default, Chainguard also writes a fix for each real vulnerability that affects your default branch. To get only verdicts and replies, turn off fixes:

```shell
chainctl reports settings tinyzip/tinyzip --write-fixes=false
```

### Say what counts as a vulnerability {#add-a-threat-model}

Reports are [judged by what your project says](/chainguard/guardener/security-report-triage/overview/#threat-model) about its security boundary. If your repository has no `SECURITY.md`, add one in the root, `.github`, or `docs` directory of the default branch. Say what your project promises, what it doesn't defend against, and what you treat as an ordinary bug. For more detail, add a `THREAT_MODEL.md`. The file has to be in the repository itself. A default `SECURITY.md` that your organization keeps in its `.github` repository doesn't count.

## Follow the checks {#follow-the-checks}

List a repository's reports:

```shell
chainctl reports list tinyzip/tinyzip
```

The `STATE` column says where each report is, and the `NEXT` column says what's left for you to do. Reports that need something from you come first, and closed reports come last. To list only the reports that need you, filter by state:

```shell
chainctl reports list tinyzip/tinyzip --state question,ready,approved,posted
```

Reports in the `posted` state are included because you might still have to merge, publish, or close them on GitHub.

You aren't notified when a report arrives at Chainguard or when its check ends, so run the command again later. For what each state means, refer to [States](/chainguard/guardener/security-report-triage/chainctl-reports-reference/#states).

## Read a result {#read-a-result}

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
  - There is a draft of the advisory's public entry, with the affected versions,
    in case you publish it. To read and copy it: chainctl reports show
    GHSA-2222-3333-4444 --full
  - If you want to approve the reply, do that before you copy the draft to
    GitHub. Copying it changes the report, so an approval of what you read
    before is refused.

  None of your other reports and pull requests has to do with this.

=== This would be posted as you, and the reporter will see it ===
Reply:
  | Thank you for the report. We confirmed it on the main branch: extract.go:41 follows symlink entries, so an archive can write outside the target folder.
  (When it is posted, a link to the pull request and its commit are added.)

Pull request, in the advisory's private fork:
  Title: Keep symlink entries inside the target folder
  | Opens each entry inside the target folder, so a symlink can't lead out of it.
  |
  | **How this was tested**, on Linux only, on fresh copies of a build of `4b1c9e07d2a8`:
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

To try the fix in your checkout:
  chainctl reports patch GHSA-2222-3333-4444 | git apply
  Your CI was not run on it.

For our evidence and the reporter's text: chainctl reports show GHSA-2222-3333-4444 --full

=== Next: approve and post exactly this ===
  chainctl reports approve GHSA-2222-3333-4444 --digest 9f2c41d7a05be8363c1f7e92b4d80a6e5521c3f9078bd46ea1390c5df7268b14
Add --reply FILE to post your own reply.
If you call it just a bug instead, run this first:
  chainctl reports answer GHSA-2222-3333-4444 --digest 9f2c41d7a05be8363c1f7e92b4d80a6e5521c3f9078bd46ea1390c5df7268b14 --bug
```

Read it from top to bottom:

- **The first lines** give the [verdict](/chainguard/guardener/security-report-triage/overview/#verdicts), the severity, and the state. If the report changed after it was checked, a warning follows them. After you approve, that can be your own change, such as copying the advisory draft to GitHub.
- **Only you see this** is for the repository's administrators, and is never posted. It has the summary, related reports and pull requests, and any other problems the agents noticed. This report isn't about those other problems, and approving does nothing about them. If a vulnerability has no fix, a note says why. Another note says if there's an [advisory draft](#copy-the-advisory-draft).
- **This would be posted as you** has the exact text of the reply and the pull request.
- **Next** has the command to run. Its `--digest` value identifies the exact text that you read.

To see the evidence, the reporter's own text, the advisory draft, and a patch of any length, add `--full`:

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

If the verdict is `your_call`, the report's state is `question`, and you can't approve anything until you answer. The output has the question, the best case for each answer, a recommendation, and the severity if you decide that it's a vulnerability. With `--full`, it also has the reply for each answer. The end of the output looks like this:

```
=== The question ===
  Does tinyzip promise that extract returns an error, and never panics, on an
  untrusted archive?

The case for a vulnerability:
  The README says that extract is safe to use on uploads, so a server that
  does can be stopped by one request.

The case for just a bug:
  Nothing is read or written that shouldn't be, and a caller can recover from
  the panic.

We recommend: a vulnerability
If it is a vulnerability, its severity is medium.
  It only affects availability.

For our evidence and the reporter's text: chainctl reports show GHSA-2222-3333-4444 --full

=== Next: answer the question ===
If it is a vulnerability:
  chainctl reports answer GHSA-2222-3333-4444 --digest 9f2c41d7a05be8363c1f7e92b4d80a6e5521c3f9078bd46ea1390c5df7268b14 --vulnerability
If it is just a bug:
  chainctl reports answer GHSA-2222-3333-4444 --digest 9f2c41d7a05be8363c1f7e92b4d80a6e5521c3f9078bd46ea1390c5df7268b14 --bug
Nothing is posted until you approve the reply. Add --reason TEXT to note why; it is never posted.
```

Copy one of the two `answer` commands from the end of your own output, which has the digest filled in.

If it's a vulnerability, run the first one:

```shell
chainctl reports answer GHSA-2222-3333-4444 --digest [[DIGEST]] --vulnerability
```

If your default branch is affected and fixes are on, the state goes back to `checking` while Chainguard tries to write a fix. A fix isn't guaranteed. If there's none, you still get the reply, and the result says why. Answer within about six days of the check. After that, the build that the fix needs is gone, so you get the reply without a fix.

If it's a bug but not a vulnerability, run the second one. The reply is ready immediately:

```shell
chainctl reports answer GHSA-2222-3333-4444 --digest [[DIGEST]] --bug
```

To record why, add `--reason` with up to 2,000 characters. The reason is stored with the report, where the other administrators can read it, and is never posted. Any administrator can change the answer until the report is approved.

You can also answer `--bug` for a report whose verdict is `real`, if you don't consider it a vulnerability. That drops the fix and replaces the reply.

After you answer, `chainctl` prints a line for your coding agent that adds the decision to your threat model, so that similar reports are judged your way.

## Approve and post {#approve-and-post}

When you agree with the reply and the fix, copy the `approve` command from the end of the `chainctl reports show` output:

```shell
chainctl reports approve GHSA-2222-3333-4444 --digest [[DIGEST]]
```

If the report or the draft changed since you read it, nothing is approved, and you need to read it again. Otherwise, `chainctl` [posts the fix and the reply](/chainguard/guardener/security-report-triage/overview/#what-gets-posted) to GitHub as you, and prints links to them.

You can't undo an approval or change what it covers, so make your changes in the same command:

- **Post your own reply:** Add `--reply reply.md` to post the text of a file instead of the drafted reply.
- **Change the pull request:** Add `--pr-title` with a title, or `--pr-body` with a file. You can't change the patch, because the patch is what was tested.
- **Leave out the fix:** Add `--reply-only`. If the report has no fix, you don't need this flag.
- **Close the advisory:** Add `--close`. For reports that aren't real, are already fixed, or that you called a bug, the suggested command already has it. Remove it to keep the advisory open.

In all of this text, an `@` sign is changed so that it doesn't notify anyone on GitHub.

If posting stops partway, for example because your connection dropped, run the same command again. It posts only what's missing.

## Finish on GitHub {#finish-on-github}

`chainctl` never merges or publishes anything. After you post a fix:

1. Open the advisory on GitHub. If it's still in triage, select **Accept and open as draft**. This doesn't make it public, but you can only publish a draft.
1. Review the pull request in the private fork. Its description ends with the commit that was tested. If the pull request has any other commit, someone else added it, so don't merge it.
1. Make sure that the fork has no other open pull request. You can't merge them one by one: GitHub merges all of the fork's open pull requests together. It doesn't run status checks on them or enforce your branch protection rules.
1. When you're ready to ship, select **Merge pull request** on the advisory. This makes the change public in your repository.
1. When a release has the fix, fill in the advisory. You can start from the [advisory draft](#copy-the-advisory-draft). Then publish the advisory.

For the details, refer to GitHub's documentation on [handling private reports](https://docs.github.com/en/code-security/how-tos/report-and-fix-vulnerabilities/fix-reported-vulnerabilities/manage-vulnerability-reports), [private forks](https://docs.github.com/en/code-security/security-advisories/working-with-repository-security-advisories/collaborating-in-a-temporary-private-fork-to-resolve-a-repository-security-vulnerability), and [publishing](https://docs.github.com/en/code-security/how-tos/report-and-fix-vulnerabilities/fix-reported-vulnerabilities/publish-repository-advisory).

If you posted a reply without a fix and left the advisory open, close it or publish it on GitHub when you're done.

When the advisory is closed or published, the report's state becomes `closed`. You can read the report for 30 more days, and then Chainguard deletes it.

## Copy the advisory draft {#copy-the-advisory-draft}

For most reports that are a vulnerability, or were one in an earlier version, the result has a [draft of the advisory's public entry](/chainguard/guardener/security-report-triage/overview/#advisory-draft). To read it, show the report with `--full`:

```shell
chainctl reports show GHSA-2222-3333-4444 --full
```

The draft is under `A draft of the advisory. Some of it is only for you`. This example is invented:

```
=== A draft of the advisory. Some of it is only for you ===
  | An AI model wrote this draft, and nothing was posted. Check it before you copy it to GitHub: what you publish is public.
  |
  | --- How we know the versions. For you, not to publish.
  |
  | github.com/tinyzip/tinyzip
  |   1.6.1: affected. TESTED, the exploit was run on it. The exploit wrote a file outside the folder.
  |   1.2.0: affected. READ IN SOURCE, not run. It follows symlink entries with the same code.
  |   1.1.0: not affected. READ IN SOURCE, not run. It skips symlink entries.
  |   Range >= 1.2.0: The first release with the commit that added symlink support. No release has a fix.
  |     Introduced by commit c07d5a1e9b3f4826d0e7a95b1c6f38d24e90ab71
  |   Last affected version tested: 1.6.1, on 2026-12-20
  |   Any version that isn't listed is INFERRED.
  |
  | --- To publish: the form's fields.
  |
  | Title: Path traversal through symlinks in tinyzip extract
  |
  | Ecosystem: go
  | Package name: github.com/tinyzip/tinyzip
  | Affected versions: >= 1.2.0
  | Patched versions: (none that we know of)
  |   Once a release has the fix, change both lines before you publish. FIXED is that release's version:
  |     Affected versions: >= 1.2.0, < FIXED
  |     Patched versions: FIXED
  |
  | Severity: high
  | Weakness: CWE-59
  |
  | Once a release has the fix, also change the description below if it says that no release has it.
  |
  | --- To publish: the description. It is all that follows.
  |
  | Extracting an archive that has a symlink entry can write files outside the target folder.
  |
  | Anyone who can supply an archive to a program that uses `extract` can do this. The default configuration is affected.
```

Only the two parts that start with `To publish` are for the advisory. The first part tells you how the versions are known, so that you can check the ranges.

1. If you want to approve the reply, do that first. Copying the draft to GitHub changes the report, and an approval of what you read before is then refused. For a report that's `already_fixed`, leave out `--close` if you want to publish.
1. Read the notes in the output. If one starts with `Look at this before you publish`, fix that text when you copy it. The notes can't catch everything, so also make sure that the draft doesn't explain how to exploit the problem, or mention another problem that isn't public.
1. Check the ranges, above all the versions marked `INFERRED`. If the first affected version wasn't found, a line under `Affected versions` says so, and the range takes in every earlier version. If a range starts at `0` or has only an end, and doesn't have that line, the agent found the problem in the project's first release.
1. On GitHub, replace the advisory's title and its whole description with the draft's. The description still has the reporter's own text, which can include a working exploit, and it becomes public when you publish. To copy without the `|` at the start of each line, print only the draft with [`jq`](https://jqlang.org/):

    ```shell
    chainctl reports show GHSA-2222-3333-4444 -o json | jq -r .advisory_text
    ```

1. Fill in the other fields. If the draft has more than one block with an ecosystem and a package name, add a separate affected product on GitHub for each. Don't combine their ranges. Leave out the indented lines, and text in parentheses such as `(none that we know of)`: they're instructions for you.
1. If no release had the fix when the draft was written, wait until one does before you publish. Then change both the affected and the patched versions, as the draft shows, with your release's version in place of `FIXED`. If you change only the patched versions, the fixed release still counts as affected. Also update the description if it says that there's no fixed release.

As soon as you save the advisory on GitHub, the reporter and everyone else with access to it can read the text. The draft is deleted [with the report](/chainguard/guardener/security-report-triage/overview/#how-long-its-kept).

If a report has no draft, refer to [There's no advisory draft](/chainguard/guardener/security-report-triage/troubleshooting/#no-advisory-draft).

## If you don't agree {#if-you-dont-agree}

There's no command to reject a result, because nothing happens until you approve it. You also can't ask for a second check of the same report. Depending on what you want instead, do one of the following:

- **Reply in your own words:** Approve with `--reply`. This also works for a duplicate that you don't think is one.
- **Reply, but fix it yourself:** Approve with `--reply-only`.
- **Treat a `real` report as a bug:** [Answer it](#answer-a-question) with `--bug`.
- **Handle it yourself:** [Close the report](#close-a-report), and answer the reporter on GitHub.

## Close a report {#close-a-report}

If a report doesn't need a check, or you want to take over from here, end Chainguard's work on it:

```shell
chainctl reports close GHSA-2222-3333-4444
```

This closes the report for all of the repository's administrators. It sends nothing, and the advisory stays open on GitHub. If the check hasn't ended, it's stopped, and what it stored is erased. Otherwise, you can still read the result until the date that the command prints, which is 30 days later.

To go on with the report before then, reopen it. Its advisory must be open on GitHub:

```shell
chainctl reports reopen GHSA-2222-3333-4444
```

If the report was closed because its advisory was closed, reopening the advisory on GitHub isn't enough: run this command too. The report is as it was before. If its check hadn't ended when you closed it, it's checked from the start, and that counts toward the [daily limits](/chainguard/guardener/security-report-triage/overview/#limits).

## Delete a report {#delete-a-report}

To delete Chainguard's copy of a report, with its reply and fix, for all of the repository's administrators:

```shell
chainctl reports delete GHSA-2222-3333-4444 --shared
```

Enter `y` to confirm. You can't undo this, and the report isn't checked again. The advisory on GitHub, and anything you posted there, stay as they are. If you don't delete a report, Chainguard [deletes it later](/chainguard/guardener/security-report-triage/overview/#how-long-its-kept).

## Turn off checks {#turn-off-checks}

To stop checking new reports in a repository:

```shell
chainctl reports settings tinyzip/tinyzip --check-reports=false
```

Reports that Chainguard already has aren't affected: their checks go on, and you can still read and approve the results. To stop one of them, [close it](#close-a-report).

If you also want to remove the App from the repository, turn off checks and [delete the reports](#delete-a-report) first. Otherwise, you can't read the results anymore, and checks are on again if you install the App later.
