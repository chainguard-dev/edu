---
title: "Configure Python build tools"
linktitle: "Configure build tools"
description: "Configuring Chainguard Libraries for Python on your workstation"
type: "article"
date: 2025-03-25T08:04:00+00:00
lastmod: 2026-12-15T14:04:37+00:00
draft: false
tags: ["Chainguard Libraries", "Python"]
menu:
  docs:
    parent: "python"
    identifier: "Python Build Configuration"
weight: 30
toc: true
---

Chainguard Libraries for Python works with your existing build tools — pip,
Poetry, and uv — through a repository configuration change. This page is a
reference for configuring each supported build tool. It covers repository
access, authentication, cache clearing, and minimal example projects.

Apply these changes on every workstation and build server that builds your
applications or downloads libraries, including CI/CD infrastructure such as
Jenkins, TeamCity, or GitHub Actions.

The `https://libraries.cgr.dev/python/` endpoint is also the [Chainguard
Repository](/chainguard/chainguard-repository/overview/) endpoint for Python. It
serves Chainguard-built artifacts first. With [upstream
fallback](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls),
the same endpoint also serves requested versions from PyPI that Chainguard
has not built, under Chainguard security controls, including malware and
greyware scanning. Upstream fallback is on by
default for new entitlements.

This guide outlines how to configure your build tool. If you are looking for something else, refer to the following guides depending on your goals:

| If you want to... | Use this page |
| --- | --- |
| Understand what Chainguard Libraries for Python is and how it works | [Python overview](/chainguard/libraries/python/overview/) |
| Set up organization-wide access through a repository manager | [Global configuration](/chainguard/libraries/python/global-configuration/) |
| Look up how to configure a specific build tool (pip, Poetry, uv) | This page |
| Migrate an existing project step by step | [Python migration guide](/chainguard/libraries/python/migration/) |
| Install inside a container build without leaking credentials into the image | [Container builds](/chainguard/libraries/policies-and-security/build-containers/) |

Refer to the [minimal example projects](#minimal-example-projects) on this page for demonstrations using `uv` and `pip`.

If a package or version is blocked by a policy or malware scan, your build tool returns an error. Refer to the [Error messages documentation](/chainguard/libraries/troubleshooting/errors/) for more details.

## Step 1: Retrieve authentication credentials

To configure any build tool, you must first access credentials from your
organization's repository manager or for direct access.

<a id="cloudsmith"></a>

### Cloudsmith

The following steps allow you to determine the URL and authentication details
for accessing your organization's Cloudsmith repository manager.

1. Log into Cloudsmith.
1. Select the **Repositories** tab and click on the *python-all* repository.
1. Select the **Packages** tab.
1. Select **Push/Pull Packages** on the right.
1. Choose the **Python** format.
1. Select your desired authentication method for **Entitlement tokens** and copy
   the URL to use in your build tool - for example
   `https://dl.cloudsmith.io/.../exampleorg/python-all/python/simple/`. In the
   URL `...` is replaced with a default token or your personal token depending
   on your selection and `exampleorg` is replaced with the name of your
   organization. The URL contains both the name of the repository `python-all`
   as well as `python` as an identifier for the format.
1. Alternatively, use the **API Key** and copy the URL to use in your build tool
   - for example
   `https://username:{{apiKey}}@dl.cloudsmith.io/basic/exampleorg/python-all/python/simple/`.
   Replace `username` and `exampleorg` with your Cloudsmith details and replace
   `{{apiKey}}` with the API key from the **Personal API Keys** section from the
   drop down on your username.

Note that for use with build tools you must include the `simple/` context so that
the package index is used successfully.

<a name="gar"></a>

### Google Artifact Registry

Use the [Google Cloud Artifact Registry documentation](https://docs.cloud.google.com/artifact-registry/docs/python/authentication) to authenticate to your Python Artifact Registry.

<a id="artifactory"></a>

### JFrog Artifactory

The following steps allow you to determine the identity token and URL for
accessing your organization's JFrog Artifactory repository manager.

1. Select **Administration** in the top navigation bar.
1. Select **Repositories** in the left hand navigation.
1. Select the **Virtual** tab in the repositories view.
1. Locate the **python-all** repository row and press the three dots
   (**...**) in the last column on the right.
1. Select **Set Me Up** in the dialog.
1. Select **Generate Token & Create Instructions**
1. Copy the generated token value to use as the password for authentication.
1. Select **Generate Settings**.
1. Copy the value from one of the *URL* fields. They are all identical. For
   example, `https://exampleorg.jfrog.io/artifactory/python-all` with
   `exampleorg`. Note that for use with build tools you must append `simple/` to
   the URL so that the package index is used successfully -
   `https://exampleorg.jfrog.io/artifactory/python-all/simple/`.

<a id="nexus"></a>

### Sonatype Nexus Repository

The following steps allow you to determine the URL and authentication details
for accessing your organization's Sonatype Nexus repository group.

1. Click **Browse** in the **Welcome** view or the browse icon (cube) in the top
   navigation bar.
1. Locate the **URL** column for the *python-all* repository group and press
   **copy**. The URL should take the following format:
   `https://repo.example.com/repository/python-all/`. Note that for use with
   build tools you must append `simple/` to the URL so that the package index is
   used successfully - `https://repo.example.com/repository/python-all/simple/`.
1. No further configuration is necessary if your repository manager is
   configured for anonymous access with **Security** - **Anonymous Access** -
   **Access** - **Allow anonymous users to access the server** is activated. If
   authentication is required, you must use the relevant details such as
   username and password in your build tool configuration.

### Direct access

The build configuration to retrieve artifacts **directly** from the Chainguard
Libraries for Python repositories requires authentication with username and
password from a pull token as detailed in [access
documentation](/chainguard/libraries/introduction/access/#pull-token).

Note that there are multiple repositories:

- `https://libraries.cgr.dev/python/` with the simple index at `https://libraries.cgr.dev/python/simple`
- `https://libraries.cgr.dev/python-remediated` with the simple index at `https://libraries.cgr.dev/python-remediated/simple`

These URLs are your organization's default repository. If your organization
uses a named repository, use its URLs and a pull token bound to it instead.
Repositories are in beta; refer to
[Repositories](/chainguard/libraries/repositories/overview/#configure-python-clients).

Configuration for multiple index use and authentication varies for each
packaging tool. Typically Python tools include support for
[.netrc](/chainguard/libraries/introduction/access/#netrc).

Refer to examples using `uv` and `pip` under [Minimal example projects](#minimal-example-projects).

## Step 2: Configure your build tools

Once you have credentials and the index URL from your organization's repository
manager, you're ready to set up specific build tools for local development or
CI/CD.

The recommended configuration is to use the [Chainguard Repository](/chainguard/chainguard-repository/overview/) endpoint rather than manually configuring fallback to upstream PyPI.

### Authentication

[pip](#pip), [uv](#uv), poetry, and other Python build and packaging tools have
dedicated support for configuring authentication to the repository manager or
the Chainguard Libraries for Python directly. As an alternative that works
across tools and is often preferred, use [.netrc for
authentication](/chainguard/libraries/introduction/access/#netrc).

### Updating lockfile hashes

If you are migrating an existing Python project to Chainguard Libraries, your lockfile likely contains integrity hashes generated against packages previously downloaded from the PyPI registry or through your repository manager. Because Chainguard rebuilds packages from verified source, the checksums for those packages differ from the ones already recorded in your lockfile. These hashes must be updated before reinstalling.

The [`chainctl libraries update-hashes` command](/platform/chainctl/chainctl-docs/chainctl_libraries_update-hashes/) automates lockfile hash updates for all supported Python lockfile formats. Rather than manually regenerating lock files with each tool, you can run the command directly against your existing lockfile to update hashes to Chainguard checksums while preserving your locked dependency versions, without re-resolving your dependency graph.

Supported formats include `requirements.txt` (pip-tools `--hash` style), `poetry.lock`, `uv.lock`, `pdm.lock`, `Pipfile.lock`, and `pylock.toml`.

Run the command in your project directory to auto-detect the lockfile:

```bash
chainctl libraries update-hashes
```

{{% blurb/libraries-update-hashes-permissions ecosystem="python" %}}

Or specify a lockfile path directly, replacing `[[REQUIREMENTS_FILE]]` with the path:

```bash
chainctl libraries update-hashes [[REQUIREMENTS_FILE]]
```

If you install through a repository manager rather than pulling from Chainguard directly, pass the full repository URL with `--registry-url` so the hashes are updated against the same source your project actually installs from. For example, replacing `[[SERVER_NAME]]` with your Artifactory server name:

```bash
chainctl libraries update-hashes --registry-url https://[[SERVER_NAME]].jfrog.io/artifactory/api/pypi/chainguard-libraries/simple
```

Learn about using this command with repo managers in the [Global
configuration](/chainguard/libraries/python/global-configuration/) page.

<a id="update-hashes-auth"></a>

#### Authentication

`update-hashes` fetches checksums from Chainguard Libraries (`libraries.cgr.dev`),
which requires authentication. Choose whichever fits your environment:

- **Logged in locally**: Run the command while authenticated; if you have no
  other credential it authenticates with a
  [pull token](/chainguard/libraries/introduction/access/#pull-token) for your
  organization, prompting for one only if you have access to more than one. Pass
  `--parent [[ORGANIZATION]]` to skip that prompt. To avoid it entirely,
  scope your login to the libraries registry once with
  `chainctl auth login --audience=libraries.cgr.dev` — that session is then used
  automatically.
- **CI or non-interactive**:
    - For a session token, pass `--token [[TOKEN]]` or set `CHAINCTL_AUTH_TOKEN`. The
    token must be scoped to the libraries registry; mint one with
    `chainctl auth token --audience=libraries.cgr.dev`.
    - For a [pull token](/chainguard/libraries/introduction/access/#pull-token) (an identity and
    secret), pass it as basic auth: `--username [[IDENTITY]] --password [[SECRET]]`,
    or set `CHAINCTL_REGISTRY_USERNAME` / `CHAINCTL_REGISTRY_PASSWORD`.
- **From `~/.netrc`**: Credentials for the registry host are read from `~/.netrc`
  (or `$NETRC`); refer to [.netrc for authentication](/chainguard/libraries/introduction/access/#netrc).
  Pass `--ignore-netrc` to skip an unrelated entry.

When you target a repository manager with `--registry-url` (for example
Artifactory or JFrog), authenticate with **that** registry's credentials —
`--username`/`--password`, the `CHAINCTL_REGISTRY_USERNAME` /
`CHAINCTL_REGISTRY_PASSWORD` environment variables, or a matching `~/.netrc`
entry. Chainguard-scoped tokens are never sent to third-party hosts.

By default, Chainguard hashes are appended alongside existing upstream hashes. After updating the lockfiles, to switch your environment to use Chainguard packages, configure your tool to use the Chainguard index and reinstall. The command will output
a "Next steps" section that includes the tool-specific command for reinstalling.

<a id="pip"></a>

### pip

The [pip tool](https://pip.pypa.io/en/stable/) is the most widely used utility
for installing Python packages. In this section, we use the credentials from
your organization's repository manager to configure `pip` to ingest dependencies
from Chainguard Libraries.

First, clear your local `pip` cache to ensure that packages are sourced
from Chainguard Libraries for Python:

```shell
pip cache purge
```

#### Using a repository manager

To update `pip` to use our repository manager's URL globally, create or edit
your `~/.pip/pip.conf` file. You may need to create the `~/.pip` folder as
well. For example:

```sh
mkdir -p ~/.pip
nano ~/.pip/pip.conf
```

Update this configuration file with the following, replacing `[[REPOSITORY_URL]]`
with the URL provided by your repository manager including the `simple/`
context:

```pip.conf
[global]
index-url = [[REPOSITORY_URL]]
```

Updating this global configuration affects all projects built on the
workstation. Alternately, if your project uses a `requirements.txt` file in
projects, you can add the following to it to configure on a project-by-project
basis:

```
--index-url [[REPOSITORY_URL]]
package-name==version
```

Note the different syntax for `index-url` in the two files.

Refer to the official documentation for [configuring authentication with
pip](https://pip.pypa.io/en/stable/topics/authentication/) if you are not using
[.netrc for authentication](/chainguard/libraries/introduction/access/#netrc).

#### Using direct access

When using [direct access](#direct-access) to the Chainguard Libraries for
Python repository with `pip`, you must ensure the following are set in your
configuration file:

- Replace any `/` in the username value `[[IDENTITY_ID]]` with `_`.
- Ensure the `simple` context is used for the URL.
- The password value `[[PULL_TOKEN]]` remains unchanged.

Example for `requirements.txt`:

```
--index-url https://[[IDENTITY_ID]]:[[PULL_TOKEN]]@libraries.cgr.dev/python/simple/
```

Example for `~/.pip/pip.conf`:

```
[global]
index-url = https://[[IDENTITY_ID]]:[[PULL_TOKEN]]@libraries.cgr.dev/python/simple/
```

`pip` installs Python libraries from one main repository URL, set with
`index-url`, and one or more additional repositories, set with
`extra-index-url`. To use remediated versions, keep the standard Chainguard
Libraries index as `index-url` and add the remediated index with
`extra-index-url`. The following example uses authentication from a local
`.netrc` file:

```
--index-url https://libraries.cgr.dev/python/simple/
--extra-index-url https://libraries.cgr.dev/python-remediated/simple/
```

`pip` doesn't give priority to `index-url` over `extra-index-url`. It collects
the versions from all configured indexes and installs the latest version that
matches your requirement. Remediated versions are still selected, because
`pip` treats a version such as `2.0.0+cgr.1` as later than `2.0.0`, and a
requirement such as `flask==2.0.0` matches both.

If you need to control which index is used for a package, use uv or Poetry,
detailed in the following sections, which support index priority.

Refer to a demonstration using `pip` under [Minimal example projects](#pip-minimal).

<a id="poetry"></a>

### Poetry

[Poetry](https://python-poetry.org/) helps you declare, manage, and install
dependencies of Python projects, and can be used with Chainguard Libraries for
Python."

List the Python package caches used by your Poetry project:

```shell
poetry cache list
```

The following commands clear the default cache, the cache for a repository named
`pypi`, and the cache of packages of the repo `python-all` from your repository
manager as configured in [the global
configuration](/chainguard/libraries/python/global-configuration/):

```shell
poetry cache clear --all _default_cache
poetry cache clear --all pypi
poetry cache clear --all python-all
```

#### Using a repository manager

Set up HTTP authentication to the repository `python-all` on your repository
manager with the username `example` and the password `secret` in your project
directory:

```shell
poetry config http-basic.python-all example secret
```

The authentication is used for the `python-all` repository that you add to the
`pyproject.toml` with the following command:

```shell
poetry source add python-all https://repo.example.com/../python-all/simple/
```

Example URLs including the required `simple` context:

- JFrog Artifactory: `https://example.jfrog.io/artifactory/api/pypi/python-all/simple/`
- Sonatype Nexus: `https://repo.example.com:8443/repository/python-all/simple/`

The following configuration is added:

```toml
[[tool.poetry.source]]
name = "python-all"
url = "https://repo.example.com/../python-all/simple/"
priority = "primary"
```

Trigger a new download of the dependencies:

```shell
poetry install
```

If necessary, you can fix or even regenerate your `poetry.lock` file:

```shell
poetry lock
poetry lock --regenerate
```

Regenerating re-resolves your dependencies, so it can change your pinned versions, and a release still inside your configured cooldown window returns a 404 error. See [Update your lockfile](/chainguard/libraries/python/migration/#step-2-update-your-lockfile).

Proceed to build your project:

```shell
poetry build
```

#### Using direct access

For [direct access](#direct-access) to Chainguard Libraries for Python with
Poetry, use your username `[[IDENTITY_ID]]` and password
`[[PULL_TOKEN]]` values from the pull token creation and the URL with the
simple context `https://libraries.cgr.dev/python/simple/`:

In order to install Python libraries from multiple repositories with Chainguard
Libraries for Python as the priority, `poetry` supports setting a [primary
package
source](https://python-poetry.org/docs/repositories/#project-configuration). You
can use this to configure Chainguard Libraries for Python as the first choice
for any library access, remediated packages from Chainguard as another choices
and a fallback to the PyPI public index for any missing packages:

```shell
poetry config http-basic.chainguard [[IDENTITY_ID]] [[PULL_TOKEN]]
```

The authentication is used for the `chainguard` repository that you add to the
`pyproject.toml` with the following command:

```shell
poetry source add --priority=primary chainguard https://libraries.cgr.dev/python/simple/
```

Optionally, add the remediated Python libraries as supplemental source:

```shell
poetry source add chainguard-remediated https://libraries.cgr.dev/python-remediated/simple/
```

If you require a fallback to PyPI, you can add it as supplemental source:

```shell
poetry source add PyPI
```

Alternatively, edit the `pyproject.toml` file directly:

```toml
[[tool.poetry.source]]
name = "chainguard-remediated"
url = "https://libraries.cgr.dev/python-remediated/simple"
priority = "primary"

[[tool.poetry.source]]
name = "chainguard"
url = "https://libraries.cgr.dev/python/simple"

[[tool.poetry.source]]
name = "PyPI"
```

The [Poetry documentation](https://python-poetry.org/docs/) contains more
information about your project build, dependencies, versions, and other aspects.

### uv

[uv](https://docs.astral.sh/uv) is a fast Python package and project manager
written in Rust. It uses PyPI by default, but also [supports the use of
alternative package indexes](https://docs.astral.sh/uv/configuration/indexes/).

#### Using a repository manager

To update your global configuration to use your organization's repository
manager with `uv`, create or edit the `~/.config/uv/uv.toml` configuration file.
You may also need to create the `~/.config/uv/` folder first. For example:

```sh
mkdir -p ~/.config/uv
nano ~/.config/uv/uv.toml
```

Add the following to your `uv` global configuration file:

```toml
[[tool.uv.index]]
name = "[[REPOSITORY_MANAGER_NAME]]"
url = "[[REPOSITORY_URL]]"
```

Replace `[[REPOSITORY_MANAGER_NAME]]` with the name for your repository, such as `corppypi`.

Replace the `[[REPOSITORY_URL]]` with the URL provided by your repository manager
including the `simple/` context.

Note that updating the global configuration affects all projects built on the
workstation. Alternately, you can update each project by adding the same
configuration in `pyproject.toml`.

Refer to the official documentation for [configuring authentication with
uv](https://docs.astral.sh/uv/configuration/authentication/) and [using
alternative package
indexes](https://docs.astral.sh/uv/guides/integration/alternative-indexes/) if
you are not using [.netrc for
authentication](/chainguard/libraries/introduction/access/#netrc).

#### Using direct access

For [direct access](#direct-access) to Chainguard Libraries for Python with
uv, use `.netrc`, environment variables, or embed credentials directly in the
index URL using your username `[[IDENTITY_ID]]` and password
`[[PULL_TOKEN]]` values from the pull token creation and the URL with the
simple context `https://libraries.cgr.dev/python/simple/`.

The recommended approach for CI/CD and shared configurations (including jobs
that run `uv sync --frozen`) is to use uv's native index-scoped environment
variables. Frozen sync can still query configured indexes, so CI must provide
credentials even when the lockfile is not being re-resolved. For a named index,
uv reads credentials from `UV_INDEX_[[NAME]]_USERNAME` and
`UV_INDEX_[[NAME]]_PASSWORD`, where `[[NAME]]` is the index name uppercased with
hyphens replaced by underscores. This avoids storing credentials in configuration files
while keeping the index configuration shareable.

For example, with an index named `chainguard`:

```shell
export UV_INDEX_CHAINGUARD_USERNAME=[[IDENTITY_ID]]
export UV_INDEX_CHAINGUARD_PASSWORD=[[PULL_TOKEN]]
```

Configure the index without embedded credentials in `pyproject.toml`:

```toml
[[tool.uv.index]]
name = "chainguard"
url = "https://libraries.cgr.dev/python/simple/"
default = true
authenticate = "always"
```

Or in `uv.toml`:

```toml
[[index]]
name = "chainguard"
url = "https://libraries.cgr.dev/python/simple/"
authenticate = "always"
```

Alternatively, embed credentials directly in the URL (avoid in shared or
version-controlled files):

Example for `pyproject.toml`:

```toml
[[tool.uv.index]]
name = "chainguard"
url = "https://[[IDENTITY_ID]]:[[PULL_TOKEN]]@libraries.cgr.dev/python/simple/"
default = true
```

Example for `uv.toml`:

```toml
[[index]]
url = "https://[[IDENTITY_ID]]:[[PULL_TOKEN]]@libraries.cgr.dev/python/simple/"
```

Refer to a demonstration using `uv` under [Minimal example projects](#uv-minimal).

#### Multiple indexes

In order to install Python libraries from multiple repositories with Chainguard
Libraries for Python as the priority, `uv` supports [searching across multiple
indexes](https://docs.astral.sh/uv/concepts/indexes/#searching-across-multiple-indexes).

You can use this to configure the remediated Chainguard Libraries for Python
index as the first choice for any library access, with a fallback to the
Chainguard Libraries for Python index. Choose the order that matches how your project should consume Python packages:

- Latest-major first: Put the standard Chainguard index first, then the remediated index. With `uv`'s default `first-index` strategy, a package available from the standard index is resolved there rather than from the remediated index.
- Remediated first: Put the remediated Chainguard index first, then the standard index. This makes a remediated package the preferred source when it is available.

For either layout, list Chainguard indexes before PyPI. To use PyPI only when a package is absent from both Chainguard indexes, configure PyPI explicitly as the default index:

```toml
[tool.uv]
index-strategy = "first-index"

[[tool.uv.index]]
name = "cgr-pr"
url = "https://libraries.cgr.dev/python-remediated/simple/"
authenticate = "always"

[[tool.uv.index]]
name = "cgr-p"
url = "https://libraries.cgr.dev/python/simple/"
authenticate = "always"

[[tool.uv.index]]
name = "pypi-fallback"
url = "https://pypi.org/simple/"
default = true
```

This example is **remediated-first**. For latest-major-first, swap the `cgr-pr`
and `cgr-p` entries. Keep the PyPI entry last and marked `default = true` in
either layout, because `default = true` means lowest priority, not highest.

The example uses `first-index`, which limits candidates to the first index that
returns a given package name. This gives protection against
dependency-confusion attacks, but a pinned version that Chainguard hasn't built
fails to resolve even when PyPI has it: once a Chainguard index returns the
package name, uv never consults PyPI for that package. Use `first-index` only
when every pinned version of a package that Chainguard builds is available from Chainguard.

To let PyPI fill version gaps while still preferring Chainguard, set
`index-strategy = "unsafe-first-match"`. uv then prefers the first index with a
compatible version and falls back to a later index only when the earlier ones
lack one. It keeps the Chainguard build when one fits and uses PyPI only for a
genuine version gap.

Don't set `index-strategy = "unsafe-best-match"` when PyPI is configured. That
strategy selects the best version across every index at once, so it can install
a newer PyPI version even when Chainguard has the package, which defeats
Chainguard preference.

Changing the index strategy fixes version gaps, not per-platform wheel gaps. If
a version exists but has no wheel for your operating system, architecture,
Python version, or C library — and no source distribution uv can build — no
index strategy resolves it. See [Runtime and build
requirements](/chainguard/libraries/python/overview/#runtime-and-build-requirements).

If you need packages that Chainguard hasn't built, prefer the [built-in upstream
fallback](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls)
over adding PyPI as an explicit index.

Run a build to observe the resolved packages. For example, the declared
dependency to `flask` version `2.0.0` results in the use of version `2.0.0+cgr.1`.

#### CI and `uv sync frozen`

`uv sync --frozen` verifies and installs from the existing lockfile without re-resolving it, but it is not an offline mode. The command can still query configured indexes when it needs a build backend or another package required to build a source distribution. A CI job that runs a frozen sync therefore still needs valid credentials for the configured indexes.

## Minimal example projects

<a id="uv-minimal"></a>

### uv

Use the following steps to create a minimal example project for uv with
Chainguard Libraries for Python. For testing purposes, you can use direct access
and environment variables as detailed in the [access
documentation](/chainguard/libraries/introduction/access/#use-environment-variables-for-pull-token-credentials).

> **Migrating an existing project?** If you have an existing uv lockfile with
> upstream hashes, use [`chainctl libraries update-hashes`](#updating-lockfile-hashes)
> to update hashes in place rather than starting from scratch.

**1. Configure credentials**

Once the environment variables are set, configure credentials in `~/.netrc`:

```bash
cat >> ~/.netrc << EOF
machine libraries.cgr.dev
login ${CHAINGUARD_PYTHON_IDENTITY_ID}
password ${CHAINGUARD_PYTHON_TOKEN}
EOF
chmod 600 ~/.netrc
```

> **Note**: The `machine libraries.cgr.dev` entry is shared across ecosystems.
> Make sure your entry is using a pull token with Python entitlement.

In this example, the global uv index is set to the Chainguard Python repositories
without embedded credentials, allowing uv to authenticate automatically using
`.netrc`.

Create the global index file `~/.config/uv/uv.toml` then open it in a text
editor such as `nano`:

```bash
mkdir -p ~/.config/uv
nano ~/.config/uv/uv.toml
```

Update it to include the remediated and standard Chainguard indexes:

```toml
[[index]]
url = "https://libraries.cgr.dev/python-remediated/simple/"
authenticate = "always"

[[index]]
url = "https://libraries.cgr.dev/python/simple/"
authenticate = "always"
```

**2. Initialize a new project**

This command creates a new directory, moves to the new directory, then initializes it with uv:

```bash
mkdir uv-example && cd $_
uv init
```

**3. Edit pyproject.toml**

Open `pyproject.toml` with a text editor, such as `nano`:

```bash
nano pyproject.toml
```

Add `flask==2.0.0` to the `dependencies` list in the `[project]` section, and add the following index configurations for the Python libraries to the end of the file:

```toml
[project]
name = "uv-example"
version = "0.1.0"
requires-python = ">=3.9"
dependencies = [
    "flask==2.0.0",
]

[tool.uv]
index-strategy = "first-index"

[[tool.uv.index]]
name = "cgr-pr"
url = "https://libraries.cgr.dev/python-remediated/simple/"
authenticate = "always"

[[tool.uv.index]]
name = "cgr-p"
url = "https://libraries.cgr.dev/python/simple/"
authenticate = "always"

[[tool.uv.index]]
name = "pypi-fallback"
url = "https://pypi.org/simple/"
default = true
```

This example uses `first-index`, which works here because `flask==2.0.0` is
available from Chainguard. If you pin a version Chainguard hasn't built, switch
to `index-strategy = "unsafe-first-match"` so uv falls back to PyPI for the
version gap. See [Multiple indexes](#multiple-indexes) for the trade-offs.

**4. Build the project**

Build the project and sync dependencies:

```bash
uv sync
```

Following this, confirm the patched Chainguard version of flask was resolved:

```bash
uv pip list | grep flask
```

The output should show `flask 2.0.0+cgr.1`, confirming the remediated version was installed.

#### Verify the project works as expected

To verify the installed packages were built by Chainguard, use `chainctl`:

```bash
chainctl libraries verify --detailed .venv/
```

A successfully verified project produces output similar to the following:

```bash
  - flask
    Status: Verified as built from source
    Details: Version: 2.0.0+cgr.1 (verified via per-package SBOM - built from source by Chainguard)
    Python package: flask==2.0.0+cgr.1
```

<a id="pip-minimal"></a>

### pip

Use the following steps to create a minimal example project for pip with Chainguard Libraries for Python.
For testing purposes, you can use direct access and environment variables as detailed in the [access
documentation](/chainguard/libraries/introduction/access/#use-environment-variables-for-pull-token-credentials).  

> **Migrating an existing project?** If you have an existing pip lockfile with
> upstream hashes, use [`chainctl libraries update-hashes`](#updating-lockfile-hashes)
> to update hashes in place rather than starting from scratch.

**1. Update your configuration to point to Chainguard**

Once the environment variables are set, update `~/.pip/pip.conf` to point to Chainguard Libraries.

You may need to create the `~/.pip` directory first:

```bash
mkdir -p ~/.pip
nano ~/.pip/pip.conf
```

In `~/.pip/pip.conf`, add the following:

```pip.conf
[global]
index-url = https://[[IDENTITY_ID]]:[[PULL_TOKEN]]@libraries.cgr.dev/python/simple/
```

> **Note**: Replace any `/` in your `[[IDENTITY_ID]]` value with `_` in the URL. The password value remains unchanged.

**2. Create a virtual environment**

Create a new directory, navigate to it, and create and activate a virtual environment:

```bash
mkdir pip-example && cd $_
python3 -m venv .venv
source .venv/bin/activate
```

**3. Add and install dependencies**

Create a `requirements.txt` file:

```bash
nano requirements.txt
```

In the `requirements.txt` file, add the following:

```requirements.txt
flask==2.0.0
```

Run the following command to install the dependencies:

```bash
pip install -r requirements.txt
```

#### Verify the project works as expected

To verify the installed packages were built by Chainguard, use `chainctl`:

```bash
chainctl libraries verify --detailed .venv/
```

A successfully verified project produces output similar to the following:

```output
Artifact: .venv/
Packages built by Chainguard: 5 of 9
...
  - flask
    Status: Verified as built from source
    Details: Version: 2.0.0 (verified via per-package SBOM - built from source by Chainguard)
    Python package: flask==2.0.0
```

Adjust the index URL to use your repository manager and add any other desired packages for further testing.
