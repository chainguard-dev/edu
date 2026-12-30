---
title: "chainctl reports command reference"
linktitle: "chainctl reports reference"
description: "Reference for the chainctl reports commands that turn on checks of private security reports, show what the checks found, and post the replies and fixes that you approve."
type: "article"
date: 2026-12-26T00:00:00+00:00
lastmod: 2026-12-30T13:58:55+00:00
draft: false
tags: ["chainctl", "GitHub", "Security", "Reference"]
images: []
menu:
  docs:
    parent: "guardener-security-report-triage"
    identifier: "chainctl reports reference"
weight: 20
toc: true
---

The `chainctl reports` commands turn on checks of a GitHub repository's private security reports, show what the checks found, and post the replies and fixes that you approve. This page lists each command's arguments, flags, and output. For a walkthrough, refer to [Manage security reports with chainctl](/chainguard/guardener/security-report-triage/manage-reports/).

{{< note >}}These commands need `chainctl` 0.2.435 or later. They don't appear in the output of `chainctl --help`. To read their help, run `chainctl reports --help`, or add `--help` to any command on this page.{{< /note >}}

## Commands {#commands}

| Command | What it does |
| ------- | ------------ |
| [`chainctl reports settings`](#chainctl-reports-settings) | Shows or changes whether a repository's new reports are checked. |
| [`chainctl reports list`](#chainctl-reports-list) | Lists a repository's reports, with those that need you first. |
| [`chainctl reports show`](#chainctl-reports-show) | Shows what a check found, the exact reply and fix to approve, and what to do next. |
| [`chainctl reports patch`](#chainctl-reports-patch) | Prints a report's fix as a patch, to try in your checkout. |
| [`chainctl reports answer`](#chainctl-reports-answer) | Says whether a report is a vulnerability or a bug. |
| [`chainctl reports approve`](#chainctl-reports-approve) | Approves a reply and fix, and posts them to GitHub as you. |
| [`chainctl reports close`](#chainctl-reports-close) | Ends Chainguard's work on a report, without sending anything. |
| [`chainctl reports reopen`](#chainctl-reports-reopen) | Goes on with a report that was closed. |
| [`chainctl reports delete`](#chainctl-reports-delete) | Deletes Chainguard's copy of a report. |
| [`chainctl reports submit`](#chainctl-reports-submit) | Sends reports to Chainguard without the App. By invitation only. |

## Common arguments {#common-arguments}

- **`[[OWNER]]/[[REPO]]`** is a public GitHub repository, such as `tinyzip/tinyzip`.
- **`[[REPORT]]`** is the report's GitHub Security Advisory (GHSA) ID, such as `GHSA-2222-3333-4444`, or the URL of its advisory on GitHub. The help of the `show` and `patch` commands calls it `CASE`.
- **`[[DIGEST]]`** identifies the exact result that you read. The `chainctl reports show` command prints it. If the report or the draft changes, so does the digest, and commands refuse the old one.

## Sign-in and GitHub access {#sign-in-and-github-access}

Every command needs you to be signed in to Chainguard through GitHub, as an administrator of the repository. If you aren't signed in, `chainctl` starts the sign-in when it runs in a terminal. If you normally sign in another way, such as through your company, `chainctl` keeps the GitHub sign-in separate and uses it only for reports. If you're new to Chainguard, run `chainctl reports settings` first, because it also registers your GitHub account.

The `approve` command also needs a GitHub token. It uses the `GITHUB_TOKEN` environment variable, or the GitHub CLI's token if that isn't set. The token must belong to the GitHub account that you signed in to Chainguard with, and it's never sent to Chainguard. The other commands for reports that the App reads don't use it.

## Output {#output}

The commands print text by default. For JSON, add `-o json`, which is short for `--output json`. The only other format is `table`, which gives the same text as the default.

In a report's text, characters that a terminal would hide or act on are printed as their code points, such as `<U+001B>`, so that nothing in a reply or patch is hidden from you. The one exception is [`chainctl reports patch`](#chainctl-reports-patch), which leaves the patch as it is unless it prints to a terminal.

## chainctl reports settings {#chainctl-reports-settings}

Shows or changes whether a repository's new private reports are checked.

```
chainctl reports settings [[OWNER]]/[[REPO]] [--check-reports[=false]] [--write-fixes[=false]]
```

| Flag | Description |
| ---- | ----------- |
| `--check-reports` | Checks each new private report. Off by default. To turn it off again, use `--check-reports=false`. |
| `--write-fixes` | Writes a fix for each report that turns out to be a real vulnerability. On by default. To turn it off, use `--write-fixes=false`. |

With neither flag, the command changes nothing and shows the settings. Turning on checks doesn't check the reports that you already have. Turning them off doesn't stop the check of a report that Chainguard already has.

If the App isn't installed on the repository, lacks permission to read its security advisories, or you aren't an administrator, the command says so and prints where to install the App.

With `-o json`, the command prints an object with the following fields:

| Field | Description |
| ----- | ----------- |
| `repo` | The repository, as `owner/name`. |
| `check_reports`, `write_fixes` | The two settings. |
| `run_ci` | Not used yet. |
| `app_ready` | `true` if the App can read the repository's reports and you're an administrator. If it's `false`, the other settings in the output don't say anything. |
| `install_url` | Where to install the App or accept its permissions, if `app_ready` is `false`. |
| `has_security_policy` | `true` if the repository has a `SECURITY.md`. |

## chainctl reports list {#chainctl-reports-list}

Lists a repository's reports. You can also type `chainctl reports ls`.

```
chainctl reports list [[OWNER]]/[[REPO]] [--state STATE,...]
```

| Flag | Description |
| ---- | ----------- |
| `--state STATE,...` | Lists only the reports in these [states](#states), separated by commas. |

The repository is required. The list has only the reports that Chainguard checks or checked, not every private report in the repository.

Reports with a next step for you come first, then those that need nothing from you now, and then closed reports. After the table, the command prints how to show the first one. The table has the following columns:

| Column | Description |
| ------ | ----------- |
| `REPORT` | The report's GHSA ID. |
| `STATE` | Where the report is. Refer to [States](#states). |
| `NEXT` | What's left for you to do. Refer to [Next steps for a report](#next). |
| `VERDICT` | What the check found. Refer to [Verdicts](/chainguard/guardener/security-report-triage/overview/#verdicts). |
| `SEVERITY` | The severity that the check gave it, not the reporter's. |
| `AGE` | How long ago it was reported. |
| `TITLE` | The reporter's title, cut to 60 characters. |

With `-o json`, the command prints an object with a `reports` list. Each entry is a [report object](#json-output) without `report`, `draft`, `advisory_text`, and `private.decision`. To get those, use `chainctl reports show`.

## chainctl reports show {#chainctl-reports-show}

Shows the verdict, what the check found, the exact reply and pull request to approve, and the command to run next. You can also type `describe`, `desc`, or `get` instead of `show`.

```
chainctl reports show [[REPORT]] [--full]
```

| Flag | Description |
| ---- | ----------- |
| `--full` | Also shows the evidence, the reporter's own text, a patch of any length, the reply for each answer to a question, and the [advisory draft](/chainguard/guardener/security-report-triage/manage-reports/#copy-the-advisory-draft). Without it, a patch longer than 60 lines is left out. |

With `-o json`, the command prints one [report object](#json-output), which always has everything.

## chainctl reports patch {#chainctl-reports-patch}

Prints a report's fix as a patch, and nothing else, so that you can try it before you approve it.

```
chainctl reports patch [[REPORT]]
```

For example, to apply the fix in your checkout:

```shell
chainctl reports patch GHSA-2222-3333-4444 | git apply
```

To keep it in a file instead:

```shell
chainctl reports patch GHSA-2222-3333-4444 > fix.patch
```

The commit that the fix is for goes to standard error, so it isn't part of the patch. If the patch doesn't apply, check out that commit first. The output is the same with `-o json`. If the report has no fix, or none yet, the command fails and says so.

## chainctl reports answer {#chainctl-reports-answer}

Says whether a report is a vulnerability or a bug. Use it when a report's state is `question`, or to treat a report whose verdict is `real` as a bug.

```
chainctl reports answer [[REPORT]] --digest [[DIGEST]] (--vulnerability | --bug) [--reason TEXT]
```

| Flag | Description |
| ---- | ----------- |
| `--digest DIGEST` | Required. The digest from `chainctl reports show`. |
| `--vulnerability` | It's a vulnerability. If your default branch is affected and fixes are on, Chainguard tries to write one. |
| `--bug` | It's a bug. The reply is ready immediately, and there's no fix. |
| `--reason TEXT` | Why, in up to 2,000 characters. It's stored with the report and never posted. |

Pass either `--vulnerability` or `--bug`. The answer counts for all of the repository's administrators, and any of them can change it until the report is approved. The command posts nothing.

With `-o json`, the command prints the updated [report object](#json-output).

## chainctl reports approve {#chainctl-reports-approve}

Approves a report's reply and fix, and posts them to GitHub from your computer, as you.

```
chainctl reports approve [[REPORT]] --digest [[DIGEST]] [--reply FILE] [--pr-title TITLE] [--pr-body FILE] [--close] [--reply-only]
```

| Flag | Description |
| ---- | ----------- |
| `--digest DIGEST` | Required. The digest from `chainctl reports show`. |
| `--reply FILE` | Posts this file's text as the reply instead, up to 65,000 characters. |
| `--pr-title TITLE` | Uses this title for the pull request instead, up to 200 characters. |
| `--pr-body FILE` | Uses this file's text as the pull request's description instead, up to 65,000 characters. |
| `--close` | Also closes the advisory on GitHub, where you can reopen it. |
| `--reply-only` | Leaves out the pull request. You don't need it when there's no fix. You can't combine it with `--pr-title` or `--pr-body`. |

The command posts the pull request first, then the reply, and then closes the advisory if you passed `--close`. It never merges or publishes anything.

The fix goes on a branch named `fix-` followed by the GHSA ID in lowercase, in the advisory's private fork. If the fork already has another open pull request, the command doesn't add one or change the one that's there. It prints the command that posts only the reply.

An approval can't change, with one exception: until something is posted, you can repeat the command with `--reply-only` to leave out the pull request. If posting stops partway, repeat the command with the same flags. It posts only what's missing.

An approval counts for all of the repository's administrators. If the person who approved a report can't finish posting it, another administrator can run the same command about five minutes later. What's still missing is then posted as that administrator.

With `-o json`, the command prints an object with the report's `id`, `state`, `approved_by`, and `posted`.

## chainctl reports close {#chainctl-reports-close}

Ends Chainguard's work on a report for all of the repository's administrators.

```
chainctl reports close [[REPORT]]
```

The command sends nothing, and changes nothing on GitHub. A check that hasn't ended is stopped, and what it stored is erased. You can read the report until the date that the command prints, and then it's deleted.

To post the reply and close the advisory on GitHub instead, use [`chainctl reports approve`](#chainctl-reports-approve) with `--close`.

With `-o json`, the command prints the updated [report object](#json-output).

## chainctl reports reopen {#chainctl-reports-reopen}

Goes on with a report that was closed.

```
chainctl reports reopen [[REPORT]]
```

The advisory must be open on GitHub. If you reopen an advisory there, its report stays closed until you also run this command. The report is as it was before, and is checked again from the start if its check hadn't ended.

With `-o json`, the command prints the updated [report object](#json-output).

## chainctl reports delete {#chainctl-reports-delete}

Deletes Chainguard's copy of a report, with its reply and fix. You can also type `chainctl reports rm`.

```
chainctl reports delete [[REPORT]] [--shared] [--yes]
```

| Flag | Description |
| ---- | ----------- |
| `--shared` | Deletes a report that the App read, for all of the repository's administrators. Without it, the command deletes only a report that you [submitted](#chainctl-reports-submit). |
| `--yes` | Deletes without asking. Without it, the command needs a terminal. |

The command changes nothing on GitHub.

## chainctl reports submit {#chainctl-reports-submit}

Sends a repository's open security advisories to Chainguard to be checked, without the App.

{{< note >}}This command works only by invitation, and invitations aren't open now. Without one, it says that your GitHub account isn't invited, and nothing is stored. To have new reports checked, [use the App](/chainguard/guardener/security-report-triage/quickstart/).{{< /note >}}

```
chainctl reports submit [[OWNER]]/[[REPO]] [[[REPORT]]...] [--threat-model FILE] [--recheck] [--yes]
```

Reports that you submit differ from those that the App reads: only you can see them, you can ask for another check with `--recheck`, they get no advisory draft, and they're deleted 90 days after you first sent them, or sooner. To read what the command sends and what its flags do, run `chainctl reports submit --help`.

## States {#states}

| State | Meaning |
| ----- | ------- |
| `checking` | The report is waiting to be checked, is being checked, or its fix is being written. |
| `question` | The check ended with a question. [Answer it](#chainctl-reports-answer) first. |
| `ready` | The check ended. There's a reply, and maybe a fix, for you to approve. If the check left no reply, the `NEXT` column says `take over`. |
| `approved` | An administrator approved it, but not all of it is recorded as posted. Repeat the `approve` command to finish. |
| `posted` | Everything that was approved is on GitHub, and the advisory is still open. |
| `closed` | The advisory was closed or published on GitHub, or an administrator [closed the report](#chainctl-reports-close). |

The command also accepts the state `revising`, which isn't used yet.

## Next steps for a report {#next}

The `NEXT` column and the `next` JSON field say what's left for you to do. In the table, words are separated by spaces instead of underscores.

| Value | What to do |
| ----- | ---------- |
| `answer` | [Answer the check's question](#chainctl-reports-answer). |
| `approve` | Read the result and approve it. |
| `take over` | The check ended without a reply. Answer the reporter on GitHub yourself, and then [close the report](#chainctl-reports-close). Appears only in the table. |
| `finish_posting` | Repeat the `approve` command with the same flags. |
| `merge_and_publish` | Merge the pull request on the advisory, then publish the advisory. |
| `close_or_publish` | Close the advisory, or publish it. |

If the value is empty in the table, there's nothing for you to do now. In JSON, `next` is also empty when `state` is `ready` but the check left no reply to approve.

## JSON output {#json-output}

A report object can have the following fields. Fields without a value are usually left out.

| Field | Description |
| ----- | ----------- |
| `id` | The report's GHSA ID. |
| `repo` | The repository, as `owner/name`. |
| `state`, `next`, `verdict` | Refer to [States](#states), [Next steps for a report](#next), and [Verdicts](/chainguard/guardener/security-report-triage/overview/#verdicts). |
| `source` | Where the report came from: its `type`, which is `github_advisory`, its `id`, and its `url`. |
| `title`, `report` | The reporter's title and text. Don't trust them. |
| `reporter` | The `id` and `login` of the GitHub user who reported it. |
| `reported_at`, `updated_at` | When it was reported, and when it last changed. |
| `severity` | `critical`, `high`, `medium`, or `low`. If `verdict` is `your_call`, it's empty unless the answer was `--vulnerability`. |
| `shared` | `true` if the App read the report, so that all administrators share it. |
| `private` | What's never posted. Refer to the next table. |
| `draft` | What you'd post: the `reply`, and a `pr` with a `title`, `body`, `base_commit`, and `patch`. The `pr` is `null` if there's no fix. If the patch isn't UTF-8 text, its exact bytes are in `patch_base64`. |
| `advisory_text` | A [draft of the advisory's public entry](/chainguard/guardener/security-report-triage/manage-reports/#copy-the-advisory-draft), as text. It also says how the versions are known, which isn't meant to be published. |
| `digest` | The value to pass to `--digest`. |
| `approved_by` | The `id` and `login` of who approved it. |
| `posted` | What was posted: `reply_url`, `pr_url`, and `closed`. |
| `delete_at` | When Chainguard deletes a closed report. |

The `private` object can have the following fields:

| Field | Description |
| ----- | ----------- |
| `summary` | What the check found, in one or two sentences. |
| `evidence` | What was tested and what happened. |
| `notes` | Why there's no fix, why the check hasn't started, whether there's an advisory draft, and what to look at before you approve or publish. |
| `other_findings` | Other problems that the agents noticed. |
| `related` | The repository's other advisories and pull requests that have to do with this one. Each has a `kind` of `duplicate` or `related`, a `url`, `title`, and `state`, and sometimes a `fix_url`. It's `null` if there's no answer, and empty if nothing was found. |
| `report_changed` | `true` if the report's text changed after it was checked. It doesn't say who changed it. An administrator who copies the advisory draft to GitHub also changes the report. |
| `decision` | The question and the answer. It's left out if the check asked nothing and nobody answered. Refer to the next table. |

The `decision` object can have the following fields. If someone called a `real` report a bug, it has only `answer`.

| Field | Description |
| ----- | ----------- |
| `question` | What you have to decide. |
| `case_vulnerability`, `case_bug` | The best case for each answer. |
| `recommendation` | The recommended answer: `vulnerability` or `bug`. |
| `severity`, `severity_why` | The severity if it's a vulnerability, and the reason for it. |
| `reply_vulnerability`, `reply_bug` | The reply for each answer. |
| `answer` | The answer: its `choice`, which is `vulnerability` or `bug`, its `reason`, the GitHub ID of who answered in `by`, and the time in `at`. |

An answer doesn't change `verdict`, which stays what the check found.

## Next steps

- [Manage security reports with chainctl](/chainguard/guardener/security-report-triage/manage-reports/)
- [Troubleshoot Security Report Triage](/chainguard/guardener/security-report-triage/troubleshooting/)
