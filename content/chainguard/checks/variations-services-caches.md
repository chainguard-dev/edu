---
title: "Variations, inputs, services, and caches in Chainguard Checks"
linktitle: "Variations, services, and caches"
description: "Run a Chainguard Checks check once per variation, pass files between checks, check out another repository, start services such as a database or Docker, run checks as another user, and reuse files from earlier runs with caches."
type: "article"
date: 2026-10-12T00:00:00+00:00
lastmod: 2026-12-31T01:40:00+00:00
draft: false
tags: ["Chainguard Checks", "Configuration", "Reference"]
images: []
menu:
  docs:
    parent: "checks"
toc: true
weight: 32
---

Most checks need only the keys that the [Chainguard Checks configuration reference](/chainguard/checks/configuration/) describes. This page describes the keys for checks that need more: running a check once for each of several variations, passing files between checks, starting services such as a database or Docker, running as an unprivileged account, and reusing build output from earlier runs.

## Run a check once per variation {#run-a-check-once-per-variation}

The `foreach` key runs a check once for each entry in a list, each in its own VM. All of a check's variations report as one GitHub check. For example, this check runs three variations, two at a time:

```yaml
checks:
  test:
    script: go test -tags "$TAGS" ./...
    vars:
      TAGS: unit
    network:
      egress: [proxy.golang.org, sum.golang.org]
    parallelism: 2
    foreach:
      - name: api
        workdir: api
      - name: api-integration
        workdir: api
        vars:
          TAGS: integration
        timeout: 30m
      - name: cli
        workdir: cli
        resources: medium
```

The `parallelism` key sets how many variations can run at once. Each entry can set the following keys. Any other key, such as `cmd` or `needs`, makes the configuration invalid.

| Key | Description |
| --- | ----------- |
| `name` | The variation's name. Every entry's name must be different. |
| `vars` | Variables that override the check's `vars` with the same names. Each value can be up to 1,024 bytes. |
| `workdir` | The directory to run in, in place of the check's `workdir`. |
| `resources` | The resource class, in place of the check's. |
| `timeout` | The time limit, in place of the check's. |
| `when` | Conditions for the variation, which apply after the check's own `when`. They can't use `requested`. |
| `network` | An `egress` list that replaces the check's for this variation. It can list only hosts that the check's `egress` allows, and `egress: []` gives the variation no network access. Without it, the variation uses the check's `network`. |

An entry's values reach the check's commands only as environment variables and as the working directory. A `cmd` doesn't expand variables, so read them in a `script`, as in the example. An entry without a `name` is named after its `vars` values, sorted by variable name and joined with `-`. Set `name` when a value has characters that a name can't have, such as `:`, `=`, or `@`, or when it doesn't start and end with a letter or digit. `foreach: []` runs no variation.

### Compute variations during a run {#compute-variations-during-a-run}

To compute the variations during the run, such as one for each module in your repository, define a planner under the top-level `plans` key and set the check's `foreach` to `plans.[[NAME]]`:

```yaml {title=".chainguard/ci.yaml"}
version: 1
environment:
  packages: [go]
plans:
  modules:
    environment:
      packages: [bash, git]
    cmd: ./ci/list-modules.sh
checks:
  test:
    foreach: plans.modules
    cmd: go test ./...
    network:
      egress: [proxy.golang.org, sum.golang.org]
```

The planner runs once, before the checks that use it, and writes its variations as JSON to the file that the `CG_PLAN` environment variable names. Each variation can have the same keys as a `foreach` entry, except that its `when` can hold only `changed`. For example, `ci/list-modules.sh` could write the following:

```json
[{"name": "api", "workdir": "api"}, {"name": "cli", "workdir": "cli"}]
```

A planner works as follows:

- It needs its own `environment` and a `cmd`, and can have a `network`. Its environment can't name caches. Without `network`, it has no network access.
- It runs in a VM with your repository, with `CHAINGUARD_BASE_REVISION` set the same way as for a check, and can run for up to five minutes.
- It can write a JSON array of variations, or an object of named arrays, such as `{"unit": [...], "integration": [...]}`. A check uses one array with `foreach: plans.[[NAME]].[[GROUP]]`, such as `plans.modules.unit`.
- A variation's `network` can only narrow the check's, as for a `foreach` entry.
- A variation without a `name` is named `shard-1`, `shard-2`, and so on. An empty array runs no variation of the check.
- Its output can be up to 2 MiB, with up to 1,000 variations across all arrays and names up to 128 bytes. If the planner fails or writes output that breaks these rules, the checks that use it don't run and report a failed dependency. If every check that uses it is advisory, a failed planner doesn't block merging.
- A check can use a planner only from the same file. Planner names use letters, digits, `_`, and `-`, start with a letter, and can be up to 128 characters.

## Inputs and outputs {#inputs-and-outputs}

A check can save a directory with `outputs`, for later checks in the same run to read and for you to download, and add files to its VM with `inputs`, either from another check's output or from another repository.

### Pass files between checks {#pass-files-between-checks}

To pass files from one check to another, declare an output on the check that writes them, and an input with `from` on the check that reads them:

```yaml
checks:
  build:
    cmd: go build -o out/ ./cmd/...
    outputs:
      bin:
        path: out
    network:
      egress: [proxy.golang.org, sum.golang.org]
  smoke:
    cmd: bin/app --version
    inputs:
      - path: bin
        from: {check: build, output: bin}
```

In this example, `build` writes its binaries to `out/`, and `smoke` runs one of them from `bin/` after `build` passes. Inputs and outputs work as follows:

- An output's `path` is a directory relative to the repository's root. It starts empty, and your repository must not have files at that path, or the run fails.
- After the producing check passes, the consuming check gets a read-only copy of the output at its input's `path`.
- `from` works like `needs`: the producing check must be in the same file and run on every trigger that the consuming check runs on, and the consuming check waits for it and doesn't run if it fails. The same limits as for `needs` apply, as described in [Advisory checks](/chainguard/checks/configuration/#advisory-checks) and [Triggers](/chainguard/checks/configuration/#triggers).
- If the producing check has `foreach` variations, the input holds one subdirectory for each variation, named after the variation, with `/` written as `%2F`.
- A check that [runs as another user](#run-as-another-user) can't declare outputs.
- A check can declare up to 32 outputs and read up to 32 outputs of other checks. Each output can hold up to 10,000 files and directories and 64 MiB. To pass more, [split the files across outputs](#split-large-outputs). Output names can't contain `.` or `/`, and inputs and outputs can't overlap each other or `.git`.

#### Split large outputs {#split-large-outputs}

The limit of 10,000 files and directories and 64 MiB applies to each output, not to the check. To pass more than that, write the files to several directories and declare an output for each:

```yaml
checks:
  build:
    script: |
      make server web
      cp -r build/server/. out-server/
      cp -r build/web/. out-web/
    outputs:
      server:
        path: out-server
      web:
        path: out-web
  package:
    cmd: make package
    inputs:
      - path: server
        from: {check: build, output: server}
      - path: web
        from: {check: build, output: web}
```

Limits also apply to the check that reads the outputs:

- Each output that it reads can take up to 96 MiB, counting the output's files and the data that describes them, such as names and permissions.
- All the outputs that it reads can take up to 1 GiB together, counted the same way. If two inputs read the same output, it counts twice.

A check that goes over either limit fails before its VM starts. With `foreach`, each variation writes its own copy of an output, so the 64 MiB limit applies to each variation, and every variation's output counts toward the 1 GiB. If the files don't fit, do the work that needs them in the check that produces them.

### Download a check's outputs {#download-a-checks-outputs}

You can download a check's outputs with `chainctl`, whether or not another check reads them. A check whose commands fail, or that reaches its `timeout`, saves its outputs too, with whatever its commands wrote, so you can use an output for a test report. For example, this check saves a coverage profile even when a test fails:

```yaml
checks:
  test:
    cmd: go test -coverprofile=reports/coverage.out ./...
    outputs:
      reports:
        path: reports
    network:
      egress: [proxy.golang.org, sum.golang.org]
```

To download the output to a new `reports` directory on your computer, name the check and the output. Replace `[[OWNER]]/[[REPO]]#[[NUMBER]]` with the pull request, and `[[ORGANIZATION]]` with the name of your Chainguard organization:

```shell
chainctl checks outputs "[[OWNER]]/[[REPO]]#[[NUMBER]]" --check test --download reports --parent [[ORGANIZATION]]
```

To list a check's outputs instead, leave out `--download`. For the other flags, refer to [chainctl checks outputs](/chainguard/checks/chainctl-checks-reference/#chainctl-checks-outputs).

Saved outputs work as follows:

- Anyone who can read your organization's runs and logs can download their outputs, so don't write secrets to an output. For the roles, refer to [Access and organization](/chainguard/checks/chainctl-checks-reference/#access-and-organization).
- The outputs of a check that doesn't pass are only for download. A check that reads them with `from` still doesn't run.
- A check that's canceled, or that stops for a reason other than its commands or its `timeout`, saves no outputs.
- If Chainguard Checks can't save an output, for example because it's over the [size limits](#pass-files-between-checks), a check that would have passed doesn't pass. A check that failed keeps its original result and has no outputs.
- Chainguard Checks keeps an output for at least 90 days after the check saves it. Don't rely on an output after that. To keep files longer, download them or [upload them to your own bucket](/chainguard/checks/examples/#upload-a-test-report-to-your-own-bucket).

### Check out another repository {#check-out-another-repository}

To add another repository's files to a check's VM, use an input with `git`:

```yaml
checks:
  integration:
    cmd: go test ./integration/...
    inputs:
      - path: fixtures
        git:
          repo: https://github.com/acme/fixtures
          ref: main
```

Chainguard Checks fetches the repository outside the VM, so the check doesn't need network access for it. The repository must be public, and `repo` must be an `https://github.com` URL. Chainguard Checks resolves `ref`, a branch, tag, or commit SHA, to a commit when it creates the run. Without `ref`, it uses the repository's default branch. The files arrive at `path` without a `.git` directory.

If the repository is private or the ref doesn't exist, the summary check shows **Run creation failed**. `chainctl checks validate` can't check either of these offline.

## Services {#services}

A service is a process, such as a database or the Docker daemon, that Chainguard Checks starts in a check's VM before the check's commands run. In the directory layout, define each service in `.chainguard/ci/services/[[NAME]]/[[NAME]].yaml`, with the script that starts it in the same directory:

```yaml {title=".chainguard/ci/services/postgres/postgres.yaml"}
version: 1
name: postgres
packages: [busybox, postgresql-18, postgresql-18-client, su-exec]
cmd: [sh, ./postgres.sh]
timeout: 60s
inputs:
  port:
    type: integer
    default: "5432"
    env: PGPORT
exports:
  PGHOST: 127.0.0.1
  PGUSER: postgres
```

The script starts the database, waits until it accepts connections, prints `::service-ready::`, and then waits on the database:

```shell {title=".chainguard/ci/services/postgres/postgres.sh"}
#!/bin/sh
set -eu
: "${PGDATA:=/tmp/postgres}"
: "${PGPORT:=5432}"
export PGDATA PGPORT
# PostgreSQL refuses to run as root, so run it as a postgres account.
if [ "$(id -u)" = 0 ]; then
  id postgres >/dev/null 2>&1 || adduser -S -D -H -s /bin/sh postgres
  mkdir -p "$PGDATA"
  chown postgres "$PGDATA"
  chmod 700 "$PGDATA"
  exec su-exec postgres sh "$0"
fi
if [ ! -f "$PGDATA/PG_VERSION" ]; then
  initdb --no-sync --pgdata="$PGDATA" --username=postgres --auth=trust --encoding=UTF8 --locale=C
fi
postgres -D "$PGDATA" -h 127.0.0.1 -p "$PGPORT" -k "$PGDATA" &
daemon=$!
trap 'kill "$daemon" 2>/dev/null || true' EXIT
trap 'exit 1' HUP INT TERM
until pg_isready -h 127.0.0.1 -p "$PGPORT" -U postgres >/dev/null 2>&1; do
  kill -0 "$daemon" 2>/dev/null || exit 1
  sleep 0.1
done
printf '\n::service-ready::\n'
wait "$daemon"
exit 1
```

A check uses the service by naming it in its environment's `services`:

```yaml {title=".chainguard/ci/db.yaml"}
version: 1
environment:
  packages: [go]
  services: [postgres]
checks:
  integration:
    cmd: go test ./db/...
    network:
      egress: [proxy.golang.org, sum.golang.org]
```

A service works as follows:

- Chainguard Checks adds the service's `packages` to the environment, and runs its `cmd` without a shell, from the directory of the file that defines it.
- The command must stay in the foreground, and print `::service-ready::` on a line of its own to standard output when the service is ready. The check's commands start after every service is ready.
- If a service isn't ready within its `timeout`, which defaults to one minute, or its command exits while the check runs, the check fails. Chainguard Checks never restarts a service.
- The service's output appears in the check's log.
- Connections to `127.0.0.1` stay inside the VM, so a check doesn't need a `network` entry to reach its services.
- `exports` become environment variables for the check's commands and the service. `inputs` turn values that a check passes with `with` into environment variables that only the service's command gets.
- A definition can be up to 64 KiB. Service names use lowercase letters, digits, and `-`, start with a letter, and can be up to 63 characters.

To run a service under another name, or to pass it inputs, use a mapping with `uses`, `name`, and `with`:

```yaml
environment:
  packages: [go]
  vars:
    PGPORT: "5433"
  services:
    - uses: postgres
      name: db
      with:
        port: "5433"
```

The `port` input sets `PGPORT` only for the service's command, so the environment's `vars` also sets `PGPORT` for the check's commands. Without that entry, the check's commands connect to the default port, 5432.

Services in `services/` need the directory layout. In the single-file layout, define a service inline, with the same keys as a definition file. Its command runs from the `.chainguard/` directory, which can hold only `.yaml` files, so keep its script elsewhere in your repository:

```yaml {title=".chainguard/ci.yaml"}
version: 1
environment:
  packages: [go]
  services:
    - name: postgres
      packages: [busybox, postgresql-18, postgresql-18-client, su-exec]
      cmd: [sh, ../ci/postgres.sh]
      exports:
        PGHOST: 127.0.0.1
        PGUSER: postgres
checks:
  integration:
    cmd: go test ./db/...
    network:
      egress: [proxy.golang.org, sum.golang.org]
```

### Run Docker {#run-docker}

To build images or run containers in a check, such as the service containers of a GitHub Actions job, run the Docker daemon as a service. In the directory layout, define it in `.chainguard/ci/services/docker/`:

```yaml {title=".chainguard/ci/services/docker/docker.yaml"}
version: 1
name: docker
packages: [busybox, docker, iptables]
cmd: [sh, ./docker.sh]
timeout: 5m
exports:
  DOCKER_HOST: unix:///var/run/docker.sock
```

The script starts the daemon, waits until it answers, and prints `::service-ready::`. It keeps Docker's data under `/var/lib/chainguard-microvm`, because Docker can't start containers from data that it keeps on the VM's root file system:

```shell {title=".chainguard/ci/services/docker/docker.sh"}
#!/bin/sh
set -eu
if [ "$(id -u)" != 0 ]; then
  echo "the docker service needs a check that runs as root" >&2
  exit 1
fi
dockerd --host=unix:///var/run/docker.sock \
  --data-root=/var/lib/chainguard-microvm/docker --storage-driver=overlay2 &
daemon=$!
trap 'kill "$daemon" 2>/dev/null || true' EXIT
trap 'exit 1' HUP INT TERM
until docker info >/dev/null 2>&1; do
  kill -0 "$daemon" 2>/dev/null || exit 1
  sleep 0.1
done
printf '\n::service-ready::\n'
wait "$daemon"
exit 1
```

A check that uses the service needs network access to each registry that it pulls images from. For images on `cgr.dev`, list `cgr.dev` and the host that serves its image data, as described in [Chainguard Containers third-party hosts](/chainguard/containers/registry/network-requirements/#chainguard-containers-third-party-hosts):

```yaml {title=".chainguard/ci/docker.yaml"}
version: 1
environment:
  services: [docker]
checks:
  containers:
    cmd: docker run --rm cgr.dev/chainguard/wolfi-base:latest echo hello
    network:
      egress:
        - cgr.dev
        - 9236a389bd48b984df91adc1bc924620.r2.cloudflarestorage.com
```

For images from another registry, such as Docker Hub, add its hosts, as described in [Find the hosts a check needs](/chainguard/checks/migrate-from-github-actions/#find-the-hosts-a-check-needs).

The Docker daemon needs root, so a check that uses the service must run as `root`, the default, and not as [another user](#run-as-another-user). A check that runs as `root` can still use [caches](#cache-types).

## Run as another user {#run-as-another-user}

By default, a check's commands run as `root`. To run them as an unprivileged account, set `user` to the account's name:

```yaml
checks:
  test:
    cmd: go test ./...
    user: build
```

Chainguard Checks creates the account with UID and GID 65532 and the home directory `/home/[[NAME]]`, and makes it the owner of `/work`. A name uses lowercase letters, digits, `_`, and `-`, starts with a lowercase letter or `_`, and can be up to 32 characters.

Don't use a name that the VM already has: `bin`, `daemon`, `adm`, `lp`, `sync`, `shutdown`, `halt`, `mail`, `news`, `uucp`, `operator`, `man`, `postmaster`, `cron`, `ftp`, `sshd`, or `nobody`. `chainctl checks validate` accepts these names, but the run refuses them. A check also fails to start if one of its packages creates an account with the same name.

The account owns `/work`, but not your repository's files and `.git` directory, so `git` refuses to work in `/work` because of their ownership. For a check that runs `git`, mark the repository as safe with Git's configuration variables:

```yaml
checks:
  test:
    cmd: go test ./...
    user: build
    vars:
      GIT_CONFIG_COUNT: "1"
      GIT_CONFIG_KEY_0: safe.directory
      GIT_CONFIG_VALUE_0: "*"
```

A check that runs as another user can't declare `outputs`, and can use a [cache](#caches) only if the account is `build`.

## Caches {#caches}

By default, each check starts with nothing from earlier runs, so a Go check compiles every package on every run, and every check downloads its dependencies again. A check can reuse files from earlier runs through caches that its environment names under `caches`.

### Cache types {#cache-types}

<span id="build-caches"></span>

Each key under `caches` is a cache type. During the beta, the following types store files from earlier runs:

| Type | What it stores | Packages it needs | Variables Chainguard Checks sets |
| ---- | -------------- | ----------------- | -------------------------------- |
| `gobuild` | Go build output | `go` or a `go-[[VERSION]]` package | `GOCACHE`, and `-count=1` added to `GOFLAGS` |
| `gomod` | Downloaded Go modules | `go` or a `go-[[VERSION]]` package | `GOMODCACHE` |
| `python` | Packages that pip and uv download | `python` or a `python-[[VERSION]]` package | `PIP_CACHE_DIR`, `UV_CACHE_DIR`, and `UV_LINK_MODE=copy` unless you set `UV_LINK_MODE` |
| `java` | Files that Maven and Gradle download, in `~/.m2/repository` and `~/.gradle/caches/modules-2/files-2.1` | An `openjdk-[[VERSION]]` package | None |
| `cargo` | Crates and Git dependencies that Cargo downloads, and the build output in `target/` in the check's `workdir` | `rust` or a `rust-[[VERSION]]` package | `CARGO_HOME`, set to `/home/build/.cargo` |
| `node` | Packages that npm downloads, in `~/.npm`, but not `node_modules/` | `nodejs` or a `nodejs-[[VERSION]]` package | `npm_config_cache` |
| `docker` | Image layers that `docker buildx build` exports. Refer to [Cache Docker layers](#cache-docker-layers). | `docker-cli-buildx` | `DOCKER_BUILD_CACHE`, `DOCKER_BUILD_CACHE_FROM`, and `DOCKER_BUILD_CACHE_TO` |
| `directory` | Any directory outside your repository that you name. Refer to [Cache another directory](#cache-another-directory). | None | None |

For example, the following file caches both Go build output and downloaded modules:

```yaml {title=".chainguard/ci.yaml"}
version: 1
environment:
  packages: [go]
  caches:
    gobuild: {}
    gomod: {}
checks:
  test:
    cmd: go test ./...
    trigger: [presubmit, postsubmit]
    network:
      egress: [proxy.golang.org, sum.golang.org]
```

A cache does nothing until your default branch defines cache pools, as described in [Set up cache pools](#set-up-cache-pools). Caches work as follows:

- Each type needs the packages that the table lists in the environment's `packages`.
- Every check in an environment that names a cache must run as `root`, the default, or as `build`. Keep `root` unless the check needs an unprivileged account: with `user: build`, your repository's files belong to `root`, so a check that writes into them fails, and `git` refuses to work in `/work`, as described in [Run as another user](#run-as-another-user). In the directory layout, give checks that run as any other account an environment without caches.
- Chainguard Checks sets the variables that the table lists, so don't set them in `vars`.
- With `gobuild`, Chainguard Checks adds `-count=1` to `GOFLAGS`, so `go test` always runs your tests, and only build output is reused.
- With `gomod`, Go reuses downloaded modules but downloads any that the cache doesn't have, and with `python`, pip and uv do the same, so keep the hosts that your tools download from in `egress`.
- With `java`, Maven can build from the cache alone once it holds every file the build needs. Gradle still asks its repositories for each file's checksum, so keep them in `egress` for Gradle builds. The cache doesn't store the Gradle wrapper's distributions.
- With `cargo`, Chainguard Checks restores `target/` as one saved copy, rather than merging files from several runs, because Cargo can't rebuild correctly from a mix of builds. Only the `target/` directory in the check's `workdir` is cached, not one in a nested workspace. A check can't set `CARGO_HOME` or `CARGO_TARGET_DIR`, because the cache depends on Cargo keeping its files where Chainguard Checks expects them.
- With `node`, npm still unpacks and installs every package, but takes the ones that the cache holds from it instead of downloading them. Keep the registry in `egress`. The cache covers only npm: pnpm and Yarn keep their downloads elsewhere, so they don't use it.
- A [planner](#compute-variations-during-a-run) can't name a cache. Name the cache on the checks it plans instead.
- A cache fills only from checks that pass. To fill the cache that pull requests start from, run the check after merging too, with `trigger: [presubmit, postsubmit]`.

### Cache Docker layers {#cache-docker-layers}

The `docker` cache lets a check reuse the image layers that an earlier run built, so `docker buildx build` skips the steps that haven't changed. Setting it up takes more than naming the cache:

1. In the `docker.sh` file from [Run Docker](#run-docker), replace `--storage-driver=overlay2` with `--feature=containerd-snapshotter=true`. Exporting layers needs Docker's containerd image store, and the `overlay2` storage driver turns that store off.
1. On your default branch, define a cache pool that lists ring `2`, and name it as the `seed` of your pull requests' pool, as in [Set up cache pools](#set-up-cache-pools). Only runs in ring `2` write this cache.
1. Add the `docker` cache and the `docker-cli-buildx` package to the check's environment, run the check after merging too, and pass the cache's variables to `docker buildx build`:

```yaml {title=".chainguard/ci/image.yaml"}
version: 1
environment:
  packages: [docker-cli-buildx]
  services: [docker]
  caches:
    docker: {}
checks:
  build:
    script: |
      docker buildx build \
        --cache-from "$DOCKER_BUILD_CACHE_FROM" \
        --cache-to "$DOCKER_BUILD_CACHE_TO" \
        --tag example:ci .
    trigger: [presubmit, postsubmit]
    resources: medium-amd64
    network:
      egress:
        - cgr.dev
        - 9236a389bd48b984df91adc1bc924620.r2.cloudflarestorage.com
```

The `docker` cache works as follows:

- Only passing runs in ring `2`, on your default branch, write it. In a pull request's run, `DOCKER_BUILD_CACHE_TO` is empty, and Docker ignores an empty `--cache-to`, so the same command reads the cache without writing it. The variable is also empty in a check that uses a workload identity.
- Each passing write replaces the whole saved copy. If an export is larger than 8 GiB, has more than 500,000 files and directories, or takes too long to verify, Chainguard Checks keeps the earlier copy instead.
- Each check has its own copy for each `foreach` variation and CPU architecture, so the cache doesn't take a [`key`](#give-a-check-its-own-cache). The example names `medium-amd64` so that pull requests and your default branch use the same architecture, and so the same copy.
- The contents of `RUN --mount=type=cache` mounts aren't saved. Use the cache only with a `Dockerfile` that builds correctly when those mounts start empty.

### Cache another directory {#cache-another-directory}

For a tool that no other type covers, use the `directory` type, which saves any directory outside your repository. It takes a list of directories, each with a `path` and an optional `key`.

It suits files that are slow to download or build, such as SDKs, toolchains, and browsers. It doesn't suit package stores made of many small files, such as pnpm's, because restoring one can take longer than downloading the packages again. To find out whether a cache helps, compare the check's time with and without it.

For example, this file caches the Android NDK until the version in `.ndk-version`, such as `r27c`, changes:

```yaml {title=".chainguard/ci.yaml"}
version: 1
environment:
  packages: [cmake, curl, make, unzip]
  caches:
    directory:
      - path: ~/.cache/android-ndk
        key: [.ndk-version]
checks:
  build:
    script: |
      version=$(cat .ndk-version)
      ndk=~/.cache/android-ndk/android-ndk-$version
      if [ ! -d "$ndk" ]; then
        curl -fsSLo /var/tmp/ndk.zip "https://dl.google.com/android/repository/android-ndk-$version-linux.zip"
        mkdir -p ~/.cache/android-ndk
        unzip -q /var/tmp/ndk.zip -d ~/.cache/android-ndk
      fi
      cmake -B build -DCMAKE_TOOLCHAIN_FILE="$ndk/build/cmake/android.toolchain.cmake" -DANDROID_ABI=arm64-v8a
      cmake --build build
    trigger: [presubmit, postsubmit]
    resources: medium-amd64
    network:
      egress: [dl.google.com]
```

The script downloads the NDK only when the cache didn't restore it. The example names `medium-amd64` because the NDK's Linux tools are x86-64 programs.

The `path` is absolute or starts with `~/`, the home directory of the account that the check runs as: `/root` for `root`, the default, or `/home/build` for `build`. An absolute path is used exactly as you write it, so in a check that runs as `root`, `/home/build/sdk` isn't the same directory as `~/sdk`.

A `path` can be up to 64 bytes long, counting `~` as `/home/build`. It can't contain `..` or spaces, or be `/`, the whole home directory, or a system directory such as `/proc`, `/run`, or `/var/lib`. It also can't overlap any of the following:

- **Your repository's directory, `/work`.** If a tool keeps its cache inside your repository by default, configure it to use a directory outside, and cache that one. For example, Turborepo uses `.turbo/cache` unless you pass `--cache-dir` or set `TURBO_CACHE_DIR`.
- **A directory that another cache type uses,** such as `~/.cache/go-build`, even if the environment doesn't name that type.
- **Another `directory` path.** Paths that differ only in whether they start with `~/`, `/root/`, or `/home/build/` count as overlapping, whichever account the check runs as.

The `key` lists the files that decide what belongs in the directory:

- A run gets a saved copy only if every file has the same contents as in the run that saved it. When a file or the list changes, the cache starts empty, and never falls back to a copy for the earlier contents.
- Without a `key`, a run gets the check's latest saved copy. Leave out the `key` only for a tool that can tell which of the files it finds are out of date.
- Name each file by its path from the repository's root. Patterns such as `**/package.json` don't work. If a file doesn't exist in the commit, the check runs without that cache, and `chainctl checks validate` doesn't report it.

The `directory` cache works as follows:

- If a check runs [without a cache](#how-caches-fill), the directory might not exist, so create it with `mkdir -p` before your script writes to it. The directory can also exist but be empty, so to find out whether the cache has files, look for something inside it.
- A run in a pool that it can write saves the directory when the check passes, whether or not it started from a saved copy. Each save replaces the earlier copy for the same `key` contents, and never merges the two. Chainguard Checks replaces a copy at most once every 15 minutes, so a run that passes sooner than that doesn't save its changes. For the runs that can't write, refer to [Who can read and write a cache](#who-can-read-and-write-a-cache).
- Each check has its own copy for each `path`, `foreach` variation, and CPU architecture, so renaming a check or changing the `path` starts the cache empty. To share copies between your default branch and pull requests, name an architecture in `resources`, such as `medium-amd64`. Checks with the same name in different files share a copy if they also use the same `path` and `key` contents, so give them different paths.
- Files keep their contents and modification times, but not their exact permissions: each is readable by everyone and writable by its owner, and executable files stay executable. Empty directories and symbolic links that lead outside the directory aren't saved. If the directory has a file larger than 2 GiB, nothing in it is saved.
- An environment can name up to 4 directories, with up to 32 `key` files each. A check mounts at most 8 cached directories in all, and types such as `cargo` and `java` use more than one. It runs without any that don't fit.
- Cached directories and [`git` inputs](#check-out-another-repository) share a limited amount of space in the VM's startup settings, and a check that goes over it fails to start. For example, 8 `git` inputs with 24-character paths fit beside 4 directories with the longest paths. If a check needs more, use shorter paths or fewer directories.

To test a cache, push two commits that don't change its `key` files, and wait for the first run to pass and save the directory before you push the second. Don't use **Re-run** on GitHub or `chainctl checks rerun`, because [a rerun doesn't use caches](#how-caches-fill). To see whether a run found a saved copy, pass the run's ID to [`chainctl checks describe`](/chainguard/checks/chainctl-checks-reference/#chainctl-checks-describe) with `--steps`.

### Give a check its own cache {#give-a-check-its-own-cache}

All the checks in a pool share one cache of each type, so a check that writes little, or that runs only on pull requests, can find that busier checks pushed its files out before it reuses them. To give a check a cache of its own, set a `key`, and optionally a `size`, on the cache's type:

```yaml {title=".chainguard/ci/e2e.yaml"}
version: 1
environment:
  packages: [go]
  caches:
    gobuild: {key: e2e, size: 32Gi}
checks:
  e2e:
    cmd: go test ./e2e/...
```

A keyed cache works as follows:

- It's a separate cache inside the pool that the run already uses. A key never gives a check another pool's cache, and your default branch's cache pools still decide which runs read and write it.
- Checks that name the same type and key share the cache, so give the same key to checks that use the same files.
- A `key` uses 1 to 32 lowercase letters, digits, and inner `-` characters. The `cargo` and `docker` types don't take one, and the `key` of a [`directory` cache](#cache-another-directory) lists files instead.
- A `size` needs a `key`, and is a whole number of `Gi` from `1Gi` to `128Gi`. It defaults to `16Gi`. When the cache is full, Chainguard Checks drops the files that runs used least recently. Changing a cache's size starts it empty, and two checks can't give the same type and key different sizes.
- A run's checks can name up to 8 keyed caches, with sizes that add up to at most `256Gi`.
- A keyed cache in a pool with a `seed` starts from the seed pool's cache with the same key, or from its unkeyed cache while that one is empty.
- A keyed cache that no check names is deleted after about 30 days.
- Workspaces sessions ignore the key and read the unkeyed cache.

To see each check's caches, with their keys and sizes, run `chainctl checks explain`.

### Set up cache pools {#set-up-cache-pools}

Chainguard Checks mounts a cache only from a *cache pool*, which you define in the `trust` section of `.chainguard/ci/identities.yaml` on your default branch. Each pool lists the [rings](/chainguard/checks/identity-and-trust/#rings) whose runs share it, so pull requests from people you don't trust can't change the build output that your default branch's runs reuse. This file defines two pools:

```yaml {title=".chainguard/ci/identities.yaml"}
version: 1
trust:
  groups:
    members:
      github: {org: acme}
  subrings:
    member:
      authors: [members]
  github_token: 1.member
  cache:
    trunk:
      rings: [2]
    trusted:
      rings: [1.member]
      seed: trunk
identities: {}
```

With this file, runs after merging and scheduled runs, which are in ring `2`, read and write the `trunk` pool. Pull requests opened by members of the `acme` GitHub organization, which are in ring `1.member`, read and write the `trusted` pool, and also start from a read-only copy of `trunk`, which `seed` names. Other pull requests are in ring `0` and get no cache, because no pool lists ring `0`.

Pools follow these rules:

- A pool's name uses lowercase letters, digits, and `-`, and starts with a letter. Each pool lists one or more `rings`, and a ring can be in at most one pool.
- A `seed` must name a pool whose `rings` are exactly `[2]`, and which has no seed of its own.
- Changing a pool's `rings`, or raising its optional `generation` number, starts the pool empty.
- Chainguard Checks reads the pools from your default branch, so the pull request that adds or changes them runs with the pools your default branch had before it.
- [Chainguard Workspaces sessions](/chainguard/workspaces/session-environment/#start-with-a-warm-go-build-cache) started with `--cache` read only a pool whose `rings` are exactly `[2]`.

A `trust` section that you add for caches also applies to workload identities, so every identity in the file then needs a `ring`. For the section's other keys, refer to [Limit which pull requests get an identity](/chainguard/checks/identity-and-trust/#limit-which-pull-requests-get-an-identity).

To see what each check would mount in each pool, run `chainctl checks explain`.

### Who can read and write a cache {#who-can-read-and-write-a-cache}

Cache pools keep a pull request from changing the build output that other runs use:

- Your default branch's `identities.yaml` decides which pool a pull request's run uses, so a pull request can't change its own pool.
- A ring in no pool gets no cache. With separate pools for ring `2` and for a subring, as in the example, pull requests from members read your default branch's cache through the seed but never write to it. Put ring `2` and a subring in the same pool only if you trust every author in that subring with the cache that your default branch's runs use.
- A pool that lists ring `0` keeps a separate cache for each pull request, and runs after merging don't use it.
- Only checks that pass, and aren't canceled, add to a pool.
- A check that uses a workload identity, or whose outputs feed a check that does, never adds to a pool. It reads a pool only if every ring in the pool can get the same identities. If one of those identities waits for an approval, as every GitHub identity does, the check reads only a pool whose `rings` are exactly `[2]`, such as the `trunk` seed in the example.
- Workspaces sessions never add to a pool.

If you suspect a pool holds bad output, raise its `generation` to start it empty.

### How caches fill {#how-caches-fill}

A pool fills and empties as follows:

- A new pool starts empty. Chainguard Checks adds the build output of passing checks to it about every 15 minutes at most, so a pool warms up over several runs.
- Each check adds up to 2 GiB and 200,000 files and directories to each cache, except for the `docker` and `directory` caches and Cargo's `target/` directory. Chainguard Checks saves each of those whole, up to 8 GiB and 500,000 files and directories, or keeps the earlier copy.
- A pool holds up to about 128 GiB. Chainguard Checks drops entries that no run uses for about three weeks.
- Chainguard Checks deletes the saved copy of a `directory` cache 14 days after a run last saved it.
- When a pull request closes, Chainguard Checks deletes its cache in a pool that lists ring `0`.
- Checks run without caches when you use **Re-run** on GitHub, `chainctl checks rerun`, or `chainctl checks run`.
