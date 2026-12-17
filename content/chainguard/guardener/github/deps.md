---
title: "Keep dependencies up to date with the dependency management agent"
linktitle: "Dependency management agent"
description: "Configure the dependency management agent to open pull requests on a schedule that update a repository's dependencies, build and test the changes, and respond to review comments and failing checks."
type: "article"
date: 2026-12-16T00:00:00+00:00
lastmod: 2026-12-17T17:32:04+00:00
draft: true
tags: ["GitHub", "Chainguard Checks", "Dependencies"]
images: []
menu:
  docs:
    parent: "guardener-github"
weight: 52
toc: true
---

The dependency management agent keeps a repository's dependencies up to date. On a schedule you set, the AI agent finds available updates, applies them with each ecosystem's own tools, builds and tests the result, fixes what the updates break, and opens a pull request. It then keeps working on that pull request: it answers review comments, fixes failing checks, and resolves merge conflicts until you merge or close it.

The agent works in a microVM built from an environment file in your repository. The file uses the [Chainguard Checks](/chainguard/checks/overview/) environment format, but you don't need to use Chainguard Checks: with only an environment file, Chainguard Checks runs nothing on your pull requests, and your existing continuous integration (CI) keeps running on the agent's pull requests.

{{< beta feature="The dependency management agent" enroll="true" >}}

On public repositories, the agent is free on every plan. On private repositories, it's available on the Team and Enterprise plans.

## Prerequisites

The agent runs on Chainguard Checks, so your Chainguard organization needs Checks turned on and the Checks terms accepted. Someone with the `owner` or `limited_owner` role in your Chainguard organization does this once:

1. [Update `chainctl`](/get-started/checks-and-workspaces/set-up/#install-or-update-chainctl) to the latest release.
1. Turn on Checks and link the GitHub organization that owns your repositories, replacing `[[ORGANIZATION]]` with your Chainguard organization's name and `[[GITHUB_ORGANIZATION]]` with the GitHub organization's login:

   ```shell
   chainctl develop init --parent [[ORGANIZATION]] --github-org [[GITHUB_ORGANIZATION]]
   ```

   The command asks you to accept the terms that Checks and Workspaces are offered under, and links the GitHub organization to your Chainguard organization. If the Chainguard App isn't installed on the GitHub organization, the command offers to open the page that installs it. Install the app with access to the repositories you want updated, and then let the command continue. For details, refer to [Sign up with chainctl develop init](/get-started/checks-and-workspaces/set-up/#sign-up-with-chainctl-develop-init).

   If your organization already has Checks turned on, accept the Checks terms instead:

   ```shell
   chainctl checks accept-terms --parent [[ORGANIZATION]]
   ```

   This accepts the Code Analysis Terms and the Master Service and License Agreement. If they're already accepted, the command says so and changes nothing. For more, refer to [`chainctl checks accept-terms`](/chainguard/checks/chainctl-checks-reference/#chainctl-checks-accept-terms).
1. Ask your Chainguard account team to turn on the dependency management agent for your GitHub organization.

Also make sure that:

- You can commit to the repository's default branch.
- The repository's branch protection rules don't require signed commits. The agent's commits are unsigned, so it doesn't support those repositories yet.

Unlike Container Image Migration, the agent doesn't use the [repository visibility scope](/chainguard/guardener/github/app-connections/#repository-visibility-scope). Your plan decides whether it runs on private repositories.

## Set up the dependency management agent

You turn on the agent for a repository with two files on its default branch: `.chainguard/deps.yaml`, which says what to update and when, and an environment file, which gives the agent its toolchain.

1. Create `.chainguard/deps.yaml`. The following example updates the repository's dependencies every Monday at 09:00 UTC:

   ```yaml {title=".chainguard/deps.yaml"}
   version: 1
   updates:
     - name: dependencies
       schedule: "0 9 * * 1"
       merge: manual
       prompt: |
         Update dependencies to their latest minor and patch versions.
         Prefer releases that are at least 7 days old.
         Keep the language and runtime versions as they are.
         Keep lockfiles consistent with their manifests.
         Build and test the project as described in README.md.
   ```

   For every key, refer to [The deps.yaml file](#the-depsyaml-file).

1. If the repository doesn't have one, create `.chainguard/ci/env/default.yaml` with the packages that your project needs to build and test. For a Go project, the file might look like the following:

   ```yaml {title=".chainguard/ci/env/default.yaml"}
   version: 1
   environment:
     packages: [go-1.27~1.27.3]
   ```

   The agent's VM has only the packages that the environment lists, so include every tool that your build and tests run. For the package syntax, refer to [Environment](/chainguard/checks/configuration/#environment) in the Chainguard Checks configuration reference. To use a different environment file, set the entry's [`environment`](#the-depsyaml-file) key. An environment file without check files declares no checks, so Chainguard Checks runs nothing on the repository's pull requests.

1. Commit both files to the default branch.

The first run starts after the schedule next fires. Runs wait in a queue, so a run can start later than its scheduled time.

## Write the prompt

The prompt is where you tell the agent how your project works and which updates you want. The agent reads the repository, but a prompt that names your real build and test commands saves it from guessing. A good prompt covers the following:

- The commands that build and test the project, or the file that describes them.
- Which updates to make, such as minor and patch versions only, or releases older than a set number of days.
- What to leave alone, such as a dependency pinned for a known reason.

The agent is most cautious with the dependencies lowest in your stack: language, runtime, and toolchain versions. It updates one of those only when the prompt asks it to. A comment on the pull request can't make it update one. When it does update a runtime version, it changes every place that the repository pins that version, including the packages in your `.chainguard/ci/` environment files, then installs the new version in its VM and tests on it.

A prompt guides the agent; it doesn't limit what the agent can change. Review every pull request before you merge it.

## The deps.yaml file

The agent reads `.chainguard/deps.yaml` only from the tip of the repository's default branch, so a change to the file takes effect after it merges. It doesn't read an organization-level `deps.yaml` from the `.github` repository. The file holds one YAML document of at most 64 KiB, with the following top-level keys:

| Key | Required | Description |
| --- | --- | --- |
| `version` | Yes | The format version. Must be `1`. |
| `updates` | Yes | A list of 1 to 50 entries. Each entry has its own schedule, branch, and pull request. |

Each entry in `updates` takes the following keys:

| Key | Required | Description |
| --- | --- | --- |
| `schedule` | Yes | When the entry runs, as a five-field cron expression, such as `"0 9 * * 1"` for 09:00 every Monday, or a descriptor: `@hourly`, `@daily`, `@weekly`, `@monthly`, or `@yearly`. Schedules use UTC unless a `TZ=` or `CRON_TZ=` prefix names an IANA time zone, such as `"CRON_TZ=America/New_York 0 9 * * 1"`. The agent rejects `@every` intervals and unknown time zones. |
| `name` | When there are two or more entries | The entry's name, which also names its branch, `chainguard/deps/[[NAME]]`. Use up to 63 lowercase letters, digits, hyphens, and underscores, starting with a letter or digit. Each name must be unique. A file with one entry and no name uses `rollup`. |
| `paths` | No | Up to 50 glob patterns for the manifests that the entry updates, such as `web/package.json`. An entry without `paths` covers every manifest that earlier entries don't list, so only the last entry can leave it out. The agent treats `paths` as guidance, not as a limit. |
| `environment` | No | The environment the agent's VM uses. Give a name, such as `go`, for `.chainguard/ci/env/go.yaml`, or the path of a check file under `.chainguard/ci/`, such as `.chainguard/ci/api.yaml`, to use that check's environment. The default is `.chainguard/ci/env/default.yaml`. |
| `prompt` | No | Instructions for the agent, up to 16 KiB. It's the only way to have the agent update a language, runtime, or toolchain version. Refer to [Write the prompt](#write-the-prompt). |
| `merge` | No | `manual` (default) leaves merging to you. `auto` turns on GitHub's auto-merge for the pull request, so it merges once it meets the repository's branch protection rules. The repository must allow auto-merge. |
| `egress` | No | Up to 50 more hosts that the agent can reach during this entry's runs, in the form that a check's [`network.egress`](/chainguard/checks/configuration/#network-access) uses. The agent gets network access to these hosts, but no credentials for them. |

The agent rejects a file with an unknown key, rather than ignoring the key.

### Split updates into several entries

Use more than one entry when parts of the repository need different schedules, toolchains, or instructions. For example, a repository with a Node.js front end and a Go back end might update each on its own day, with its own environment:

```yaml {title=".chainguard/deps.yaml"}
version: 1
updates:
  - name: frontend
    schedule: "0 9 * * 1"
    paths: ["web/package.json", "web/package-lock.json"]
    environment: node
    prompt: |
      Update npm dependencies to their latest minor and patch versions.
      Run `npm ci` and `npm test` in the web directory.
  - name: backend
    schedule: "0 9 * * 2"
    environment: go
    prompt: |
      Update Go modules to their latest minor and patch versions.
      Run `go build ./...` and `go test ./...`.
```

This file needs `.chainguard/ci/env/node.yaml` and `.chainguard/ci/env/go.yaml`. The `backend` entry has no `paths`, so it covers every manifest that `frontend` doesn't list.

## How a run works

The dependency management agent checks each repository about once an hour and queues each entry whose schedule has fired, so a run can start later than its scheduled time. Each run does the following:

1. Starts a VM from the entry's environment at the tip of the default branch.
1. Runs the agent, which finds and applies updates, builds and tests the project, and fixes what the updates break. The agent can take up to three rounds of work, and a run has a two-hour limit.
1. Pushes the agent's commits to the entry's branch, `chainguard/deps/[[NAME]]`, and opens a pull request.

The pull request description lists the updates. It opens ready for review when the agent judges it ready, and as a draft otherwise. If the agent changes nothing, no pull request opens.

If a run reaches its time limit after the agent commits, the run still pushes what the agent committed, opens the pull request as a draft, and says in the description that the run stopped early.

Each entry has at most one open pull request. While it's open, scheduled runs for that entry don't start; the agent keeps working on the open pull request instead.

The agent isn't limited to a list of ecosystems. It uses each ecosystem's own tools, so it works best when the entry's environment includes every tool that the project needs to build and test.

## Work with the pull request

The agent responds on its open pull requests. Each of the following starts a new turn of work:

- A comment or review from someone with write access to the repository. An approving review doesn't start a turn.
- Checks that fail on a commit the agent made. After the agent has answered five sets of failures on a pull request, it leaves further failures to you.
- A merge conflict with the default branch. The agent notices one within about an hour.
- Checks that all pass on a draft the agent opened. The agent checks whether the pull request is ready and marks it ready for review if it is.

Each turn ends with one reply on the pull request that says what the agent did. When a turn pushes commits, the agent also rewrites the pull request's title and description to match.

The agent adds commits on top of the branch. It rebases or merges the default branch only when you ask it to or when the pull request has a conflict.

After you approve a pull request, the agent doesn't push to it on its own for failing checks. To resolve a merge conflict, it first dismisses your approval, so you can review the resolution. If you ask for a change after approving, the agent makes it and warns that the push might dismiss your approval or need a fresh one, depending on your branch protection rules.

The agent doesn't change `.chainguard/deps.yaml` unless you ask it to in a comment. Changes to that file take effect only after they merge to the default branch.

## Stop the dependency management agent

To stop an entry, remove it from `.chainguard/deps.yaml`. To stop the agent for the repository, delete the file. Either change takes effect after it merges to the default branch.

Closing a pull request without merging it doesn't stop the entry. The next scheduled run proposes the updates again.

## Network access

The agent's VM can reach the following hosts:

| For | Hosts |
| --- | --- |
| Go modules | `proxy.golang.org`, `sum.golang.org`, `storage.googleapis.com` |
| Rust crates | `crates.io`, `index.crates.io`, `static.crates.io` |
| npm packages | `registry.npmjs.org` |
| Python packages | `pypi.org`, `files.pythonhosted.org` |
| Ruby gems | `rubygems.org`, `index.rubygems.org` |
| Maven and Gradle | `repo.maven.apache.org`, `repo1.maven.org`, `plugins.gradle.org`, `services.gradle.org` |
| NuGet packages | `api.nuget.org` |
| GitHub Actions versions | `github.com`, `api.github.com` |
| Terraform providers | `registry.terraform.io`, `releases.hashicorp.com`, and `release-assets.githubusercontent.com` for providers from publishers other than HashiCorp |
| APK packages, from Chainguard's public repositories and your organization's Private APK Repository | `apk.cgr.dev` and the storage host it redirects to |
| Your own hosts | Every host in the entry's [`egress`](#the-depsyaml-file) key, and every host that a check on the default branch lists in its [`network.egress`](/chainguard/checks/configuration/#network-access) |

Every entry reaches the hosts in the table, whatever its environment. To let the agent reach another host, list it in the entry's `egress` key, or add it to the `network.egress` of a check on the default branch. The agent gets no credentials for the hosts that you add. The pull request's **Network** section lists the hosts beyond those in the table that the agent reached, and the hosts it tried to reach and was refused.

## Security considerations

The dependency management agent works like a teammate who pushes branches to your repository. Before you turn it on, review the following:

- **Your workflows run on its branches.** Pushing a deps branch runs the repository's GitHub Actions workflows with the repository's secrets, as a teammate's branch would. The agent doesn't prove a change safe before it pushes it.
- **It can change workflows and Checks configuration.** The agent can change files under `.github/` and `.chainguard/`, like any other files. A deps branch can therefore carry workflow changes that run with your secrets once pushed, and changes to the checks that judge it. Review these changes before you merge.
- **Its commits are unsigned.** The agent commits as the Chainguard App's bot account.
- **Code it runs can reach the network.** Code that the agent runs, such as a dependency's build script, could send the repository's contents, or your organization's entitled packages, to any host in [Network access](#network-access).
- **A person reviews every merge.** Unless an entry sets `merge: auto`, nothing merges without a person. With `merge: auto`, your branch protection rules decide when the pull request merges, so require the reviews you need there.

## Troubleshooting

| Problem | What to check |
| --- | --- |
| No pull request opens. | Runs wait in a queue, so allow time after the schedule fires. Check that `.chainguard/deps.yaml` is on the default branch. Then update `chainctl`, because older releases don't check `deps.yaml`, and run `chainctl checks validate .` from the repository's directory. It reports errors in `deps.yaml`, such as an unknown key or an entry out of order, and an entry whose environment file doesn't exist. If there's nothing to update, no pull request opens. |
| A pull request stays a draft. | Read the pull request description, which lists what still fails. The run might have stopped early, or the agent couldn't build or test in its VM, for example because it couldn't reach a host. Check the **Network** section for refused hosts. |
| The push fails with a ruleset error. | A repository or organization ruleset declined the push. The agent reports this once and doesn't retry. Change the ruleset to allow the Chainguard App to push to `chainguard/deps/*` branches. |
| The agent doesn't answer a comment. | Only comments from people with write access start a turn, and an approving review doesn't. |

## Next steps

- [Chainguard Checks configuration reference](/chainguard/checks/configuration/), for environment files and network access.
- [Configuring Guardener](/chainguard/guardener/github/configuration/), for the other features that the `.chainguard/` directory turns on.
