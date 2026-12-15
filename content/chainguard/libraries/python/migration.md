---
title: "Migrating a Python project to Chainguard Libraries"
type: "article"
linktitle: "Migrate to Chainguard"
description: "How to migrate an existing Python project to pull dependencies from Chainguard Libraries"
date: 2026-07-14T00:00:00+00:00
lastmod: 2026-12-15T14:04:37+00:00
tags: ["Chainguard Libraries", "Python"]
menu:
  docs:
    parent: python
    identifier: Python Migration
weight: 40
toc: true
---

Chainguard Libraries for Python provides a curated index of PyPI packages rebuilt from source and verified against Chainguard's build provenance. Because Chainguard Libraries uses the standard pip simple-index protocol, switching an existing project requires only an index configuration change — no changes to your application code or dependency declarations.

This guide walks through migrating an existing Python project to Chainguard Libraries, covering the two most common setups:

* **Direct access**: Your build tool connects directly to `libraries.cgr.dev`. This option is faster for initial evaluation and smaller-scale setups.  
* **Repository manager**: Your build tool connects to a repository manager (such as JFrog Artifactory or Sonatype Nexus), which proxies requests to Chainguard Libraries. This option is recommended for teams and organizations.

To follow along with a ready-made project instead of your own, use the [Chainguard Libraries for Python demo repository](https://github.com/chainguard-demo/chainguard-libraries-python). It provides example projects for pip, uv, and Poetry, each with a `demo.sh` script that configures access and installs sample packages.

For a reference of the configuration options for each supported build tool, check out [Configure Python build tools](/chainguard/libraries/python/build-configuration/).

## Prepare for migration

A Python migration is more than changing an index URL; the application code usually stays the same, but dependency resolution can change because Python packages are distributed as different artifacts for different operating systems, Python versions, CPU architectures, and C libraries.

Plan for the following possible friction patterns:

* The Chainguard catalog may not have every package, version, or wheel variant in an existing lockfile.
    * Learn more under [Troubleshooting: Handling coverage gaps](#handling-coverage-gaps).
* A dependency may be available for Linux but not for macOS, Windows, Alpine, or a particular Python/architecture combination.
* A lockfile generated against PyPI contains hashes and artifact URLs that do not match Chainguard-built artifacts.
* CI needs an authentication model that is safe for unattended builds and compatible with the package manager and repository topology.

### Pre-migration readiness check

Before changing the index, record the dependency and environment matrix that the migration must support:

* Python versions used in development, CI, and production
* Operating systems and CPU architectures used by developers, CI runners, build images, and deployment jobs
* The package manager and lockfile format used by each job: `pip`, `uv`, Poetry, or another supported tool
* Direct dependencies and improtant transitive dependencies that include native code, GPU support, platform markers, or compiled extensions
* Whether the project uses hash-pinned requirements or lockfiles
* Where package caches exist: local machines, CI caches, repository managers, Docker layers, and base images

Run the existing build successfully before making changes. Keep the baseline dependency versions and record the commands used to install, test, and package the project. This gives your team a comparison point when a migration failure is caused by source selection, an artifact mismatch, or an unrelated dependency change.

## Prerequisites

Before you begin, you need:

* An existing, working Python project with a `requirements.txt`, `poetry.lock`, `uv.lock`, `pdm.lock`, `Pipfile.lock`, or `pylock.toml`
* [chainctl installed and authenticated](/platform/chainctl-usage/how-to-install-chainctl/)
* An [entitlement to Chainguard Libraries](/chainguard/libraries/introduction/access/#entitlement) for Python.

If your organization is not yet entitled to Chainguard Libraries for Python, contact your Chainguard account team to add an entitlement.

New Python entitlements have upstream fallback on by default. To check your entitlement's policy, run `chainctl libraries entitlements list`. If upstream fallback is off, turn it on by running the following command:

```shell
chainctl libraries entitlements create --ecosystems=PYTHON --policy=CHAINGUARD_AND_UPSTREAM
```

It can take up to 30 minutes for fallback policy changes to take effect.

### Authentication prerequisites

For authentication, you need a pull token or the Python keyring provider.

{{< tabs label="Authentication method" >}}

{{< tab title="Pull token" >}}

If you plan to use a repository manager, or a non-interactive environment such as CI/CD, you will need a pull token. Creating a pull token requires one of these roles: `libraries.python.pull_token_creator`, `owner`, or `limited_owner`.

```shell
chainctl auth pull-token create --repository=python --name=my-python-token --ttl=720h
```

To export environment variables directly:

```shell
eval $(chainctl auth pull-token --output env --repository=python --name=my-python-token)
```

Learn more about creating and managing pull tokens in the [Libraries access documentation](/chainguard/libraries/introduction/access/#creating-pull-tokens-for-libraries).

{{< /tab >}}

{{< tab title="Python keyring" >}}

The keyring leverages `chainctl` to fetch temporary credentials whenever your environment requests packages from Chainguard. Supported environments include local development and CI/CD platforms that can use assumable identities. For GitHub Actions, follow [Create an assumable identity for a GitHub Actions workflow](/platform/administration/assumable-ids/identity-examples/github-identity/) and bind the `libraries.python.pull` role. The keyring provider requires pip 23.1 or later.

Learn how to install this package in the [Chainguard Libraries access documentation](/chainguard/libraries/introduction/access/#python-keyring-provider).

Note that `.netrc` takes precedence over the keyring. Verify that you do not have an existing registry entry in `.netrc` for Chainguard Libraries:

```shell
grep -A2 "libraries.cgr.dev" ~/.netrc
```

Remove or correct any stale entry before proceeding.

{{< /tab >}}

{{< /tabs >}}

> **Note: Do not commit credentials to version control.** Store tokens as environment variables or CI secrets, not as literal values in `pip.conf`, `.netrc`, or any file that might be checked into a repository.

### CI and frozen uv installs

If CI runs `uv sync --frozen`, configure registry authentication even though the command does not re-resolve dependencies. A frozen install can still query configured indexes - for example, to fetch a build backend or another package needed while building a source distribution. Configure credentials before the sync step, and provide access to every index the job may use.

For CI, prefer a pull token or repository-manager credential in the CI secret store, mapped to uv's index-scoped environment variables. For an index named chainguard, for example:

```bash
export UV_INDEX_CHAINGUARD_USERNAME="$CHAINGUARD_PYTHON_IDENTITY_ID"
export UV_INDEX_CHAINGUARD_PASSWORD="$CHAINGUARD_PYTHON_TOKEN"
```

Keep the index name and `UV_INDEX_*` variable names aligned, and set `authenticate = "always"` on the index. If the lockfile contains direct artifact URLs for `libraries.cgr.dev`, a pull-token-backed `.netrc` entry for that host is also suitable. Do not rely on an unauthenticated or reduced-permission path merely because the install is frozen.

## Step 1: Configure authentication and registry

How you configure the index depends on your environment. Follow the instructions that match your setup.

The `https://libraries.cgr.dev/python/` endpoint is also the [Chainguard Repository](/chainguard/chainguard-repository/overview/) endpoint for Python. It serves Chainguard-built artifacts first. When upstream fallback is enabled for your organization, which is the default for new entitlements, the same endpoint can also serve requested versions from PyPI under Chainguard security controls.

### Direct access

#### Configure authentication

First, configure authentication using a pull token or the Python keyring provider.

Setting pull token credentials in `.netrc` is a common approach for individual work stations. Setting authentication in `pip.conf` is preferred for CI/CD, where you need credentials isolated per project or per pipeline rather than a single shared home-directory file.

{{< tabs label="Direct access authentication method" >}}

{{< tab title="Pull token in .netrc" >}}

> **Note**: `.netrc` only supports one set of credentials per hostname. Since all Chainguard Libraries are served from `libraries.cgr.dev`, configuring `.netrc` for Python will override credentials for any other ecosystem.

First, check for an existing registry entry in `.netrc`:

```shell
grep -A2 "libraries.cgr.dev" ~/.netrc
```

Remove or correct any stale entry before proceeding.

Then, configure your [pull token credentials](#authentication-prerequisites) in `.netrc`:

```shell
cat >> ~/.netrc << EOF
machine libraries.cgr.dev
login ${CHAINGUARD_PYTHON_IDENTITY_ID}
password ${CHAINGUARD_PYTHON_TOKEN}
EOF
chmod 600 ~/.netrc
```

{{< /tab >}}

{{< tab title="Pull token in pip.conf" >}}

Unlike `.netrc`, `pip.conf` can be scoped per project or per pipeline rather than shared globally across a whole workstation.

First, check whether an index or credentials are already configured
elsewhere, since a global `pip.conf` or environment variable can silently
override a project-scoped one:

```shell
pip config list -v
env | grep -i pip
```

Then create a project-scoped config file rather than editing the global
`~/.pip/pip.conf`. This example sets the standard repository as the index,
adds the remediated repository as an extra index, and embeds [pull token credentials](#authentication-prerequisites) directly in
each URL:

```shell
mkdir -p .pip
cat > .pip/pip.conf << EOF
[global]
index-url = https://${CHAINGUARD_PYTHON_IDENTITY_ID}:${CHAINGUARD_PYTHON_TOKEN}@libraries.cgr.dev/python/simple/
extra-index-url = https://${CHAINGUARD_PYTHON_IDENTITY_ID}:${CHAINGUARD_PYTHON_TOKEN}@libraries.cgr.dev/python-remediated/simple/
EOF
```

Point pip at it with the `PIP_CONFIG_FILE` environment variable, scoped to
your current shell or CI job:

```shell
export PIP_CONFIG_FILE="$(pwd)/.pip/pip.conf"
```

This method sets both the index and its credentials in one step.

> **Note**: Do not commit credentials to version control. Generate `.pip/pip.conf`
> at build time from CI secrets, as shown in this section, rather than committing a
> version with a literal token embedded in the URL. Add `.pip/` to
> `.gitignore` if you create it locally with real credentials for testing.

{{< /tab >}}

{{< tab title="Python keyring" >}}

The `keyrings-chainguard-libraries` package supplies short-lived credentials automatically via `chainctl`, avoiding static tokens on your local workstation.

Install the `keyring` package with the Chainguard backend from PyPI:

```bash
uv pip install --index https://pypi.org/simple keyring keyrings-chainguard-libraries
```

Before running `uv sync`, verify that the Chainguard backend is active:

```bash
uv run --no-project python -m keyring --list-backends \
  | grep -F 'keyrings.chainctl_auth.ChainctlAuth'
```

The output should identify `keyrings.chainctl_auth.ChainctlAuth`. If it does not, do not continue to `uv sync`; check that the packages were installed in the environment used by uv.

Learn more about installing the keyring package in the [Chainguard Libraries access documentation](/chainguard/libraries/introduction/access/#python-keyring-provider).

> **Note**: After switching to Chainguard, you can [reinstall the keyring package](/chainguard/libraries/introduction/access/#python-keyring-provider) to use the Chainguard-built version.

{{< /tab >}}

{{< /tabs >}}

#### Point your build tool at Chainguard

Next, point your build tool at the Chainguard index.

Note that Chainguard publishes both standard and [remediated Python indexes](/chainguard/libraries/policies-and-security/cve-remediation/). Remediated versions use a `+cgr.N` local-version suffix, and Python package managers treat those as compatible higher-precedence replacements for the base version. In addition, CUDA-enabled Python libraries use separate CUDA-specific indexes such as `https://libraries.cgr.dev/cu128/simple/`, and they are not dependency-complete for NVIDIA toolkit components.  

{{< tabs label="Package manager for build tool configuration" >}}

{{< tab title="pip" >}}

If you configured authentication via `.netrc` or the Python keyring provider, run the following commands to set the standard repository as the index and add the remediated repository as an extra index:

```bash
pip config set global.index-url https://libraries.cgr.dev/python/simple/
pip config set global.extra-index-url https://libraries.cgr.dev/python-remediated/simple/
```

pip doesn't prioritize one index over the other. It installs the latest matching version from either index, and remediated `+cgr.N` versions count as later than the base version.

If you configured authentication via pull token credentials in `pip.conf`, this step
is already done; the `index-url` you set in `.pip/pip.conf` already points
at Chainguard with credentials embedded.

{{< /tab >}}

{{< tab title="uv" >}}

Edit the `pyproject.toml` for project-level or the `~/.config/uv/uv.toml` to make global-level changes, setting the remediated repository first:

```toml
[tool.uv]
index-strategy = "unsafe-first-match"

[[tool.uv.index]]
name = "cgr-pr"
url = "https://libraries.cgr.dev/python-remediated/simple"
authenticate = "always"

[[tool.uv.index]]
name = "cgr-p"
url = "https://libraries.cgr.dev/python/simple"
authenticate = "always"
default = true
```

Set `index-strategy = "unsafe-first-match"` so uv prefers the first index that has a compatible version and falls back to the next only for a version gap. With the remediated index listed first, uv keeps the remediated build when one satisfies a constraint and uses the standard Chainguard index when it doesn't.

Don't set `index-strategy = "unsafe-best-match"`. That strategy selects the best version across every index at once, so once you add PyPI it can install a newer PyPI version even when Chainguard already has the package, which defeats Chainguard preference.

Changing the index strategy fixes version gaps, not per-platform wheel gaps. If a version exists but has no wheel for your operating system, architecture, Python version, or C library — and no source distribution uv can build — no index strategy resolves it. See [Runtime and build requirements](/chainguard/libraries/python/overview/#runtime-and-build-requirements) and [Handling coverage gaps](#handling-coverage-gaps).

uv's default `first-index` strategy limits candidates to the first index that returns a given package name. This blocks dependency-confusion attacks, but it also means a pinned version that Chainguard hasn't built fails to resolve even when PyPI has it: once a Chainguard index returns the package name, uv never consults a later index for that package. Use `first-index` only when every pinned version is available from Chainguard.

For packages Chainguard hasn't built, prefer the [built-in upstream fallback](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls) over adding PyPI as an explicit index. If you do run an explicit PyPI index, see [Multiple indexes](/chainguard/libraries/python/build-configuration/#multiple-indexes) for the full layout. Don't mark a Chainguard index as `default = true` when PyPI is listed as a regular index: the default index is lowest priority, so PyPI could be checked first and serve shared packages. Mark the PyPI fallback as `default = true` instead.

If you are using the Python keyring, enable support for it in `pyproject.toml`:

```toml
[tool.uv]
keyring-provider = "subprocess"
```

{{< /tab >}}

{{< tab title="Poetry" >}}

Configure the Chainguard sources, setting the remediated index as the primary:

```shell
poetry source add --priority=primary chainguard-remediated https://libraries.cgr.dev/python-remediated/simple/
poetry source add chainguard https://libraries.cgr.dev/python/simple/
```

{{< /tab >}}

{{< /tabs >}}

### Repository manager

If your organization uses a repository manager, configure Chainguard Libraries as an upstream source in that proxy first. Follow the [global configuration documentation](/chainguard/libraries/python/global-configuration/) for your repository manager.

Once configured, point your build tool at your repository manager URL instead of `libraries.cgr.dev` directly. In this setup, the credentials are your repository manager credentials — not a Chainguard pull token. Replace `[[REPOSITORY_MANAGER_HOST]]` with your repository manager's hostname.

{{< tabs label="Package manager for repository manager setup" >}}

{{< tab title="pip" >}}

```shell
pip config set global.index-url https://[[REPOSITORY_MANAGER_HOST]]/repository/python-all/simple/
```

{{< /tab >}}

{{< tab title="uv" >}}

Configure `~/.config/uv/uv.toml` for a global default across all projects:

```bash
[[tool.uv.index]]
   name = "chainguard"
   url = "https://[[REPOSITORY_MANAGER_HOST]]/repository/python-all/simple/"
   default = true
```

For a per-project configuration, configure the `pyproject.toml`:

```pyproject.toml
[[tool.uv.index]]
name = "python-all"
url = "https://repo.example.com/repository/python-all/simple/"
default = true
```

{{< /tab >}}

{{< tab title="Poetry" >}}

Run the following command, replacing `[[REPOSITORY_MANAGER_USERNAME]]` and `[[REPOSITORY_MANAGER_PASSWORD]]` with your repository manager credentials:

```shell
poetry config http-basic.python-all [[REPOSITORY_MANAGER_USERNAME]] [[REPOSITORY_MANAGER_PASSWORD]]
poetry source add python-all https://repo.example.com/repository/python-all/simple/
```

{{< /tab >}}

{{< /tabs >}}

Example URLs by repository manager:

| Repository manager | URL pattern |
| ----- | ----- |
| JFrog Artifactory | `https://example.jfrog.io/artifactory/api/pypi/python-all/simple/` |
| Sonatype Nexus | `https://repo.example.com:8443/repository/python-all/simple/` |
| Google Artifact Registry | `https://[[LOCATION]]-python.pkg.dev/[[PROJECT]]/python-all/simple/` |
| Cloudsmith | `https://dl.cloudsmith.io/.../[[ORGANIZATION]]/python-all/python/simple/` |

For authentication details specific to your repository manager, refer to the [global configuration documentation](/chainguard/libraries/python/global-configuration/).

## Step 2: Update your lockfile

Your existing lockfile or hash-pinned `requirements.txt` contains checksums generated against packages downloaded from PyPI or through your repository manager. Because Chainguard rebuilds packages from verified source as well as providing security controls for upstream artifacts, checksums differ even for identical version numbers. If your file uses `--hash` entries or `--require-hashes`, installation will fail with a hash mismatch after switching to Chainguard until these are updated.

You can update your lockfile in one of two ways. Update the checksums in place to keep your existing pinned versions, or regenerate the lockfile if you also want to refresh your dependency versions.

{{< tabs label="Lockfile update approach" >}}

{{< tab title="Update in place" >}}

Use `chainctl libraries update-hashes` to rewrite only the integrity hashes in your existing lockfile or requirements file to match Chainguard's artifacts, without re-resolving your dependency graph. Supported formats include `requirements.txt`, `poetry.lock`, `uv.lock`, `pdm.lock`, `Pipfile.lock`, and `pylock.toml`.

Run the following command to auto-detect and update the lockfile in the current project:

```bash
chainctl libraries update-hashes
```

{{% blurb/libraries-update-hashes-permissions ecosystem="python" %}}

Or specify the lockfile when running the command. For example:

```bash
chainctl libraries update-hashes requirements.txt
```

When using a repo manager, run a command similar to the following, replacing `[[REPO_TOKEN]]` with your repository manager token:

```bash
chainctl libraries update-hashes
  --registry-url https://repo.example.com/repository/python-all/
  --token "[[REPO_TOKEN]]"
```

By default, Chainguard hashes are appended alongside your existing hashes rather than replacing them. If your installer fails on a dual-hash entry, use the `--replace` flag.

{{< /tab >}}

{{< tab title="Regenerate lockfile" >}}

Regenerating the lockfile is another valid approach, and many teams use the migration as an opportunity to update dependencies at the same time. Before you regenerate, consider the following:

* Pinning versions is a security best practice. Regenerating re-resolves your dependencies and can change versions, so you lose your existing pins unless you re-pin afterward.
* Resolvers pick the newest version that satisfies each constraint. Whether Chainguard has that version available depends on the [cooldown
period you've configured](/chainguard/libraries/introduction/overview/#cooldown-period): a release still inside your cooldown window isn't available yet and returns a 404 error.

To regenerate — for example, to intentionally refresh your dependency versions — use the following commands.

pip:

```bash
pip-compile --generate-hashes --index-url https://libraries.cgr.dev/python/simple/ requirements.in
```

uv:

```bash
rm -f uv.lock
uv sync
```

Poetry 1.x:

```bash
poetry lock --no-update
```

Poetry 2.x:

```bash
poetry lock
```

{{< /tab >}}

{{< /tabs >}}

## Step 3: Clear caches

Reinstalling after switching indexes can silently reuse a cached artifact
from your previous index, with no error indicating this happened. To avoid this, clear caches.

{{< tabs label="Package manager for clearing caches" >}}

{{< tab title="pip" >}}

```shell
pip cache purge
```

{{< /tab >}}

{{< tab title="uv" >}}

```bash
uv cache clean
```

{{< /tab >}}

{{< tab title="Poetry" >}}

```bash
poetry cache clear --all pypi
```

{{< /tab >}}

{{< /tabs >}}

Also invalidate cached packages in any repository manager that previously proxied PyPI, and rebuild containers without cached layers if your Dockerfile installs dependencies during build:

```shell
docker build --no-cache .
```

## Step 4: Reinstall dependencies

Reinstall dependencies and confirm that the lockfile reflects Chainguard as the source.

{{< tabs label="Package manager for reinstalling dependencies" >}}

{{< tab title="pip" >}}

```shell
pip install --force-reinstall --no-cache-dir -r requirements.txt
```

{{< /tab >}}

{{< tab title="uv" >}}

```bash
uv sync --reinstall
```

{{< /tab >}}

{{< tab title="Poetry" >}}

```bash
poetry env remove --all
poetry install
```

{{< /tab >}}

{{< /tabs >}}

## Step 5: Verify your libraries

After reinstalling, you can use `chainctl` to verify which dependencies are built by Chainguard. When upstream fallback is enabled, [libraries that aren't built by Chainguard](#packages-not-available-in-chainguard-libraries) are subject to Chainguard's security controls.

`chainctl libraries verify` checks installed virtual environments and wheel
files. It doesn't support Python lockfiles, such as `requirements.txt`,
`uv.lock`, or `poetry.lock`, and reports an unsupported file type error if you
pass one.

{{< tabs label="Package manager for verifying libraries" >}}

{{< tab title="pip and uv" >}}

```shell
chainctl libraries verify --detailed ./.venv/
```

{{< /tab >}}

{{< tab title="Poetry" >}}

Poetry's `virtualenv` location depends on your configuration. If `virtualenvs.in-project` is enabled, it's `.venv` in the project directory. Otherwise, find it with:

```bash
poetry env info --path
```

Then:

```bash
chainctl libraries verify --detailed $(poetry env info --path)
```

{{< /tab >}}

{{< /tabs >}}

{{% blurb/libraries-verify-permissions ecosystem="python" %}}

A successful result shows what percentage of your project's dependencies were built by Chainguard.

For full details on verification options and output, check out [Verification: Analyze a Python wheel file](/chainguard/libraries/policies-and-security/verification/#analyze-a-python-wheel-file).

## Step 6: Commit and roll out

Commit the updated lockfile and any non-sensitive configuration changes. Apply the same index, cache, authentication strategy, and hash-update steps to other developer workstations and build servers as you migrate them, including CI/CD platforms and any infrastructure that builds the application or installs dependencies. Test the exact CI command, including `uv sync --frozen`, with the permissions available to the real pipeline.

For organization-wide rollout using a repository manager, refer to the [global configuration documentation](/chainguard/libraries/python/global-configuration/).

## Packages not available in Chainguard Libraries

Chainguard Libraries covers a large and growing collection of PyPI packages, but not every package or version is available. If a package is missing, your install will fail with a 404 unless you have configured [upstream fallback](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls).

With upstream fallback enabled, packages not yet available from Chainguard are proxied from PyPI, subject to Chainguard's security controls. Confirm your current policy with:

```shell
chainctl libraries entitlements list
```

For repository manager setups, Chainguard recommends using the configurable fallback rather than configuring a separate public registry fallback in your repository manager, to preserve Chainguard’s security controls.

Learn more about upstream fallback configurations in the [Libraries overview](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls).

## Troubleshooting

### "403 Forbidden" from the index despite a working keyring

Check for an old or incorrectly scoped `.netrc` entry for `libraries.cgr.dev`, which silently takes priority over keyring authentication. Run with full verbosity to confirm the credential source, replacing `[[PACKAGE]]` with a package that fails to install:

```shell
pip install -vvv [[PACKAGE]] 2>&1 | grep -B2 -A2 "credentials\|40[13]"
```

### A pinned dependency shows "not verified" after running `chainctl libraries verify`

Check your install output for a local wheel build (`Building wheel for [[PACKAGE]]`), which indicates Chainguard has only a source distribution for that specific pinned version.

### Handling coverage gaps

Coverage gaps can occur at more than one level. For example, a package name may not be present in the Chainguard catalog, the pinned version may not be available, a wheel may be available for Linux but not for macOS or Windows, or a transitive dependency introduced by a version change may have different coverage from the direct dependency that caused the change.

Do not use a single successful install as proof that the migration is complete. Test each environment that installs the project.

A direct dependency can resolve successfully while one of its transitive dependencies, optional extras, or platform-specific wheels comes from upstream fallback. The reverse can also happen: the direct package may use fallback while its transitive dependencies are available as Chainguard-built artifacts. Evaluate the resolved artifact set, not only the names in `pyproject.toml` or `requirements.in`.

Choose how to handle coverage gaps:

* Confirm whether the failure is authentication or coverage. A 401/403 is an empty version list, and a genuine 404 has different causes.
* Check the exact package version and wheel tags required by the failing environment.
* If the artifact is not available from Chainguard, use the configured protected upstream fallback when policy allows it.
* If the project cannot use fallback, choose a compatible version or move the install to a supported Linux environment only when that is an acceptable product decision.
* Do not silently replace a package with a different version during migration; treat it as a separate dependency change and test it separately.

### Route a transitive dependency to a specific index

When the gap is in a transitive dependency — a package pulled in by one of your dependencies rather than declared directly — you may need to route only that package to a specific index, such as an explicit PyPI fallback. uv's `[tool.uv.sources]` pins a package to a named index, but it applies only to direct dependencies: a source entry for a package that appears only transitively is ignored.

To route a transitive dependency, promote it to a direct dependency by adding it to `[project].dependencies`, then pin it with `[tool.uv.sources]`. For example, to route `urllib3` — pulled in transitively by `requests` — to an explicit PyPI index:

```toml
[project]
dependencies = [
    "requests",
    "urllib3",   # promoted to a direct dependency so the source below applies
]

[tool.uv.sources]
urllib3 = { index = "pypi-fallback" }

[[tool.uv.index]]
name = "pypi-fallback"
url = "https://pypi.org/simple/"
```

uv now resolves `urllib3` from `pypi-fallback` while every other package still resolves from the Chainguard indexes.

Promoting a transitive dependency is a real dependency change: you now own its version constraint. Pin a version you have tested, and treat the change as separate from the migration. This pattern applies to explicit multi-index layouts; with the built-in upstream fallback, you don't configure PyPI as a separate index.

### Freeze the lockfile while you route remaining gaps

A full `uv sync` re-resolves your dependency graph and fails if any gap is still unrouted. To keep builds working while you route the remaining gaps one at a time, install from your committed lockfile without re-resolving:

1. Update the integrity hashes in place with `chainctl libraries update-hashes`, which rewrites hashes without changing your locked versions. See [Update your lockfile](#step-2-update-your-lockfile).
2. Install with `uv sync --frozen`, which installs exactly what the lockfile pins and skips re-resolution.

This holds a known-good graph while you route each gap explicitly — through `[tool.uv.sources]`, the built-in upstream fallback, or a compatible version — instead of letting one unrouted gap block the whole resolve.

`uv sync --frozen` is not an offline mode. It can still query configured indexes to fetch a build backend or another package needed to build a source distribution, so the job still needs credentials for every configured index. See [CI and frozen uv installs](#ci-and-frozen-uv-installs).

Stop relying on `--frozen` once every gap is routed and a full `uv sync` re-resolves cleanly into a stable lockfile.

## Next steps

* To apply this configuration across your whole organization using a repository manager, refer to the [global configuration](/chainguard/libraries/python/global-configuration/) documentation.  
* To verify downloaded packages were built by Chainguard, refer to the [verification](/chainguard/libraries/policies-and-security/verification/) documentation.  
* For full per-tool configuration reference, refer to the [build configuration](/chainguard/libraries/python/build-configuration/) documentation.
* To keep pinned versions stable when Chainguard publishes new builds, refer to the [build pinning](/chainguard/libraries/policies-and-security/build-pinning/) documentation.
