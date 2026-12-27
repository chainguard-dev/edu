---
title: "chainctl reports command reference"
linktitle: "chainctl reports reference"
description: "Reference for the chainctl reports commands that send private security reports to Chainguard, show what the checks found, and post the replies and fixes that you approve."
type: "article"
date: 2026-12-26T00:00:00+00:00
lastmod: 2026-12-27T04:20:12+00:00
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

The `chainctl reports` commands send your GitHub repository's private security reports to Chainguard, show what the checks found, and post the replies and fixes that you approve. This page lists each command's arguments, flags, and output. For a walkthrough, refer to [Check a security report with chainctl](/chainguard/guardener/security-report-triage/check-a-report/). You don't need these commands if you [invite Chainguard](/chainguard/guardener/security-report-triage/invite-chainguard/) to an advisory.

{{< note >}}Security Report Triage is available by invitation. The `chainctl reports` commands don't appear in the output of `chainctl --help`. To read their help, run `chainctl reports --help`, or add `--help` to any command on this page.{{< /note >}}

## Commands {#commands}

| Command | What it does |
| ------- | ------------ |
| [`chainctl reports submit`](#chainctl-reports-submit) | Sends reports to Chainguard to be checked. |
| [`chainctl reports list`](#chainctl-reports-list) | Lists the reports that you sent for a repository, with those that need you first. |
| [`chainctl reports show`](#chainctl-reports-show) | Shows what a check found, the exact reply and fix to approve, and what to do next. |
| [`chainctl reports patch`](#chainctl-reports-patch) | Prints a report's fix as a patch, to try in your checkout. |
| [`chainctl reports answer`](#chainctl-reports-answer) | Says whether a report is a vulnerability or a bug. |
| [`chainctl reports approve`](#chainctl-reports-approve) | Approves a reply and fix, and posts them to GitHub as you. |
| [`chainctl reports delete`](#chainctl-reports-delete) | Deletes Chainguard's copy of a report. |

## Common arguments {#common-arguments}

- **`[[OWNER]]/[[REPO]]`** is a public GitHub repository, such as `tinyzip/tinyzip`.
- **`[[REPORT]]`** is the report's GitHub Security Advisory (GHSA) ID, such as `GHSA-2222-3333-4444`, or the URL of its advisory on GitHub. The help of the `show` and `patch` commands calls it `CASE`.
- **`[[DIGEST]]`** identifies the exact result that you read. The `chainctl reports show` command prints it. If the report or the draft changes, so does the digest, and commands refuse the old one.

## Sign-in and GitHub access {#sign-in-and-github-access}

Every command needs you to be signed in to Chainguard through GitHub. If you aren't, `chainctl` starts the sign-in when it runs in a terminal. If you normally sign in another way, such as through your company, `chainctl` keeps the GitHub sign-in separate and uses it only for reports.

The `submit` and `approve` commands also need a GitHub token. They use the `GITHUB_TOKEN` environment variable, or the GitHub CLI's token if that isn't set. The token must belong to the GitHub account that you signed in to Chainguard with, and it's never sent to Chainguard.

## Output {#output}

The commands print text by default. For JSON, add `-o json`, which is short for `--output json`. The only other format is `table`, which gives the same text as the default.

In a report's text, characters that a terminal would hide or act on are printed as their code points, such as `<U+001B>`, so that nothing in a reply or patch is hidden from you. The one exception is [`chainctl reports patch`](#chainctl-reports-patch), which leaves the patch as it is unless it prints to a terminal.

## chainctl reports submit {#chainctl-reports-submit}

Sends a repository's open security advisories to Chainguard to be checked.

```
chainctl reports submit [[OWNER]]/[[REPO]] [[[REPORT]]...] [--threat-model FILE] [--recheck] [--yes]
```

If you name no reports, the command sends every advisory that's in triage or draft. If you name one that's closed or published, it sends nothing.

| Flag | Description |
| ---- | ----------- |
| `--recheck` | Checks reports again that were already checked. Without it, a report that you send again has its text updated and isn't checked again. You can't recheck a report that you approved. |
| `--threat-model FILE` | Also sends this file, which says what your project does and doesn't defend against. It fills in what the repository's own documents leave open. A later `submit` without this flag keeps the file that you sent before. |
| `--yes` | Sends without asking. By using it, you agree to what the command's help says is sent. |

The command shows the reports and asks for confirmation before it sends anything. Without `--yes`, it needs a terminal. If it stops partway through several reports, it prints the command that sends the rest.

If you're new to Chainguard, the command registers your GitHub account. It doesn't create an organization.

For example, to send one report from a script:

```shell
chainctl reports submit tinyzip/tinyzip GHSA-2222-3333-4444 --yes
```

With `-o json`, the command prints an object with a `reports` list, which has a [report object](#json-output) for each report that it sent.

## chainctl reports list {#chainctl-reports-list}

Lists the reports that you sent for a repository. You can also type `chainctl reports ls`.

```
chainctl reports list [[OWNER]]/[[REPO]] [--state STATE,...]
```

| Flag | Description |
| ---- | ----------- |
| `--state STATE,...` | Lists only the reports in these [states](#states), separated by commas. |

The repository is required. Without one, the command fails with `say which repository's reports to list`. The command lists only the reports that you sent, not those that other maintainers sent.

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

With `-o json`, the command prints an object with a `reports` list. Each entry is a [report object](#json-output) without `report`, `draft`, and the contents of `private`. To get those, use `chainctl reports show`.

## chainctl reports show {#chainctl-reports-show}

Shows the verdict, what the check found, the exact reply and pull request to approve, and the command to run next. You can also type `describe`, `desc`, or `get` instead of `show`.

```
chainctl reports show [[REPORT]] [--full]
```

| Flag | Description |
| ---- | ----------- |
| `--full` | Also shows the evidence, the reporter's own text, a patch of any length, and the reply for each answer to a question. Without it, a patch longer than 60 lines is left out. |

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

The commit that the fix is for goes to standard error, so it isn't part of the patch. If the patch doesn't apply, check out that commit first. The output is the same with `-o json`. If the report has no fix, or none yet, the command fails and says so. If `chainctl` doesn't know the command, [update it](/platform/chainctl-usage/chainctl-version-update/).

## chainctl reports answer {#chainctl-reports-answer}

Says whether a report is a vulnerability or a bug. Use it when a report's state is `question`, or to treat a report whose verdict is `real` as a bug.

```
chainctl reports answer [[REPORT]] --digest [[DIGEST]] (--vulnerability | --bug) [--reason TEXT]
```

| Flag | Description |
| ---- | ----------- |
| `--digest DIGEST` | Required. The digest from `chainctl reports show`. |
| `--vulnerability` | It's a vulnerability. If your default branch is affected, this starts writing a fix. |
| `--bug` | It's a bug. The reply is ready immediately, and there's no fix. |
| `--reason TEXT` | Why, in up to 2,000 characters. It's stored with the report and never posted. |

Pass either `--vulnerability` or `--bug`. You can change your answer until you approve the report. The command posts nothing.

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

With `-o json`, the command prints an object with the report's `id`, `state`, `approved_by`, and `posted`.

## chainctl reports delete {#chainctl-reports-delete}

Deletes Chainguard's copy of a report, with its reply and fix. You can also type `chainctl reports rm`.

```
chainctl reports delete [[REPORT]] [--yes]
```

| Flag | Description |
| ---- | ----------- |
| `--yes` | Deletes without asking. Without it, the command needs a terminal. |

The command changes nothing on GitHub.

## States {#states}

| State | Meaning |
| ----- | ------- |
| `checking` | The report is waiting to be checked, is being checked, or its fix is being written. |
| `question` | The check ended with a question. [Answer it](#chainctl-reports-answer) first. |
| `ready` | The check ended. There's a reply, and maybe a fix, for you to approve. If the check left no reply, [ask for another check](/chainguard/guardener/security-report-triage/check-a-report/#check-again). |
| `approved` | You approved it, but not all of it is recorded as posted. Repeat the `approve` command to finish. |
| `posted` | Everything that you approved is on GitHub. A report stays in this state after its advisory is closed or published, until `chainctl` reads the advisory again. |
| `closed` | The advisory was closed or published on GitHub when `chainctl` last read it. |

`chainctl` reads a closed or published advisory only when you run `chainctl reports approve`, because `chainctl reports submit` refuses it. To update the state of a report that you already approved, repeat its `approve` command with the same flags. Nothing is posted twice.

## Next steps for a report {#next}

The `NEXT` column and the `next` JSON field say what's left for you to do. In the table, words are separated by spaces instead of underscores.

| Value | What to do |
| ----- | ---------- |
| `answer` | Answer the check's question. Appears only in the table. |
| `recheck` | [Ask for another check](/chainguard/guardener/security-report-triage/check-a-report/#check-again), because this one couldn't start or ended without a reply. Appears only in the table. |
| `approve` | Read the result and approve it. |
| `finish_posting` | Repeat the `approve` command with the same flags. |
| `merge_and_publish` | Merge the pull request on the advisory, then publish the advisory. The value stays after you do, as described in [States](#states). |
| `close_or_publish` | Close the advisory, or publish it. The value stays after you do, as described in [States](#states). |

If the value is empty in the table, there's nothing for you to do now. In JSON, `next` is also empty in two cases that do need you: when `state` is `question`, and when `state` is `ready` but the check left no reply to approve. For the first, [answer the question](#chainctl-reports-answer). For the second, ask for another check.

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
| `severity` | `critical`, `high`, `medium`, or `low`. If `verdict` is `your_call`, it's empty unless you answered `--vulnerability`. |
| `private` | What's never posted. Refer to the next table. |
| `draft` | What you'd post: the `reply`, and a `pr` with a `title`, `body`, `base_commit`, and `patch`. The `pr` is `null` if there's no fix. If the patch isn't UTF-8 text, its exact bytes are in `patch_base64`. |
| `digest` | The value to pass to `--digest`. |
| `approved_by` | The `id` and `login` of who approved it. |
| `posted` | What was posted: `reply_url`, `pr_url`, and `closed`. |

The `private` object can have the following fields:

| Field | Description |
| ----- | ----------- |
| `summary` | What the check found, in one or two sentences. |
| `evidence` | What was tested and what happened. |
| `notes` | Details about the check, the fix, and anything that couldn't be done. |
| `other_findings` | Other problems that the agents noticed. |
| `related` | Your other reports, and the repository's published advisories and pull requests, that have to do with this one. Each has a `kind` of `duplicate` or `related`, a `url`, `title`, and `state`, and sometimes a `fix_url`. It's `null` if there's no answer, and empty if nothing was found. |
| `report_changed` | `true` if the report's text changed after it was checked. |
| `decision` | The question and your answer. It's left out if the check asked nothing and you answered nothing. Refer to the next table. |

The `decision` object can have the following fields. If you called a `real` report a bug, it has only `answer`.

| Field | Description |
| ----- | ----------- |
| `question` | What you have to decide. |
| `case_vulnerability`, `case_bug` | The best case for each answer. |
| `recommendation` | The recommended answer: `vulnerability` or `bug`. |
| `severity`, `severity_why` | The severity if it's a vulnerability, and the reason for it. |
| `reply_vulnerability`, `reply_bug` | The reply for each answer. |
| `answer` | Your answer: its `choice`, which is `vulnerability` or `bug`, its `reason`, the GitHub ID of who answered in `by`, and the time in `at`. |

Your answer doesn't change `verdict`, which stays what the check found.

## Next steps

- [Check a security report with chainctl](/chainguard/guardener/security-report-triage/check-a-report/)
- [Troubleshoot Security Report Triage](/chainguard/guardener/security-report-triage/troubleshooting/)
