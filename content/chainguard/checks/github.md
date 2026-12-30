---
title: "Use Chainguard Checks on GitHub"
linktitle: "Checks on GitHub"
description: "Learn when Chainguard Checks runs on GitHub, how to read its results, and how to require checks before merging, rerun them, and run checks on request."
type: "article"
date: 2026-10-08T00:00:00+00:00
lastmod: 2026-12-23T00:00:00+00:00
draft: false
tags: ["Chainguard Checks", "GitHub", "Configuration"]
images: []
menu:
  docs:
    parent: "checks"
toc: true
weight: 40
---

Chainguard Checks runs on your GitHub repositories through the Chainguard App and reports its results as GitHub checks. This page explains when Chainguard Checks runs, how its results appear on GitHub, how to read them with the GitHub API, and how to use them to protect your branches. To watch a pull request's checks pass, fail, and pass again after a fix, follow the tutorial [Fix a failing check with Claude Code](/get-started/checks-and-workspaces/tutorial/).

On GitHub, "check" can mean three things: Chainguard Checks, the product; a check, which you define in `.chainguard/ci.yaml`; and a GitHub check, one result in a pull request's list of checks. Chainguard Checks reports one GitHub check, **Chainguard Checks (presubmit)**, for the whole run. It adds one GitHub check, such as **presubmit / ci / test**, for each of your checks that doesn't pass or that reports something. This page says "GitHub check" for a result and "check" for what you define.

## When Checks runs {#when-checks-runs}

Chainguard Checks runs on a repository when the Chainguard App is installed on the repository, its GitHub account is linked to a Chainguard organization with access to Chainguard Checks, and the repository has a `.chainguard/ci.yaml` file or a `.chainguard/ci/` directory. For a pull request, Chainguard Checks looks for the configuration on the pull request's branch and on its base branch.

| Event | What Chainguard Checks runs |
| ----- | --------------------------- |
| A pull request is opened, reopened, or updated | The repository's presubmit checks, which are checks without a `trigger` key or with `trigger: presubmit`. |
| A new commit arrives on the default branch | The repository's postsubmit checks, which are checks with `trigger: postsubmit`, on the branch's latest commit. Refer to [Run checks after merging](#run-checks-after-merging). |
| A pull request enters a merge queue for the default branch | The repository's merge queue checks, which are checks with `trigger: merge_queue`. Refer to [Run checks on a merge queue](#run-checks-on-a-merge-queue). |
| A time in a check's `schedule` arrives | The repository's scheduled checks that are due, which are checks with `trigger: cron`, on the latest commit on the default branch. Refer to [Run on a schedule](/chainguard/checks/configuration/#run-on-a-schedule). |

Pushes to other branches, merge queues for other branches, tags, and closed pull requests don't start runs.

For a pull request, Chainguard Checks merges the pull request into the latest commit on its base branch, runs against that merge, and reads the configuration from it. The result reflects the latest base branch as well as the change. If the merge conflicts, the summary check fails with **Merge conflict with the base branch**, sometimes on a pull request that GitHub says it can merge, as described in [The summary check reports a merge conflict](/chainguard/checks/troubleshooting/#the-summary-check-reports-a-merge-conflict).

When you push a new commit to a pull request, Chainguard Checks cancels the run for the previous commit and starts a new one. Closing or merging a pull request doesn't cancel its run. The run finishes, reports its results on the pull request, and uses your organization's [Checks allowance](/chainguard/checks/overview/#availability-and-limits) until it ends. To stop the run, use [`chainctl checks cancel --force`](/chainguard/checks/chainctl-checks-reference/#chainctl-checks-cancel).

Pull requests from forks run without approval, the same way as pull requests from branches. To skip a check on pull requests from forks, give it a condition on `context.github.pull_request.head_repository`, as described in [Conditions](/chainguard/checks/configuration/#conditions). The condition also skips pull requests that your own team opens from forks.

Without a `trust` section in `.chainguard/ci/identities.yaml` on your default branch, any open pull request, including one from a fork, can get a [workload identity](/chainguard/checks/identity-and-trust/). Refer to [Limit which pull requests get an identity](/chainguard/checks/identity-and-trust/#limit-which-pull-requests-get-an-identity).

## How results appear {#how-results-appear}

Each run reports a summary check, plus a GitHub check for each of your checks that doesn't pass or that [reports errors, warnings, notices, or a summary](/chainguard/checks/configuration/#report-errors-and-annotations).

For a pull request, the summary check is named **Chainguard Checks (presubmit)**. It's pending while the run is in progress, and passes only when every blocking check passes. When the run finishes, its output lists each check's result, as described in [Read the summary check](#read-the-summary-check).

Each of these GitHub checks is named `presubmit / [[FILE]] / [[CHECK]]`, where `[[FILE]]` is the name of the file that defines the check, without `.yaml`. For example, a `test` check in `.chainguard/ci.yaml` appears as **presubmit / ci / test**. Each one appears when its check finishes. A check that passes without reporting anything gets no GitHub check of its own, unless an earlier run for the same commit left one under its name. The summary check's output still lists it. When a check that runs once for each of several variations, with `foreach`, gets a GitHub check, it appears as one GitHub check that counts how many variations passed.

If a pull request changes `.chainguard/develop.yaml`, or a file it takes its environment from, Chainguard Checks also reports a check named **Chainguard Checks / develop-environment**. This check reads the file the way a [Chainguard Workspaces](/chainguard/workspaces/session-environment/) session would, without starting a session or installing packages, and marks each problem on its file and line. It isn't part of the run: the summary check doesn't count it, and **Re-run** on it does nothing. If it finds a problem, it fails, but it doesn't block merging. To clear a problem, push a commit that fixes it.

To read a check's output, select it on the pull request's **Checks** tab. The output shows each step's outcome, exit code, and duration, then the end of the check's log and any errors and warnings it reported. JSON log lines, such as the output of `go test -json` or Terraform's `-json` option, appear as readable messages, with errors and warnings marked `ERROR:` and `WARNING:`. If a long log has an error-level line well before its end, the output also keeps the lines leading up to that error under `[Earlier error context]`, then shows the end of the log under `[Log tail]`.

The **Details** link opens the check on a run page that Chainguard hosts, separate from the Chainguard Console. To open it, sign in with your Chainguard account. You also need a role in your Chainguard organization, as described in [The Details link or a chainctl checks command says you don't have access](/chainguard/checks/troubleshooting/#the-details-link-or-a-chainctl-checks-command-says-you-dont-have-access). Without one, read the check's output on GitHub. Besides the full log, the run page shows a timeline of the run and the programs that each step started, with how long each program ran and how it exited. Chainguard keeps these program records for 30 days, and never records the programs' arguments.

On the run page, the check's **Details** view lists each host and address that the check tried to reach under **Network activity**, with whether Chainguard Checks allowed the connection, and suggests an `egress` list to start from. To use it to fix a blocked connection, refer to [A check can't reach a host](/chainguard/checks/troubleshooting/#a-check-cant-reach-a-host).

### Read the summary check {#read-the-summary-check}

The summary check's title says how the run ended:

| Title | What it means |
| ----- | ------------- |
| **All N check(s) passed** | Every check passed or didn't need to run for this change. |
| **All N blocking check(s) passed; M advisory check(s) did not** | Every blocking check passed, and at least one [advisory check](/chainguard/checks/configuration/#check-policies) didn't. |
| **All N blocking check(s) passed; M advisory and K neutral check(s) did not** | Every blocking check passed, and at least one [neutral check](/chainguard/checks/configuration/#check-policies) didn't. |
| **N of M blocking check(s) failed** | At least one blocking check failed. N also counts blocking checks that couldn't be executed. If every check is blocking, the title leaves out "blocking". |
| **N check(s) could not be executed** | No blocking check failed, but at least one couldn't run to the end. |
| **Waiting for approval of** a commit | At least one check waits for an approval before it gets its [workload identity](/chainguard/checks/identity-and-trust/#when-a-pull-request-doesnt-get-an-identity), and no other blocking check failed. |

The output starts with a **checks dashboard** link to the run page and a **Tested:** line with the commits the run tested. It then says how many checks passed, including how many results came from the cache, and how many checks weren't instantiated, which means their conditions or `foreach` selected nothing for this change. A check that isn't instantiated counts as passing. The output also lists the checks that can run on request, with the label for each, any advisory or neutral checks that didn't pass, and any checks that labels requested.

If a blocking check failed or couldn't be executed, a callout names it next. Then tables list the checks, grouped by result. The failed checks' table is open, and each other group, such as the passed checks, is collapsed until you expand it. Each table has **Workflow**, **Job**, and **Result** columns, where **Workflow** is the name of the check's file without `.yaml`, such as `ci`. A check with `foreach` has one row, plus a row for each variation that didn't pass. For a run with 50 or fewer checks that ran, a diagram after any failed checks shows each check, with how long it took.

| Result | What it means |
| ------ | ------------- |
| `passed` | The check passed. |
| `failed` | A command exited with a nonzero code. The check's own GitHub check, titled **Failed (exit N)**, gives the exit code. A check with `policy: destroy` also fails when it tries to reach a host it doesn't list, because Chainguard Checks stops its VM, even if its commands would have succeeded. |
| `errored` | The check couldn't run to the end. It ran longer than its `timeout`, or something else stopped it, such as packages that can't be installed together, a workload identity that the pull request doesn't get, or a VM that kept failing after [automatic retries](#automatic-retries). |
| `cancelled` | The run was cancelled before the check finished. |
| `skipped: a dependency failed` | A check that it `needs` didn't pass, so it didn't run. |
| `skipped: nothing to run` | The check didn't need to run for this change, because of its conditions or because it runs only on request. It counts as passing. |

An advisory check's result ends with `(advisory)`. If it didn't pass, its row is marked with a warning sign instead of a failure, and the callout leaves it out. A neutral check's result ends with `(neutral)`, and the callout leaves it out too. If the tables don't fit in the summary, it leaves out passed and skipped checks first, and then says how many checks it left out, with a link to the run page.

For each check that couldn't be executed, the reason appears under **Errors:** after the tables, and the check's own GitHub check is titled **Could not be executed**, followed by the reason. For how to fix the common reasons, refer to [Troubleshoot Chainguard Checks](/chainguard/checks/troubleshooting/).

## Read results with the GitHub API {#read-results-with-the-github-api}

A merge bot, a dashboard, or an agent can read results through GitHub's REST API, which calls each GitHub check a *check run*. The API needs only GitHub access that can read the repository's pull requests and checks. It doesn't need a Chainguard role that can read runs. For example, a GitHub App needs read access to **Checks** and **Pull requests**, and a personal access token (classic) needs the `repo` scope for a private repository. Fine-grained personal access tokens don't have a **Checks** permission.

Results appear on the pull request's head commit, not on the merge commit that Chainguard Checks tests. List the head commit's check runs by name. Filtering by app alone isn't enough, because the Chainguard App also reports checks for other Chainguard products, such as Guardener. These commands use the GitHub CLI. Replace `[[OWNER]]/[[REPO]]` with your repository and `[[NUMBER]]` with the pull request's number:

```shell
SHA=$(gh api "repos/[[OWNER]]/[[REPO]]/pulls/[[NUMBER]]" --jq .head.sha)
gh api --method GET "repos/[[OWNER]]/[[REPO]]/commits/$SHA/check-runs" \
  -f check_name="Chainguard Checks (presubmit)" \
  --jq '.check_runs[0] | {status, conclusion, title: .output.title}'
```

By default, the API returns only the newest check run with that name. The summary check is finished when its `status` is `completed`. Its `conclusion` is then `success` only if every blocking check passed or didn't need to run, so treat any other conclusion as not passing. Act on `conclusion`, not on the title, which is written for people. If every field stays `null`, the commit has no summary check, so refer to [A pull request gets no checks](/chainguard/checks/troubleshooting/#a-pull-request-gets-no-checks). For a commit on your default branch, use the commit's SHA and set `check_name` to `Chainguard Checks (postsubmit)`.

A result can go out of date, so get the head commit's SHA and read the summary check again just before you act on it:

- A rerun, a `ci/run:` label, or a [change to the pull request](#reruns-when-a-pull-request-changes) can start a new run on the same commit, and the summary check goes back to `queued` or `in_progress`.
- A push moves the pull request to a new head commit. Chainguard Checks cancels the earlier commit's run, and that commit's summary check can stay `queued` or `in_progress` indefinitely.

To see which of your checks failed, read their own check runs. A check gets one when it finishes, unless it passed without reporting anything or wasn't instantiated:

| Outcome | Check run's conclusion |
| ------- | ---------------------- |
| `PASSED` | `success`, for a check that reported something |
| `FAILED` | `failure` |
| `ERRORED` | `failure`, or `action_required` for a check that's waiting for an approval |
| `DEPENDENCY_FAILED` | `skipped` |
| `NOT_INSTANTIATED` | No check run |

An advisory check gets the same conclusion as a blocking check with the same outcome. A neutral check's conclusion is always `neutral`, so read its title or output for the real result. A check with `foreach` gets one check run, with the conclusion `failure` if any variation failed or couldn't be executed. Each planner, described in [Compute variations during a run](/chainguard/checks/variations-services-caches/#compute-variations-during-a-run), also gets a check run when it finishes. A check run can also end `cancelled` or `neutral`, so treat any conclusion other than `success` as not passing.

Decide whether a pull request passes from the summary check alone, not from the per-check results:

- Some checks have no check run: checks that passed without reporting anything, checks that weren't instantiated, checks that haven't finished, and checks that never will because the run ended early, such as when the summary check fails with **Run failed**. A run that can't start, such as when the summary check fails with **Run creation failed**, reports no per-check results at all.
- A failed advisory check shows `failure`, and a failed neutral check shows `neutral`, while the summary check passes.
- A check run from an earlier run on the same commit can remain. The API returns it until the new run reports that check, and keeps returning it if the new run never does, such as when the check isn't instantiated this time or the new run can't start.

Only the summary check always reflects the latest run, but if a run has too many checks to list, the summary leaves some of them out. With a role in your Chainguard organization, `chainctl checks status` shows every check's result, as described in [Inspect pull request runs](/chainguard/checks/inspect-and-run-checks/#inspect-pull-request-runs). For the API's parameters and fields, refer to GitHub's [REST API endpoints for check runs](https://docs.github.com/en/rest/checks/runs).

## Require checks before merging {#require-checks-before-merging}

To block merging until checks pass, add **Chainguard Checks (presubmit)** as a required status check in a branch protection rule or ruleset that applies only to your default branch. GitHub lists the check there only after it has run in the repository within the past week. For where to find these settings on GitHub, refer to GitHub's [Managing a branch protection rule](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/managing-a-branch-protection-rule) or [Creating rulesets for a repository](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository).

{{< note >}}Don't require **Chainguard Checks (presubmit)** on any branch except your default branch. In a ruleset, make the default branch the only entry under **Target branches**. Chainguard Checks doesn't run on pushes to other branches, so a pushed commit never gets the check. If the rule covers those branches, GitHub rejects every push to them, including pushes to the branches that pull requests come from. For the symptom and the fix, refer to [GitHub rejects pushes to a branch](/chainguard/checks/troubleshooting/#github-rejects-pushes-to-a-branch).{{< /note >}}

Don't require the per-check results, such as **presubmit / ci / test**, or **Chainguard Checks / develop-environment**. A check that passes without reporting anything, that a condition skips, or that runs only on request never reports a result of its own for that pull request, and the develop-environment check appears only on pull requests that change its files, so GitHub would wait for them indefinitely. The summary check already accounts for every check that should block the pull request.

If your default branch uses a merge queue, add `merge_queue` to your checks before you require **Chainguard Checks (presubmit)**. Refer to [Run checks on a merge queue](#run-checks-on-a-merge-queue).

The summary check doesn't fail because of an [advisory or neutral check](/chainguard/checks/configuration/#check-policies), so you can add a check as advisory first and make it blocking later.

## Run checks on a merge queue {#run-checks-on-a-merge-queue}

Chainguard Checks can run on a GitHub [merge queue](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-a-merge-queue) for your default branch. Queues for other branches aren't supported. GitHub offers merge queues only on repositories that an organization owns, not on repositories that a personal account owns. For which organization plans include them, refer to GitHub's documentation.

To run a check on both pull requests and the queue, set its `trigger` to `[presubmit, merge_queue]`:

```yaml {title=".chainguard/ci.yaml"}
version: 1
environment:
  packages: [go]
checks:
  test:
    cmd: go test ./...
    trigger: [presubmit, merge_queue]
    network:
      egress: [proxy.golang.org, sum.golang.org]
```

To set up the queue, do the following:

1. Add `merge_queue` to every check that must pass before a change merges. A check without it doesn't run on the queue, so it can't stop a merge there.
1. Merge that change into your default branch.
1. Turn on the merge queue for your default branch, and [require **Chainguard Checks (presubmit)**](#require-checks-before-merging). Queue runs report under the same name as pull request runs, so you don't need to require another check. In a ruleset whose only target branch is your default branch, do the following:
    1. Select **Require merge queue**, and choose the merge method and limits that suit your repository.
    1. Select **Require status checks to pass**, add **Chainguard Checks (presubmit)**, and choose the Chainguard GitHub App as the check's source, so that no other app or commit status can satisfy it.

    To merge a pull request, select **Merge when ready** on it. GitHub adds it to the queue once its own checks pass.

{{< note >}}If you require **Chainguard Checks (presubmit)** and no check has the `merge_queue` trigger, the queue never gets a result. GitHub removes each pull request from the queue when the queue's timeout expires.{{< /note >}}

### How queue runs work {#how-queue-runs-work}

Each queue entry gets its own run. The run tests the pull request together with your default branch and the pull requests ahead of it, so `when.changed` sees the changes from all of those pull requests. Entries' runs start in parallel. In a check, `context.trigger` is `merge_queue` on a queue run, so a [variable binding](/chainguard/checks/configuration/) or condition can tell queue runs apart from pull request runs.

You can't rerun a queue run. If it fails, GitHub removes the pull request from the queue. To get a new run, add the pull request to the queue again.

A run that has started isn't canceled if the pull request leaves the queue, or if GitHub rebuilds the entry because one ahead of it failed. It finishes and uses your organization's [Checks allowance](/chainguard/checks/overview/#availability-and-limits). A rebuilt entry gets a new run.

To list queue runs, use `chainctl checks list --trigger merge_queue`.

### Conditions on queue runs {#conditions-on-queue-runs}

A queue run has no pull request or labels of its own:

- A check with `when: {requested: true}` doesn't run on the queue.
- A `when.expr` condition that reads a `context.github.pull_request` field makes the run fail. Test for the pull request first, as in `!has(context.github.pull_request) || !context.github.pull_request.draft`.

### Credentials on queue runs {#credentials-on-queue-runs}

A check on the queue can't get a GitHub token. It can use a [workload identity](/chainguard/checks/identity-and-trust/) for a cloud provider or for Chainguard, if the identity has a `presubmit` rule for your default branch. The following rules apply:

- If the identity needs an approval, every pull request that the entry merges must be approved at its latest commit.
- If you limit the identity to certain authors, the limit applies to the author of each of those pull requests.
- The run's token has no `ref` claim, so a cloud policy that requires `ref` to be your default branch refuses it.

## Change checks in a pull request {#change-checks-in-a-pull-request}

A pull request can add checks and change what they run. It can't weaken its own checks:

- If a pull request makes an existing blocking check advisory or neutral, or changes a check to run only on request, the change takes effect after the pull request merges. Until then, the check keeps the base branch's setting, so a blocking check keeps blocking the pull request, and the summary check's output says so. A change that makes a check stricter, such as making an advisory check blocking, takes effect on the same pull request.
- If a pull request removes a check, or changes its conditions or trigger so that it no longer runs for that pull request, the summary check fails with **Run creation failed**. The base branch's configuration would have run that check, and a change can't remove itself from its own checks. The exception is a check limited by `when.changed` to files that no longer exist.
- If a pull request leaves no presubmit checks, such as by changing every check to `trigger: postsubmit`, it fails the same way when the base branch's configuration has any presubmit check, even one that wouldn't have run for this pull request. A check limited by `when.changed` to files that no longer exist doesn't count. The pull request also fails this way if the base branch's configuration is invalid. Otherwise, it gets no Chainguard Checks run or summary check at all.

Chainguard Checks applies these rules to the pull request as it is now, including whether it's a draft and which labels it has. Conditions and labels can change which checks the base branch's configuration would run, so a change that passed as a draft can fail with **Run creation failed** when it [runs again](#reruns-when-a-pull-request-changes) after you mark it ready for review.

## Rerun checks {#rerun-checks}

To rerun a pull request's checks, for example after a flaky failure, use **Re-run** on the summary check or on one of its per-check results on GitHub. Chainguard Checks reruns the whole run for the same commit, without reusing earlier results or caches. Pushing a new commit also starts a new run. If the base branch has removed its Chainguard Checks configuration, or all of its presubmit checks, since the pull request's last run, a rerun or a `ci/run:` label starts nothing. The summary check shows that run's result again, notes that nothing can run, and lists any checks that labels requested under **Requested but not run**.

You can also rerun a pull request's checks with `chainctl` after its latest run finishes. Like the run page, this needs a role in your Chainguard organization, as described in [The Details link or a chainctl checks command says you don't have access](/chainguard/checks/troubleshooting/#the-details-link-or-a-chainctl-checks-command-says-you-dont-have-access). Without one, use **Re-run** on GitHub. Replace `[[OWNER]]/[[REPO]]#[[NUMBER]]` with the pull request, such as `acme/app#123`, or with its URL. Replace `[[ORGANIZATION]]` with the name of your Chainguard organization:

```shell
chainctl checks rerun "[[OWNER]]/[[REPO]]#[[NUMBER]]" --parent [[ORGANIZATION]]
```

The command reruns the pull request's latest run the same way as **Re-run** on GitHub. Nothing reruns if the pull request is closed, or if it has new commits since that run started. Until the new run starts, `chainctl checks status` shows the previous run, and the summary check shows **Re-run requested by *IDENTITY_ID* via chainctl**, where *IDENTITY_ID* is your Chainguard identity ID. After the summary check shows the new run's progress, follow the rerun:

```shell
chainctl checks status "[[OWNER]]/[[REPO]]#[[NUMBER]]" --parent [[ORGANIZATION]] --watch
```

For more ways to inspect a pull request's run from your terminal, refer to [Inspect pull request runs](/chainguard/checks/inspect-and-run-checks/#inspect-pull-request-runs). To find the checks that fail most often across runs, refer to [See check history](/chainguard/checks/inspect-and-run-checks/#see-check-history).

### Rerun only some check files {#rerun-only-some-check-files}

With `chainctl`, you can rerun part of a pull request's run. The smallest part is a *workflow*, which is every check that one check file defines and the run selected. You can't rerun one check from a file that defines several.

To rerun every workflow that finished and didn't pass, use `--failed`:

```shell
chainctl checks rerun "[[OWNER]]/[[REPO]]#[[NUMBER]]" --failed --parent [[ORGANIZATION]]
```

To rerun one workflow, name its check file without `.yaml`, such as `go` for `.chainguard/ci/go.yaml`:

```shell
chainctl checks rerun "[[OWNER]]/[[REPO]]#[[NUMBER]]" --workflow go --parent [[ORGANIZATION]]
```

These reruns work as follows:

- Each workflow runs again as a new attempt in the same run, and the other workflows keep their results. Checks that passed in a workflow that you rerun run again too. In the single-file layout, `ci` is the only workflow, so either flag reruns every check.
- The run must be the pull request's newest, and it can't be one that was canceled. Workflows that are still running keep running, so you can rerun a finished workflow before the whole run ends.
- Like a full rerun, the new attempt starts without caches.
- The new attempt tests the same merge as the earlier one. If the base branch has changed since then, and you need to test against it, update the pull request's branch instead.

**Re-run** on GitHub always reruns the whole run.

### Rerun checks after merging {#rerun-checks-after-merging}

To rerun checks that ran after merging, use **Re-run** on **Chainguard Checks (postsubmit)**, or pass the run's ID to `chainctl checks rerun`. The ID is the part after `/runs/` in the summary check's **Details** link:

```shell
chainctl checks rerun [[RUN_ID]] --parent [[ORGANIZATION]]
```

Chainguard Checks starts a new run of the same commit with the same checks, without caches. The following limits apply:

- You can rerun only the newest run after merging, and only once it finishes.
- If your repository also has [scheduled runs](/chainguard/checks/configuration/#run-on-a-schedule), the newest run after merging and the newest scheduled run must be for the same commit. If you merge a change after the last scheduled run, you can't rerun either one until they match again, such as when the next scheduled run tests the commit that you merged.
- The whole run reruns. The `--failed` and `--workflow` flags work only for pull requests.

You can rerun a finished scheduled run the same way, from **Chainguard Checks (cron)** or by its ID. It must be for the same commit as the newest scheduled run and, if your repository has one, the newest run after merging.

### Reruns when a pull request changes {#reruns-when-a-pull-request-changes}

After a run passes, Chainguard Checks runs the same commit again when you edit the pull request's title, add or remove a label, mark it ready for review, or convert it to a draft, if either of the following is true:

- A [`when.expr` condition](/chainguard/checks/configuration/#run-when-an-expression-is-true) skipped one of the run's checks.
- The pull request changes your Chainguard Checks configuration, such as `.chainguard/ci.yaml` or a file in `.chainguard/ci/`.

The summary check goes back to pending with **Pull request changed; running again**, and every check runs again with the pull request as it is now. For a change to your configuration, Chainguard Checks applies the rules in [Change checks in a pull request](#change-checks-in-a-pull-request) again, so the summary check can fail with **Run creation failed**. Editing the pull request's description doesn't start a new run, and neither does a change to a pull request whose run failed.

### Automatic retries {#automatic-retries}

If a check can't finish for a reason outside the check, such as a VM that doesn't start or loses its connection, Chainguard Checks runs the check again in a new VM, up to three attempts in all. It doesn't retry a check that fails, times out, or is stopped by `policy: destroy`, or one with a problem that a retry can't fix, such as packages that can't be installed together, or a workload identity that the pull request doesn't get.

A retry runs every step again from the first, so make steps with side effects, such as an upload, safe to repeat. The check's `timeout` keeps counting across attempts, except for the time spent starting each VM, and every attempt counts toward the run's [two-hour limit](/chainguard/checks/configuration/#timeouts).

## Run a check on request {#run-a-check-on-request}

A check with `when: {requested: true}` runs only when someone asks for it. Until then, it reports no result and doesn't block the pull request. When a run finishes, the summary check's output lists each check that can run on request, with the label that runs it.

To run a check on request, add the label `ci/run:[[CHECK]]` to the pull request. For example, `ci/run:e2e-full` runs the `e2e-full` check. If two files have a check with the same name, include the file's name, such as `ci/run:go/e2e-full`. Labels match check names regardless of case, so `ci/run:E2E-Full` also runs `e2e-full`. Adding labels requires the triage or write role on the repository.

A check that runs on request has limits on its name and its other conditions, as described in [Run on request](/chainguard/checks/configuration/#run-on-request). To run a check when its files change and also on request, use `when.changed` alone, because a label also forces a check that `when.changed` would skip to run. A label doesn't override a `when.expr` condition.

GitHub only offers labels that already exist in the repository, so create each label once. On github.com, open the repository's **Issues** or **Pull requests** tab, select **Labels**, and then select **New label**. Or, if you use the GitHub CLI, run the following command, replacing `[[OWNER]]/[[REPO]]` with your repository:

```shell
gh label create ci/run:e2e-full --repo [[OWNER]]/[[REPO]] --description "Run the e2e-full check"
```

After you create the label, anyone with the triage or write role can add it to a pull request from GitHub's label picker.

What happens after you add the label depends on the current run:

| Current run | What happens |
| ----------- | ------------ |
| It passed. | The summary check goes back to pending, and the commit runs again with the requested check included. |
| It failed. | Nothing starts. The summary check's output lists the check under **Requested after this run did not pass, so not run**, and it runs on your next push or rerun. |
| It's still running. | Chainguard Checks waits for it to finish. If it passes, Chainguard Checks runs the commit again with the requested check included. |

The summary check's output lists the checks that labels requested under **Requested by label**. Removing a label takes effect from the next push. A rerun keeps every check the run was asked to include.

## Let an agent request checks {#let-an-agent-request-checks}

Instead of adding labels yourself, you can have an agent pick which checks each pull request should run. The agent chooses from *requestable checks*: presubmit checks with `when: {requested: true}`, and `when.changed` checks that the pull request's changes didn't select. It never picks a check that's already running, or one whose `when.expr` condition is false.

To turn on the agent, set [`requested_checks_agent`](/chainguard/checks/configuration/#top-level-keys) at the top level of `.chainguard/ci.yaml`, or of `.chainguard/ci/env/default.yaml` in the directory layout:

```yaml {title=".chainguard/ci.yaml"}
version: 1
requested_checks_agent: comment
environment:
  packages: [go]
checks:
  # ...
```

| Value | What the agent does |
| ----- | ------------------- |
| `off` (default) | Nothing. |
| `comment` | Comments with the checks it would request and the label for each. To run one, a person adds its label. |
| `agent` | Adds a `ci/run:[[CHECK]]` label for each check it picks, and comments with its reasons. |

Start with `comment` to see what the agent picks before you let it add labels. Chainguard Checks reads the setting from the tip of the pull request's base branch, so it takes effect after the pull request that sets it merges.

The agent runs when a pull request is opened or reopened, gets new commits, is marked ready for review, or changes its base branch. It skips drafts and closed pull requests, and answers once for each commit and base branch.

The agent picks checks by their `description` and their [`docs`](/chainguard/checks/configuration/#describe-a-check) file. For a check that already exists on the base branch, it reads both from the base branch, so a pull request can't rewrite them to get a check picked. Write each description to say what the check covers and when it's worth running. The agent rarely picks a check without a description, so give `when.changed` checks a `description` too.

### What the agent shows on the pull request

The Chainguard App keeps one **Requested checks** comment on the pull request and edits it after each push. The comment lists each check that the agent picked, with its label and a one-sentence reason, then a collapsed list of the requestable checks it didn't pick. The agent doesn't comment when every requestable check already runs.

Labels that the agent adds work the same way as labels a person adds, as described in [Run a check on request](#run-a-check-on-request). The agent never removes a label, and doesn't add back a label that someone removed. To stop a check that the agent requested from running, remove its label. The change takes effect from the next push. The agent only adds checks, so it can't make a failing summary check pass.

### What the agent reads {#what-the-agent-reads}

The agent is off unless your base branch sets `requested_checks_agent` to `comment` or `agent`. When it's on, each time the agent runs, Chainguard Checks sends the following to an Anthropic Claude model that Chainguard runs on Google Cloud Vertex AI:

- The repository's name.
- The pull request's title and description.
- The changed files, with the number of lines added and removed in each.
- Each requestable check's name, `when.changed` patterns, `description`, and `docs` file.

The model can also read a changed file's diff and any file at the pull request's head commit, up to 15 reads each time. Chainguard Checks marks the pull request's title, description, and files as untrusted input for the model, and accepts only picks from the requestable checks. The agent's GitHub access is limited to reading the repository's contents and writing labels and comments on pull requests. It runs on pull requests from forks as well as on pull requests from branches.

Before you turn on the agent, review the terms that Chainguard Checks is offered under, including the [Code Analysis Terms](https://www.chainguard.dev/legal/code-analysis-terms).

## Run checks after merging {#run-checks-after-merging}

Checks with `trigger: postsubmit` run after changes merge into your default branch. Chainguard Checks waits about a minute after a push, and then starts one run on the branch's latest commit. Changes that merge within that minute share the run, so the commits before the latest one don't get runs of their own. The results appear on the commit as **Chainguard Checks (postsubmit)**, with per-check results named `postsubmit / [[FILE]] / [[CHECK]]`, as described in [How results appear](#how-results-appear).

For a run after merging, `when.changed` sees every change since the commit that the previous run after merging tested, so a run that several changes share selects the checks for all of them. If there's no previous run, or a force push removed the commit it tested, `when.changed` compares the latest commit with its first parent. If more than 50 commits arrive on the default branch between runs, not counting the commits that a merge commit brings in, the summary check fails with **Run creation failed**.

A commit has no labels, so a check with `when: {requested: true}` never runs after merging, and one that also has only `trigger: postsubmit` never runs at all. To run that work on merged code, define a separate postsubmit check without `requested`.

Use postsubmit checks for work that should run on merged code rather than on each pull request, such as a slow integration suite. A pull request can't fail because of a postsubmit check, so if a postsubmit check fails, fix it in a new pull request.
