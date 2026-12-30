---
title: "Troubleshoot Security Report Triage"
linktitle: "Troubleshooting"
description: "How to fix problems with Security Report Triage: a repository that can't be read, reports that aren't checked, and errors from the chainctl reports commands."
type: "article"
date: 2026-12-26T00:00:00+00:00
lastmod: 2026-12-30T13:58:55+00:00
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

This page describes common problems with [Security Report Triage](/chainguard/guardener/security-report-triage/overview/) and how to fix them. Some headings shorten or paraphrase the error message.

## Set up {#set-up}

### We can't read the private reports {#app-not-ready}

The `chainctl reports settings` command can't tell which of the following is missing, so check each one:

- **The Chainguard App is installed on the repository.** If you gave the App access to only some repositories, make sure that this one is included. Use the repository's current name.
- **The App has permission to read security advisories.** If the App was installed before it asked for that permission, an owner of the account or organization has to accept it on GitHub.
- **You administer the repository.** You need the admin role, with the GitHub account that you signed in to Chainguard with. Other roles, including security manager, aren't enough.

The output has the link for installing the App or accepting what it asks for.

### The repository is not public on GitHub {#private-repository}

Checks work only for public repositories. If a repository becomes private after its reports were checked, you can't read the results until it's public again.

### chainctl doesn't know the reports commands {#old-chainctl}

If `chainctl` doesn't know `reports`, `settings`, or another command in this section, [update it](/platform/chainctl-usage/chainctl-version-update/). You need version 0.2.435 or later. The `reports` commands don't appear in the output of `chainctl --help`, even in a version that has them.

## Sign in {#sign-in}

### You're signed in to Chainguard, but not through GitHub {#not-github-login}

Chainguard uses your GitHub account to confirm that you administer the repository, so `chainctl` needs a sign-in through GitHub. Run the command again in a terminal, and it starts one. If the error says that the login came from the `CHAINCTL_AUTH_TOKEN` environment variable, unset the variable first.

### Reports need a sign-in through GitHub {#sign-in-needed}

`chainctl` couldn't start a sign-in, usually because it isn't running in a terminal or because automatic sign-in is turned off in your `chainctl` configuration. Run the command in a terminal. If you usually sign in to Chainguard another way, `chainctl` then keeps the GitHub sign-in separate.

If you can't do that, or if the error tells you to, sign in through GitHub yourself:

```shell
chainctl auth login --social-login github
```

> **Warning**: This command replaces your current Chainguard sign-in. If you usually sign in another way, such as through your company, sign in that way again when you've finished with your reports.

### Your GitHub account isn't registered with Chainguard {#not-registered}

Run `chainctl reports settings` for your repository before the other commands. It registers your account when you sign in. If the error gives a URL to sign up, open it, sign up through GitHub, and then run the command again.

### Your GitHub token is missing or isn't accepted {#github-token}

The `approve` command found no GitHub token, or GitHub refused the one it found. Sign in with the GitHub CLI, or set `GITHUB_TOKEN` to a working token:

```shell
gh auth login
```

If `GITHUB_TOKEN` is set, `chainctl` uses it instead of the GitHub CLI's token. Unset it if it has expired.

### Your GitHub token is someone else's {#different-accounts}

Your GitHub token and your Chainguard sign-in belong to different GitHub accounts. Switch the GitHub CLI to the account that you signed in with, or set `GITHUB_TOKEN` to that account's token:

```shell
gh auth switch
```

## Checks {#checks}

### A report isn't in the list {#not-in-the-list}

If `chainctl reports list` doesn't show a report, or says that there are no reports that you can see, confirm the following:

- Checks were on when the report arrived. To see whether they're on now, run `chainctl reports settings`. Reports that arrived earlier aren't checked.
- The App had permission to read security advisories when the report arrived. Reports that arrived before an owner accepted that permission aren't checked later.
- Someone sent the report through GitHub's private vulnerability reporting. Draft advisories that you create yourself aren't checked.
- The report wasn't deleted. Chainguard [deletes reports](/chainguard/guardener/security-report-triage/overview/#how-long-its-kept) some time after they're closed or have no activity.
- You administer the repository, and the App still has access to it.

If the report has only just arrived, wait a few minutes and list the reports again.

### A report stays in checking {#stays-in-checking}

A check runs for up to six hours, and writing a fix takes longer. Run `chainctl reports show` and read the notes. If they say that the check is over the daily limit, it starts on a later day, counted in UTC.

### A check left nothing to approve {#nothing-to-approve}

The check ended without a reply. The `NEXT` column of `chainctl reports list` says `take over`. Read what the check found with `chainctl reports show` and `--full`, and answer the reporter on the advisory yourself. Then [close the report](/chainguard/guardener/security-report-triage/manage-reports/#close-a-report). You can't ask for another check.

### The verdict is not_sure {#not-sure}

The check couldn't confirm the report or show that it's wrong. Read the evidence with `chainctl reports show` and `--full`. Common causes are the following:

- **The report is missing details.** The drafted reply asks the reporter for them. You need to judge the answer yourself, because a report is checked only once.
- **The project didn't build**, or the build needed a host that the check can't reach. The evidence names the host.

### The result has no fix {#no-fix}

If `chainctl reports patch` says `this report has no fix yet`, the check hasn't ended or the fix is still being written. If it says `this report has no fix`, run `chainctl reports show`. For a vulnerability, the notes give one of these reasons:

- Writing fixes was off when the report was checked.
- The check didn't confirm the problem on your default branch, which is where a fix would go.
- Chainguard tried to write a fix, and none passed both the tests and the review.
- The problem needs a decision, a change to the documentation, or an upgrade of a dependency, and not a change to your code.
- The build that the fix needs is no longer kept. This happens if you answer a question more than about six days after the check.
- The repository couldn't be read or wasn't public when the fix was due.
- The work on the fix failed or ended before it had a result.

A report that isn't a vulnerability gets no fix, and neither does a duplicate. You can still approve the reply. That posts only the reply.

If a note says that the fix may not be complete, the pull request isn't proven to fix everything that the check confirmed.

### There's no advisory draft {#no-advisory-draft}

If a report has an [advisory draft](/chainguard/guardener/security-report-triage/manage-reports/#copy-the-advisory-draft), a note in `chainctl reports show` says so. A report has none in the following cases:

- The verdict is `not_real`, `not_sure`, or `duplicate`.
- The verdict is `your_call`, and nobody has answered the question yet. The draft appears once an administrator answers that it's a vulnerability.
- An administrator called the report a bug.
- The check reached its limits first, or couldn't write a draft that its own evidence supports. The rest of the result isn't affected.
- The report was checked before Chainguard wrote these drafts.

You can still write the advisory yourself. You can't ask for a draft later.

### The report is held as a duplicate, but it isn't one {#wrong-duplicate}

`chainctl reports show` links to the match. A duplicate isn't tested, and you can't ask for a check of it. If you disagree, look at the report yourself, and then approve it with `--reply` to post your own reply.

### The check for duplicates could not see everything {#incomplete-duplicate-check}

This note is expected when another open advisory in the repository has a private fork, because the App can't read private forks. Look at the pull requests in that fork yourself, in case one of them already fixes the problem.

## Answer, approve, and post {#approve-and-post}

### Chainguard has no report that you can see {#report-not-found}

The error starts with `we have no report`. It appears in the following cases:

- The report was never checked, or it was deleted.
- You're not an administrator of its repository. Check which GitHub account you're signed in with.
- The App was removed from the repository, or lacks permission to read its security advisories.
- The repository was renamed or moved since the report arrived. You can't read reports from before that, even if the list still has them.

### Your answer wasn't recorded {#answer-refused}

If the error starts with `nothing was recorded`, the rest of it gives the reason:

- **The report changed since you read it.** Run `chainctl reports show` again and use the new digest.
- **The report is already approved.** Its answer can't change.
- **The report is still being checked.** Wait for the check to end.
- **The report is closed.** [Reopen it](/chainguard/guardener/security-report-triage/manage-reports/#close-a-report), if its advisory is still open on GitHub.
- **There's no question to answer.** You can answer a question, or call a `real` report a bug. For any other verdict, approve with `--reply` to post your own reply.

### Nothing was approved {#not-ready}

If the error starts with `nothing was approved`, the rest of it gives the reason:

- **The report is still being checked.** Wait for the check to end.
- **The report has a question for you.** [Answer it](/chainguard/guardener/security-report-triage/manage-reports/#answer-a-question) first.
- **The report couldn't be checked.** Refer to [A check left nothing to approve](#nothing-to-approve).
- **The draft has no reply.** Approve with `--reply` to post your own.
- **The report is closed.** [Reopen it](/chainguard/guardener/security-report-triage/manage-reports/#close-a-report), if its advisory is still open on GitHub.
- **The advisory is closed or published on GitHub.** There's nothing left to approve.
- **Another administrator is posting it now.** Wait for the number of minutes in the error, and then run `chainctl reports show` to see if anything is still missing.

### The report or the text to post changed since you read it {#changed-since-you-read-it}

The reporter edited the advisory, or another administrator changed the draft with an answer. Nothing was approved. Run `chainctl reports show` again, read the new text, and use its new digest.

### This is already approved with different text or options {#already-approved}

An approval can't change. Another administrator might have approved the report. To finish posting it, repeat the `approve` command that was used first, with the same flags. To see where the report is, run `chainctl reports show`.

### Posting to GitHub stopped {#posting-stopped}

The error lists what was posted. Run the same command again. It posts only what's missing. Wait for one run to end before you start another, because two at the same time can both post the reply. If the fix couldn't be posted, check that `git` is installed and that your token can write to the advisory's private fork. If `chainctl` couldn't create the fork, create it on the advisory's page, and then run the command again.

### The private fork already has a pull request {#existing-pull-request}

Someone already opened a pull request in the advisory's private fork, so `chainctl` didn't add another. The error has the pull request's URL and the command that posts only the reply. To post the fix anyway, close that pull request, and then run your first `approve` command again. Do that before you post only the reply, because that choice is final.

### The branch or pull request isn't the approved one {#foreign-work}

The private fork has a branch or pull request with the name that `chainctl` uses, but with other content. The reporter might have access to the fork, so look at what's there before you merge anything. To post only the reply, run the command that the error gives you.

### Nothing was deleted, because you sent no report {#delete-shared}

The App read the report, so deleting it deletes it for all of the repository's administrators. Add `--shared` to confirm that you want that.

### A terminal is needed to confirm {#terminal-needed}

The `delete` command asks before it does anything, and there's nobody to ask in a script. Run the command in a terminal, or pass `--yes`.

## Chainguard's API {#api}

### Checking reports is by invitation for now {#not-invited}

This error is about the `chainctl reports submit` command only, which sends reports to Chainguard without the App. Invitations for it aren't open now. To have new reports checked, [install the App and turn on checks](/chainguard/guardener/security-report-triage/quickstart/), which needs no invitation.

### The API doesn't do this yet {#not-available}

The Chainguard API that `chainctl` is set up to use doesn't offer the command that you ran. If you passed `--api` or changed the API address in your `chainctl` configuration, use the default one.

### The reports API can't be reached {#api-unreachable}

`chainctl` couldn't connect to Chainguard. Check your network connection and, if you passed `--api`, that its address is right. Then run the command again.

### Too many calls {#too-many-calls}

You ran commands faster than the API allows. Wait a moment, and then run the command again.

### Something went wrong on Chainguard's side, or the API didn't answer {#api-error}

Run the same command again. That's always safe.
