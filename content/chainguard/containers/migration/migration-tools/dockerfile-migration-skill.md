---
title: "Migrate a Dockerfile with your coding agent"
linktitle: "Dockerfile migration skill"
description: "Install Chainguard's Dockerfile migration skill in your coding agent and use it to move a Dockerfile onto Chainguard container images, with builds and checks that compare the result against your original image."
type: "article"
date: 2026-12-29T00:08:21+00:00
lastmod: 2026-12-29T00:43:04+00:00
draft: false
tags: ["Chainguard Containers", "Migration", "Agent Skills"]
images: []
menu:
  docs:
    parent: "migration"
weight: 8
toc: true
---

The `guardener-dockerfile-migration` skill migrates a Dockerfile onto Chainguard container images from inside your own coding agent. Your agent does the work on your machine with the model you already use.

During a migration, the agent does the following:

- Translates the Dockerfile layer by layer.
- Builds the original image and the migrated image with Docker.
- Compares the packages, files, and configuration of the two images.
- Runs functional checks on the migrated image.
- Writes a migration report.

The skill follows the same method as [Guardener Dockerfile migration](/chainguard/guardener/dockerfile-migration/). With Guardener, you run `chainctl agent dockerfile`, and a model that Chainguard hosts translates the Dockerfile. With the skill, your own coding agent translates it. Use the skill when your organization requires migrations to run in a coding agent that it has approved.

To see which images a repository uses before you migrate, run [`chainctl images discover`](/chainguard/containers/migration/migration-tools/images-discover/). To convert a Dockerfile without building it, use the [Dockerfile Converter](/chainguard/containers/migration/migration-tools/dockerfile-conversion/).

## Prerequisites

Before you begin, you need the following:

- A coding agent that loads agent skills and can run shell commands, such as Claude Code.
- `git`, to download the skill.
- Docker with a running daemon. The skill doesn't support Podman.
- `chainctl` [installed](/platform/chainctl-usage/how-to-install-chainctl/) and authenticated with `chainctl auth login`. The skill uses `chainctl` to list your organizations and to look up image tags and digests.
- A Dockerfile whose image builds on your machine today. The skill builds the original image first and compares the migration against it. If the original doesn't build, the skill stops.
- If you pull images through your own registry, a `docker login` session for that registry.

The following tools are optional:

- `timeout`, from GNU coreutils or BusyBox. On macOS, `brew install coreutils` provides it as `gtimeout`. Without it, builds run with no time limit.
- [`syft`](https://github.com/anchore/syft#installation). Without it, the skill compares images with a scanner container.

The skill doesn't install any of these tools. Its first step checks for each one and reports what's missing.

## Install the skill

The skill is in the public [`chainguard-dev/cg-skills`](https://github.com/chainguard-dev/cg-skills) repository. To install it, clone the repository and copy the skill's directory into your coding agent's skills directory.

1. Clone the repository:

   ```shell
   git clone https://github.com/chainguard-dev/cg-skills
   ```

1. From the root of the repository that holds your Dockerfile, copy the skill into your agent's skills directory. For Claude Code, that directory is `.claude/skills`:

   ```shell
   mkdir -p .claude/skills
   cp -R PATH_TO_CLONE/skills/guardener-dockerfile-migration .claude/skills/
   ```

   Replace `PATH_TO_CLONE` with the path to your clone of `cg-skills`. To make the skill available in every project, copy it into `~/.claude/skills` instead.

1. Start a new session in your coding agent so that it loads the skill.

The copied directory holds every instruction and script that the skill gives your agent, so you can review them before you run a migration.

### Host the skill inside your organization

If your organization reviews agent skills before engineers use them, or doesn't allow access to GitHub, copy the skill's directory into an internal Git repository or your own registry. Your engineers can then install the skill from there.

To record which version you copied, note the commit of your clone:

```shell
git -C PATH_TO_CLONE rev-parse HEAD
```

## Migrate a Dockerfile

A run can take from a few minutes to more than half an hour for one Dockerfile.

1. Open the repository that contains the Dockerfile in your coding agent.

1. Ask the agent to migrate the Dockerfile:

   ```text
   Migrate the Dockerfile in this repository to Chainguard container images.
   ```

1. Read the agent's summary of what the build fetches and runs, and then confirm the first build. The agent asks for this confirmation on every run.

1. Answer the agent's questions. It asks them together, in one message:

   - **Organization**: The Chainguard organization to pull images from. If your identity can access one organization, the agent uses it. If it can access more than one, the agent lists them and asks you to choose. If your identity can access none, the agent uses the free tier of images at `cgr.dev/chainguard`.
   - **Registry**: The prefix of a registry you pull Chainguard images through, if you have one.
   - **FIPS**: Whether you need FIPS images.
   - **Probes**: Whether the agent starts the migrated container and sends it an HTTP request.
   - **Digest pinning**: Whether to pin each `FROM` line to an image digest.

1. Wait for the builds to finish, and then review the files that the agent wrote.

The agent offers to save your answers to `~/.config/chainguard/dockerfile-migration-preferences.md` for later migrations. It writes the file only after you confirm.

## Read the results

The agent leaves your original Dockerfile unchanged. When the migrated image passes every check, the agent writes two files beside the original:

- `Dockerfile.chainguard`: The migrated Dockerfile.
- `migration-report.md`: What changed and why.

The agent then offers to replace the original with the migrated file. It makes the swap only after you confirm.

When a check fails, the agent writes the draft as `Dockerfile.chainguard.unverified` and explains in the report which checks failed. It doesn't offer a swap.

The report has the following sections:

- **Summary**: Whether the migration is verified, the original and migrated base images, and the build command.
- **Layer-by-Layer Changes**: Each instruction that changed, with the reason.
- **Package Changes**: Packages that the migration added, renamed, or dropped.
- **Config Differences**: Differences in user, environment, entrypoint, command, and other image settings.
- **Functional Tests**: Each check and its result.
- **Warnings**: Images that came from a different registry than the one you asked for, and the digest that each `FROM` line resolved to.
- **What Was Not Tested**: Behavior that the checks didn't cover.

### Runtime versions

When your organization's registry has a tag for the version your Dockerfile pins, the migration keeps that version. The free tier provides only the `latest` and `latest-dev` tags for most images. If you migrate onto free tier images and the `latest` image carries a different version from your pin, the agent asks you to choose one of the following options:

- Use the `latest` image and accept the version change.
- Use `wolfi-base` and install the versioned package, which keeps your version.

## Review the migration before you merge

The skill's checks confirm that the migrated image builds and that key files and binaries are present. If you allow it, they also confirm that the container starts and answers one HTTP request. They don't cover how you deploy the service. Before you replace your Dockerfile, check the following:

- **Ports below 1024**: Most Chainguard container images run as a non-root user. If your service listens on a port below 1024, start the migrated container with the settings your cluster uses, or move the service to a higher port.
- **Services that start as root**: Some images start as root so that an entrypoint script can change the ownership of a mounted volume and then drop privileges. The migration changes the image to start as a non-root user. Start the migrated container with the volumes you mount in production.
- **Entrypoint and startup scripts**: The skill reads your Dockerfile. It doesn't read the scripts that the image runs when it starts. If a script needs a shell, `bash`, or a tool from your original base image, confirm that the migrated image has it.
- **Dropped packages**: The report's Package Changes section lists every package that the migration dropped. Confirm that your service doesn't need them.
- **Certificates and trust stores**: If your Dockerfile adds or removes certificate authorities, or changes a Java trust store, compare the trust stores in the two images.
- **Files beside your Dockerfile**: The agent writes `Dockerfile.chainguard` and `migration-report.md` next to your Dockerfile. If your build copies that directory into the image, add both files to `.dockerignore`.
- **Your tests**: Run your application's test suite against the migrated image.

## Pull through your own registry

If you give the agent a registry prefix, it writes `FROM` lines that use that prefix. For an image your registry doesn't have, the agent uses your organization's registry at `cgr.dev`. For `wolfi-base`, `static`, and `glibc-dynamic`, it can use the free tier of images at `cgr.dev/chainguard`. The report's Warnings section names every image that came from somewhere other than your registry.

If a pull fails, the agent reports the error and stops. It doesn't switch to another registry to make the pull work. If your network blocks `cgr.dev`, confirm that your registry has every image the Dockerfile needs before you start.

## Limitations

The skill has the following limits:

- It migrates one Dockerfile in each run.
- It leaves package installs in the Dockerfile. It doesn't create a customized image with [Custom Assembly](/chainguard/containers/custom-assembly/overview/).
- It doesn't run your application's test suite. Its checks run key binaries, confirm that files exist, and, if you allow it, start the container and send one HTTP request.
- It doesn't migrate GitHub Actions workflows, Helm charts, Kubernetes manifests, or apko and melange builds.
- It doesn't change language dependencies that `pip`, `npm`, or `mvn` install. For those, see [Chainguard Libraries](/chainguard/libraries/introduction/overview/).
- It needs a person to confirm the first build and the final file swap. An agent that runs unattended stops after it writes the report.

## Learn more

- [Overview of migrating to Chainguard Containers](/chainguard/containers/migration/migrations-overview/)
- [Migrating Dockerfiles to Chainguard Containers](/chainguard/containers/migration/migrating-to-chainguard-images/)
- [Guardener Dockerfile migration](/chainguard/guardener/dockerfile-migration/)
- [Chainguard Agent Skills overview](/chainguard/agent-skills/overview/)
