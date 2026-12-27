---
title: "Troubleshoot Security Report Triage"
linktitle: "Troubleshooting"
description: "How to fix problems with Security Report Triage: errors from the chainctl reports commands, checks that couldn't finish, and invites that got no answer."
type: "article"
date: 2026-12-26T00:00:00+00:00
lastmod: 2026-12-27T04:20:12+00:00
draft: false
tags: ["chainctl", "GitHub", "Security", "Troubleshooting"]
images: []
menu:
  docs:
    parent: "guardener-security-report-triage"
    identifier: "Security Report Triage Troubleshooting"
weight: 30
toc: true
---

This page describes common problems with [Security Report Triage](/chainguard/guardener/security-report-triage/overview/) and how to fix them. Unless a section says otherwise, it's about the `chainctl reports` commands. Some headings shorten or paraphrase the error message. If you added Chainguard's user to an advisory instead, go to [Invites](#invites).

## Send reports {#send-reports}

### Your GitHub account isn't invited for this repository {#not-invited}

Checks are available by invitation, and an invitation covers particular repositories. Nothing was stored. Make sure that you signed in with the GitHub account that was invited, and that you typed the repository that the invitation covers.

### The repository has no open reports that you can see {#no-open-reports}

`chainctl` found no advisories in triage or draft. Confirm the following:

- The repository has a private report that's still open.
- You're an administrator or security manager of the repository. GitHub hides private reports from everyone else.
- Your GitHub token has the `repo` or `repository_advisories:read` scope.

### GitHub shows you no repository or advisory {#not-on-github}

GitHub returned nothing for the repository or GHSA ID that you typed. Check both for typos, and make sure that your GitHub token belongs to an account that can see the advisory.

### Only reports about public repositories can be sent {#private-repository}

The repository is private. Checks work only for public repositories.

### The advisory is already closed or published {#closed-or-published}

You named an advisory that isn't in triage or draft, so nothing was sent. Leave it out, or reopen it on GitHub if you closed it by mistake.

### The repository has another name on GitHub {#renamed-repository}

The repository was renamed or moved. Send the report again under the repository's current name. If you already sent it under the old name, [delete](/chainguard/guardener/security-report-triage/check-a-report/#delete-a-report) that report first.

### The title or description is empty {#empty-report}

A report needs both a title and a description. Add the missing text to the advisory on GitHub, and then send it again.

### A report is too long to check {#too-long}

The report's title, description, and threat model file together are over the size limit. If you passed `--threat-model`, use a shorter file.

### Too many of your reports are still being checked or fixed {#too-many-checks}

You're at the limit of unfinished checks. Wait for some to finish, or [delete](/chainguard/guardener/security-report-triage/check-a-report/#delete-a-report) one that you don't need, and then send the rest.

### A terminal is needed to confirm {#terminal-needed}

The `submit` and `delete` commands ask before they do anything, and there's nobody to ask in a script. Run the command in a terminal. In a script, read the command's `--help` and pass `--yes`.

## Sign in {#sign-in}

### You're signed in to Chainguard, but not through GitHub {#not-github-login}

Reports belong to a GitHub account, so `chainctl` needs a sign-in through GitHub. Run the command again in a terminal, and it starts one. If the error says that the login came from the `CHAINCTL_AUTH_TOKEN` environment variable, unset the variable first.

### Reports need a sign-in through GitHub {#sign-in-needed}

`chainctl` couldn't start a sign-in, usually because it isn't running in a terminal or because automatic sign-in is turned off in your `chainctl` configuration. Run the command in a terminal. If you usually sign in to Chainguard another way, `chainctl` then keeps the GitHub sign-in separate.

If you can't do that, or if the error tells you to, sign in through GitHub yourself:

```shell
chainctl auth login --social-login github
```

> **Warning**: This command replaces your current Chainguard sign-in. If you usually sign in another way, such as through your company, sign in that way again when you've finished with your reports.

### Your GitHub account isn't registered with Chainguard {#not-registered}

Sending your first report registers your account. Run `chainctl reports submit` before the other commands. If the error gives a URL to sign up, open it, sign up through GitHub, and then run the command again.

### Your GitHub token is missing or isn't accepted {#github-token}

`chainctl` found no GitHub token, or GitHub refused the one it found. Sign in with the GitHub CLI, or set `GITHUB_TOKEN` to a working token:

```shell
gh auth login
```

If `GITHUB_TOKEN` is set, `chainctl` uses it instead of the GitHub CLI's token. Unset it if it has expired.

### Your GitHub token is someone else's {#different-accounts}

Your GitHub token and your Chainguard sign-in belong to different GitHub accounts. Switch the GitHub CLI to the account that you signed in with, or set `GITHUB_TOKEN` to that account's token:

```shell
gh auth switch
```

The `approve` command also needs the account that approved the report. If the error says that the GitHub token isn't an approver's, switch back to that account and run the command again.

## Checks {#checks}

### A report stays in checking {#stays-in-checking}

A check runs for up to six hours, and writing a fix takes longer. Run `chainctl reports show` and read the notes. If they say that the check is over the daily limit, it starts on a later day, counted in UTC.

### A check left nothing to approve {#nothing-to-approve}

The check couldn't start, or it ended without a reply. In both cases, the `NEXT` column of `chainctl reports list` says `recheck`, and `chainctl reports show` tells you to ask for another check.

The notes in `chainctl reports show` say why. Fix the cause if it's in your repository, then [check the report again](/chainguard/guardener/security-report-triage/check-a-report/#check-again).

### The verdict is not_sure {#not-sure}

The check couldn't confirm the report or show that it's wrong. Read the evidence with `chainctl reports show` and `--full`. Common causes are the following:

- **The report is missing details.** The drafted reply asks the reporter for them. When the reporter answers, ask for another check.
- **The project didn't build**, or the build needed a host that the check can't reach. The evidence names the host.

### The result has no fix {#no-fix}

If `chainctl reports patch` says `this report has no fix yet`, the check hasn't ended or the fix is still being written. If it says `this report has no fix`, read the notes in `chainctl reports show`. A result has no fix in the following cases:

- Your default branch isn't affected.
- No fix was shown to stop the exploit. The notes give the reason.
- You called the report a bug.
- The report is a duplicate, isn't real, or is already fixed, or the check wasn't sure.
- Another fix was chosen. A result offers at most one fix, and the notes mention any other.
- You answered a question more than about six days after the check, when its build was no longer kept. Check the report again to get a new build.

### The evidence or verdict is missing {#evidence-missing}

The detailed record of a check can expire before the report does. The notes still give the verdict. To get new evidence, check the report again, unless you approved it already.

## Answer, approve, and post {#approve-and-post}

### Chainguard has no report that you can see {#report-not-found}

The error starts with `we have no report`. Only the person who sent a report with `chainctl` can see it. The repository's other maintainers and administrators can't. What the error says about shared reports doesn't apply to reports sent with `chainctl`.

The error appears for a report that you never sent, that another maintainer sent, that you deleted, or that was kept for 90 days and then removed.

Check the ID and the GitHub account that you're signed in with. If you haven't sent the report, [send it](/chainguard/guardener/security-report-triage/check-a-report/#send-reports).

### Your answer wasn't recorded {#answer-refused}

If the error starts with `nothing was recorded`, the rest of it gives the reason:

- **The report changed since you read it.** Run `chainctl reports show` again and use the new digest.
- **The report is already approved.** Its answer can't change.
- **The report is still being checked.** Wait for the check to end.
- **The report couldn't be checked, or what the check found is no longer stored.** Check the report again.
- **The advisory is closed or published.** Reopen it on GitHub if you closed it by mistake, and then send the report again.
- **There's no question to answer.** You can answer a question, or call a `real` report a bug. For any other verdict, approve with `--reply` to post your own reply, or check the report again.
- **Too many of your reports are still being checked or fixed.** Answer again when some are done.

### This report has nothing to approve now {#not-ready}

The report is still being checked, is waiting for your answer to a question, or left nothing to approve, or its advisory is closed or published on GitHub. Run `chainctl reports show` to see which, and what to do next.

### The report or the text to post changed since you read it {#changed-since-you-read-it}

The reporter edited the advisory, or the draft changed. Nothing was approved. Run `chainctl reports show` again, read the new text, and use its new digest.

### This is already approved with different text or options {#already-approved}

An approval can't change. To finish posting it, repeat the `approve` command that you used first, with the same flags. To see where the report is, run `chainctl reports show`.

You also get this error if you use `--recheck` on a report that you approved. An approved report can't be checked again.

### Posting to GitHub stopped {#posting-stopped}

The error lists what was posted. Run the same command again. It posts only what's missing. Wait for one run to end before you start another, because two at the same time can both post the reply. If the fix couldn't be posted, check that `git` is installed and that your token can write to the advisory's private fork. If `chainctl` couldn't create the fork, create it on the advisory's page, and then run the command again.

### The private fork already has a pull request {#existing-pull-request}

Someone already opened a pull request in the advisory's private fork, so `chainctl` didn't add another. The error has the pull request's URL and the command that posts only the reply.

### The branch or pull request isn't the approved one {#foreign-work}

The private fork has a branch or pull request with the name that `chainctl` uses, but with other content. The reporter might have access to the fork, so look at what's there before you merge anything. To post only the reply, run the command that the error gives you.

## Invites {#invites}

Invites [aren't available yet](/chainguard/guardener/security-report-triage/invite-chainguard/). This section describes how they will work.

### An invite got no answer {#invite-no-answer}

A check runs for up to six hours, and someone at Chainguard approves each answer after that. Chainguard doesn't post anything while a check is waiting or running. If you've waited longer than that, confirm the following:

- Chainguard approved the repository, and it still has the same name on GitHub.
- The repository is public, and private vulnerability reporting is turned on.
- The advisory is still in triage or draft, and Chainguard's user is still on it. If the user was removed or the advisory was closed, the check was stopped.
- The advisory has a title and a description, and isn't unusually long.

The answer can also wait for a daily limit. Chainguard limits how many checks start each day, and GitHub limits how many private reports one user can file. If GitHub refuses the answer, Chainguard tries again a day later. An owner of the repository can raise GitHub's limit by marking Chainguard's user as trusted.

Some checks can't produce an answer, and Chainguard files nothing for them.

### An advisory isn't checked a second time {#invite-again}

In the following cases, adding Chainguard's user again doesn't start another check of the same advisory:

- Chainguard filed an answer. You can close Chainguard's report when you're done with it.
- Chainguard decided to end the check without filing an answer.
- 90 days passed without an answer.

If you need a new check, [send the advisory with `chainctl`](/chainguard/guardener/security-report-triage/check-a-report/#send-reports).

### An answer has no fix {#invite-no-fix}

If the answer says that Chainguard doesn't have a fix, no fix was shown to work or your default branch isn't affected. If the answer offered a fix until a date, accept Chainguard's report on GitHub by that date. If you accepted it in time and there's still no fix, a comment on the report says so.

## Chainguard's API {#api}

### The API doesn't do this yet {#not-available}

The Chainguard API that `chainctl` is set up to use doesn't offer the command that you ran. If you passed `--api` or changed the API address in your `chainctl` configuration, use the default one.

### The reports API can't be reached {#api-unreachable}

`chainctl` couldn't connect to Chainguard. Check your network connection and, if you passed `--api`, that its address is right. Then run the command again.

### Too many calls {#too-many-calls}

You ran commands faster than the API allows. Wait a moment, and then run the command again.

### Something went wrong on Chainguard's side, or the API didn't answer {#api-error}

Run the same command again. That's safe, with one exception: if you used `--recheck`, first run `chainctl reports show` to see whether the report is already being checked, because sending it again could start another check.

## Get help {#get-help}

If your problem isn't listed here, email [support@chainguard.dev](mailto:support@chainguard.dev). Don't include the text of a private report.
