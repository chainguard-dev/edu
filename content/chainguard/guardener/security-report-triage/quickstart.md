---
title: "Quickstart: Have new security reports checked"
linktitle: "Quickstart"
description: "Install the Chainguard App, turn on checks for a public repository, and go from a new private security report to an approved reply and a private fix."
type: "article"
date: 2026-12-26T00:00:00+00:00
lastmod: 2026-12-30T19:09:38+00:00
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

Security Report Triage, also known as the Slop Shield, checks the private security reports that people send to your open source project. This quickstart turns it on for one repository and takes the first new report to an approved reply. The setup is two steps. After that, you wait for someone to send a report.

The examples use an invented project, `tinyzip/tinyzip`, and an invented report, `GHSA-2222-3333-4444`. Replace them with your own.

## Prerequisites {#prerequisites}

- **A public GitHub repository that you administer.** You need the admin role on the repository. Only administrators can turn on checks and read results. If the repository belongs to an organization, an organization owner has to install the App.
- **Private vulnerability reporting, turned on** for the repository, so that people can send you reports. Refer to [GitHub's documentation](https://docs.github.com/en/code-security/security-advisories/working-with-repository-security-advisories/configuring-private-vulnerability-reporting-for-a-repository).
- **[`chainctl`](/platform/chainctl-usage/how-to-install-chainctl/) 0.2.435 or later.** If you already have it, [check your version and update it](/platform/chainctl-usage/chainctl-version-update/).
- **[`git`](https://git-scm.com/) and the [GitHub CLI](https://cli.github.com/)**, to post what you approve.

You don't need a Chainguard organization.

## Step 1: Install the Chainguard App {#install-the-app}

1. Go to the [Chainguard App page](https://github.com/apps/chainguard) and select **Install**. If the App is already on your account or organization, select **Configure**. To install it on an organization, you have to be an organization owner. If you aren't, ask an owner to do this step.
1. Choose the account or organization that owns the repository, and give the App access to the repository.
1. Review the permissions and accept them. For this feature, the App only reads the repository's contents, pull requests, and security advisories. GitHub also asks you to allow the App to write, because other Guardener features need that. Refer to [Permissions Guardener requests](/chainguard/guardener/github/getting-started/#permissions-guardener-requests). If you installed the App before it asked for access to advisories, an owner has to accept that new permission.

Installing the App doesn't turn on any checks.

## Step 2: Turn on checks {#turn-on-checks}

> **Warning**: Turning on checks shares private text with the providers of the AI models. They receive each new report. To look for duplicates, they also receive the text of the repository's other open private reports, draft and published advisories, and open pull requests, including ones from before you turned on checks. They may keep and review what they receive under their own terms. For details, read [Data and privacy](/chainguard/guardener/security-report-triage/overview/#data-and-privacy) first.

Security Report Triage is subject to the [Guardener terms](https://www.chainguard.dev/legal/guardener-terms) and the [Code Analysis Terms](https://www.chainguard.dev/legal/code-analysis-terms). Read them before you turn on checks. Also [tell the people who report to you](/chainguard/guardener/security-report-triage/overview/#tell-reporters) that Chainguard and the providers receive their reports.

To turn on checks, run the following command:

```shell
chainctl reports settings tinyzip/tinyzip --check-reports
```

If your browser opens, sign in to Chainguard with the GitHub account that administers the repository. If you're new to Chainguard, this also registers your account. The output shows that checks are on:

```
tinyzip/tinyzip
  Check new private reports: on
  Write fixes: on

To see its reports:
  chainctl reports list tinyzip/tinyzip
```

If the output says that Chainguard can't read the repository's private reports, refer to [We can't read the private reports](/chainguard/guardener/security-report-triage/troubleshooting/#app-not-ready).

From now on, Chainguard checks each new private report that someone sends to the repository. It doesn't check the reports that you already have.

## Step 3: Look for a result {#look-for-a-result}

When a report arrives, its check starts by itself. A check can take up to six hours, and writing a fix takes longer. You aren't notified when a result is ready, so list the repository's reports to see where they are:

```shell
chainctl reports list tinyzip/tinyzip
```

When the check is done, the `STATE` column says `ready` or `question`. The sample output from here on is for a real vulnerability with a fix, so yours might look different:

```
       REPORT        | STATE |  NEXT   | VERDICT | SEVERITY | AGE |              TITLE
---------------------|-------|---------|---------|----------|-----|---------------------------------
 GHSA-2222-3333-4444 | ready | approve | real    | high     | 9h  | Path traversal through symlinks

To read the first one:
  chainctl reports show GHSA-2222-3333-4444
```

## Step 4: Read the result {#read-the-result}

```shell
chainctl reports show GHSA-2222-3333-4444
```

The output has the verdict, a part that only the repository's administrators see, the exact reply, the fix if there is one, and the command to run next. This sample is shortened:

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

AI models wrote the reply and the fix. Read both before you continue. The complete output is in [Read a result](/chainguard/guardener/security-report-triage/manage-reports/#read-a-result).

If the output ends with a question instead, the behavior is real, but your project doesn't say whether it counts as a vulnerability. Run one of the two `answer` commands that the output gives you, and then show the report again. Refer to [Answer a question](/chainguard/guardener/security-report-triage/manage-reports/#answer-a-question).

If the output has neither an `approve` nor an `answer` command, refer to [A check left nothing to approve](/chainguard/guardener/security-report-triage/troubleshooting/#nothing-to-approve).

## Step 5: Approve and post {#approve-and-post}

Posting uses your own GitHub access, so sign in to the GitHub CLI if you haven't. Use the same GitHub account that you signed in to Chainguard with:

```shell
gh auth login
```

If you agree with the reply and the fix, copy the `approve` command from the end of your own output, with its digest:

```shell
chainctl reports approve GHSA-2222-3333-4444 --digest [[DIGEST]]
```

`chainctl` posts the reply, and the fix if there is one, to GitHub from your computer, as you. The fix goes to a pull request in the advisory's temporary private fork. In your output, links replace the `[[LINK]]` placeholders:

```
Approved. Posting as ana.
Posted:
  Private pull request: [[LINK]]
  Reply: [[LINK]]

Last step: https://github.com/tinyzip/tinyzip/security/advisories/GHSA-2222-3333-4444
Press "Merge pull request" there, then publish.
```

## Step 6: Merge and publish {#merge-and-publish}

The reporter can now see your reply and the fix, but neither is public. Finish on the advisory's page on GitHub:

1. Select **Accept and open as draft**. You can't publish a report that's still in triage.
1. Review the pull request in the private fork, and make sure that the fork has no other open pull request or commit. GitHub merges all of the fork's open pull requests together.
1. When you're ready to ship, merge. This makes the change public in your repository.
1. When a release has the fix, fill in the advisory and publish it. The result usually has [a draft that you can copy](/chainguard/guardener/security-report-triage/manage-reports/#copy-the-advisory-draft), with the affected versions. Check it first. Then enter the version that has the fix in two places: as the patched version, and as the end of the affected range.

For more detail, refer to [Finish on GitHub](/chainguard/guardener/security-report-triage/manage-reports/#finish-on-github).

If a report isn't a vulnerability, there's nothing to merge or publish. For the verdicts `not_real` and `already_fixed`, and for reports that you call a bug, the suggested `approve` command has `--close`, which also closes the advisory. For the other verdicts, the advisory stays open.

## Next steps

- [Overview of Security Report Triage](/chainguard/guardener/security-report-triage/overview/): what a check does, what each verdict means, and how your data is handled.
- [Manage security reports with chainctl](/chainguard/guardener/security-report-triage/manage-reports/): change the reply, leave out the fix, close a report, or turn off checks.
