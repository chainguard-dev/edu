---
title: "Chainguard Libraries access"
linktitle: "Access"
description: "Learn how to access Chainguard Libraries for enhanced security in Java and Python dependencies, including authentication and organization setup"
type: "article"
date: 2025-03-25T00:08:04+00:00
lastmod: 2026-12-15T15:50:34+00:00
draft: false
tags: ["Chainguard Libraries"]
menu:
  docs:
    parent: "introduction"
weight: 30
toc: true
aliases:
  - /chainguard/libraries/access/
---

Chainguard Libraries provide controlled access to security-enhanced Java and
Python dependencies through the unified Chainguard platform authentication
system. This guide explains how to access (download) Chainguard library artifacts for your organization.

## Getting started

### Prerequisites

- Ensure you have access to Chainguard Libraries.
    - If you are not a Chainguard user yet, create a Chainguard account. To add
an entitlement to Chainguard Libraries for your organization, contact your
Chainguard account team.
- If you have access to more than one Chainguard organization, confirm the name
of the one you want to use. You can then pass it to `chainctl` commands with the
`--parent` parameter.

### Direct access vs. artifact manager

There are two approaches to access: Using an artifact manager or
direct access.

#### Artifact manager

If your organization uses an artifact manager such as Cloudsmith, JFrog Artifactory, or Sonatype Nexus, you can set up and configure credentials once per language ecosystem. Then, all projects and developers automatically inherit
the configuration. This option suits organizations with multiple teams, and
provides centralized access controls and consistent uptime.

#### Direct access

Set up authentication directly in each project's build
configuration. This option allows for faster initial setup, but it does not
allow for global configuration. It requires configuration per project and
workstation, which creates more overhead as you scale across teams and projects.

An artifact manager authenticates to Chainguard Libraries with a pull token.
For direct access, you can use a session token or a pull token.

<a id="choose-auth"></a>

### Choose an authentication method

Chainguard Libraries supports both short-lived credentials and long-lived pull
tokens. Chainguard recommends short-lived credentials where your tools and
workflows support them, because they expire on their own and are tied to a
person or workload. Pull tokens work with every build tool and artifact
manager.

| Option | How it works | Lifetime | Good fit |
| --- | --- | --- | --- |
| Session token with a `chainctl` helper (recommended) | Chainguard provides authentication helpers that retrieve a token using `chainctl`. Helpers are available for Python ([Python keyring provider](#python-keyring)), JavaScript ([`chainctl auth configure-npm`](/chainguard/libraries/javascript/build-configuration/)), and .NET ([`chainctl auth configure nuget`](/chainguard/libraries/dotnet/build-configuration/)). | Up to one hour | Workstations with direct access, with the use of a `chainctl` helper |
| Session token from `chainctl auth token` | You supply the token to your build tool as a password, and get a new one when it expires. | Up to one hour | Scripts and short sessions with build tools that have no helper |
| Assumable identity (recommended for CI/CD) | Your CI/CD platform exchanges its OIDC token for a Chainguard token. See [assumable identities](/platform/administration/assumable-ids/assumable-ids/). | Up to one hour | CI/CD platforms that support OIDC, such as GitHub Actions |
| [Pull token](#pull-token) | A username and password for an identity that can only pull. Store it in a secrets manager or password manager and load it from [environment variables](#env). | The TTL you set, 30 days by default and up to 365 days | Any build tool, artifact managers, CI/CD platforms without OIDC, and teams that share one credential |

For guidance that applies to every option, see [Credential
guidelines](#credential-guidelines).

A check in [Chainguard Checks](/chainguard/checks/overview/) doesn't need a pull token. It can download JavaScript and Python libraries through a [workload identity](/chainguard/checks/identity-and-trust/#chainguard-hosts) that holds the `libraries.javascript.pull` or `libraries.python.pull` role. A [Chainguard Workspaces](/chainguard/workspaces/overview/) session has no credential for Chainguard Libraries, as described in [Credentials a session can't supply](/chainguard/workspaces/credentials/#credentials-a-session-cant-supply).

### Initial authentication

Once your user account is created and access is confirmed, [install the
Chainguard Control `chainctl` command line
tool](/platform/chainctl-usage/how-to-install-chainctl/) and log in to your
account:

```shell
chainctl auth login
```

{{< blurb/chainctl-auth >}}

After authentication in a browser window, a successful login displays a message
and a token:

```output
Successfully exchanged token.
Valid! Id: 8a4141a........7d9904d98c
```

<a id="roles"></a>

## Roles for Chainguard Libraries

You grant access to Chainguard Libraries with roles. A role is a set of
capabilities, and each capability allows one action. Bind the role a task needs
to the user, group, or [assumable
identity](/platform/administration/assumable-ids/assumable-ids/) that performs
it.

Each ecosystem has its own pull, push, and pull token creator roles. In the
following table, replace `[[ECOSYSTEM]]` with the language ecosystem, such as
`java`, `javascript`, `python`, `go`, or `dotnet`.

| Task | Role |
| --- | --- |
| Download packages | `libraries.[[ECOSYSTEM]].pull`, `owner`, or `limited_owner` |
| Create [pull tokens](#pull-token) | `libraries.[[ECOSYSTEM]].pull_token_creator`, `owner`, or `limited_owner` |
| Upload packages | `libraries.[[ECOSYSTEM]].push` or `owner`. The push role includes everything in the `libraries.[[ECOSYSTEM]].pull` role. |
| List [library policies](#policy) | `owner`, `limited_owner`, `editor`, or `viewer` |
| Create, update, delete, and bind library policies | `owner`, or a [custom role](#custom-policy-role) |

If you have a Starter organization, the person who created the organization
has the `limited_owner` role. The `limited_owner` role can download packages, create
pull tokens, and list policies, but it can't change policies.

The `editor` and `viewer` roles can't download packages. To let someone with
one of those roles download, also bind the `libraries.[[ECOSYSTEM]].pull` role.

<a id="custom-policy-role"></a>

### Let a non-owner manage library policies

The `owner` role is the only built-in role that can change library policies.
To let someone manage policies without making them an owner, create a [custom
role](/platform/administration/iam-organizations/roles-role-bindings/roles-role-bindings/#managing-custom-roles)
with the policy capabilities, and bind it to that user or group:

```shell
chainctl iam roles create library-policy-admin \
  --capabilities=groups.list,libraries.policy.create,libraries.policy.update,libraries.policy.delete,libraries.policy.list,libraries.policy.binding.create,libraries.policy.binding.update,libraries.policy.binding.delete,libraries.policy.binding.list
```

For each capability and the built-in roles that hold it, see the [capabilities
reference](/platform/administration/iam-organizations/roles-role-bindings/capabilities-reference/).

<a id="session-tokens"></a>

## Session tokens and pull tokens

Chainguard Libraries accepts two kinds of credentials:

- **Session token**: a token from your own `chainctl` login, scoped to
  `libraries.cgr.dev`. It's valid for up to one hour, pulls are associated with
  your user, and you can end the session with [`chainctl auth sessions
  revoke`](/platform/chainctl/chainctl-docs/chainctl_auth_sessions_revoke/).
  Getting one needs no permissions beyond pull access, and every machine that
  uses it needs `chainctl`.
- **Pull token**: a username and password for a separate identity that holds
  only a pull role. It works in any tool that supports basic authentication and
  doesn't need `chainctl`, but it stays valid until its TTL ends or you delete
  it. Creating one requires the `pull_token_creator` role for the ecosystem,
  `owner`, or `limited_owner`. For details, see
  [Creating pull tokens for libraries](#pull-token).

Build tools get session tokens from `chainctl` in the following ways:

- The [Python keyring provider](#python-keyring) runs `chainctl auth token
  --audience=libraries.cgr.dev` each time pip or uv needs credentials, so no
  token is written to your configuration files.
- [`chainctl auth
  configure-npm`](/platform/chainctl/chainctl-docs/chainctl_auth_configure-npm/)
  writes your session token to the project `.npmrc`. Re-run the command when
  the token expires.
- [`chainctl auth configure
  nuget`](/chainguard/libraries/dotnet/build-configuration/) writes your session
  token to the NuGet configuration file. Re-run the command when the token
  expires.
- Other build tools, such as Maven, Gradle, and Go, accept a session token in
  place of a pull token. Use `_token` as the username and the output of
  [`chainctl auth
  token`](/platform/chainctl/chainctl-docs/chainctl_auth_token/) as the
  password. For example, set the environment variables that the [Java build
  configuration](/chainguard/libraries/java/build-configuration/) uses:

  ```shell
  export CHAINGUARD_JAVA_IDENTITY_ID=_token
  export CHAINGUARD_JAVA_TOKEN="$(chainctl auth token --audience=libraries.cgr.dev)"
  ```

  Run the commands again when the token expires.

You don't need a background service to keep session tokens current. When a
cached token expires, `chainctl auth token` renews it from the cached refresh
token. The Python keyring provider runs that command, so it gets the renewed
token too. A token that was already copied into a file or an environment
variable, such as `.npmrc`, the NuGet configuration file, or
`CHAINGUARD_JAVA_TOKEN`, doesn't update, so re-run the command that wrote it.

If you installed the token refresh service in the past, it's deprecated, and
you can remove it with [`chainctl auth configure-refresh-service
uninstall`](/platform/chainctl/chainctl-docs/chainctl_auth_configure-refresh-service_uninstall/).

<a id="credential-guidelines"></a>

### Credential guidelines

Follow these guidelines for whichever option you choose:

- Commit the registry URL to your project, but do not commit credentials. Keep
  authentication lines, such as `_auth` and `_authToken` entries in `.npmrc`,
  out of version control.
- Prefer short-lived credentials where your build tools and workflows support
  them.
- Store pull tokens in a secrets manager or password manager, and load them
  from [environment variables](#env) instead of writing them into configuration
  files. A team can share one pull token this way.
- Set the shortest pull token TTL that fits how often you can rotate it,
  replace the token before it expires, and [delete expired
  tokens](#pull-token-management).
- Limit who can create pull tokens, so you know where each one is used.
- Give CI/CD pipelines and other automated workloads, such as AI agents that
  run outside a workstation, their own credential, ideally an assumable
  identity, instead of an engineer's session token or a team's shared pull
  token.

<a id="pull-token"></a>

## Creating pull tokens for libraries

Pull tokens authenticate requests to download library artifacts from Chainguard. You can create the pull tokens:

- With [the chainctl command](#creating-pull-tokens-with-chainctl), or
- [Using the Chainguard
  console](#creating-pull-tokens-with-the-chainguard-console).

For environments where short-lived credentials are not suitable, such as some
CI/CD platforms, you can generate a pull token, which provides longer-lived
access to Chainguard Libraries.

To create a pull token, your organization needs the relevant
[entitlement](#entitlement) for the ecosystem, and you need one of these roles:
`libraries.[[ECOSYSTEM]].pull_token_creator`, `owner`, or `limited_owner`.

### Creating pull tokens with chainctl

Create a new pull token for the Chainguard Libraries for Java with the [chainctl
auth pull-token](/platform/chainctl/chainctl-docs/chainctl_auth_pull-token/)
command:

```shell
chainctl auth pull-token --repository=java --ttl=8670h
```

- `--repository=java`: retrieve the token for use with [Chainguard Libraries for
  Java](/chainguard/libraries/java/overview/). Use `python` for a token to use
  [Chainguard Libraries for Python](/chainguard/libraries/python/overview/) and
  `javascript` for a token to use [Chainguard Libraries for
  JavaScript](/chainguard/libraries/javascript/overview/).
- `--ttl=8670h`: set the duration for the validity of the token, defaults to
  `720h` (equivalent to 30 days), maximum valid value is `8760h` (equivalent to
  365 days), valid unit strings range from nanoseconds to hours and are `ns`,
  `us`, `ms`, `s`, `m`, and `h`.

Use the optional `--name` flag to supply a meaningful and short name for the
token, to be able to locate it easier at a later stage.

If you belong to a single organization, `chainctl` selects it automatically. If
you have access to more than one, it asks “With which location is the pull token
associated?” Use the arrow keys to select the organization that has the
entitlement to access Chainguard Libraries for Java, and press `/` to filter the
list. Pass `--parent=[[ORGANIZATION]]` to skip the prompt.

`chainctl` returns a username and password suitable for basic authentication in
the response:

```output
Username: [[IDENTITY_ID]]

Password: [[PULL_TOKEN]]
```

### Creating pull tokens with the Chainguard Console

Follow these steps to create a pull token for Chainguard Libraries in the
Chainguard console:

1. Use your authentication details to access the console at
  [https://console.chainguard.dev/](https://console.chainguard.dev/).
2. In the left-hand navigation, click **Overview**.
3. Click the **Manage pull tokens** link, then click **Create token**.
    - Alternatively, select **Access Tokens** from the menu on the
      **Settings** page.
4. Configure the access token:
    - **Name**: Provide a name. The name can later be used to locate the token
  in the list.
    - **Description**: Optionally provide a description of the token.
    - **Access**: Choose the library that this token should access.
    - **Expiration**: Set an expiration date for the token. The default is 30
      days.
5. Click **Create token**.
6. When the username and password values are displayed, save them in a secure
   location. You need them to use the pull token, and the console doesn't
   display them again.

## Pull token characteristics and use

The username is the identity ID of the pull token identity that `chainctl` just
created, and the password is the token itself. `chainctl` labels the same two
values `identity_id` and `token` with `--output=json`, and
`CHAINGUARD_JAVA_IDENTITY_ID` and `CHAINGUARD_JAVA_TOKEN` with `--output=env`.
Refer to [pull token output formats and credential
names](/platform/chainctl-usage/pull-token-output/) for the full mapping.

The returned username and password combination is a new credential set in the
organization that is independent of the account used to create and retrieve the
credential set. It is therefore suitable for use in any service application,
such as a repository manager or a build tool that is not tied to a specific
user. For individual development with direct access, prefer a [session
token](#session-tokens) where your build tool supports it.

A pull token created for the organization works on every URL in the
organization, including the URLs of its named repositories. A pull token
created for a named repository works only on that repository's URL. Named
repositories are in beta; refer to [Repositories](/chainguard/libraries/repositories/overview/).

To use the pull token in another environment, supply the username and password
for basic authentication. Note that the actual returned values are much longer.

{{< note >}}
Chainguard does not offer an SLA for uptime availability of the
Chainguard Libraries repositories at `libraries.cgr.dev`. To reduce production
risk and ensure reliability, we recommend proxying the repositories through
your own artifact repository whenever possible.
{{< /note >}}

For artifact manager setup, see the global configuration guides:

- [Java](/chainguard/libraries/java/global-configuration/)
- [JavaScript](/chainguard/libraries/javascript/global-configuration/)
- [Python](/chainguard/libraries/python/global-configuration/)

For direct access, see the build configuration guides:

- [Java](/chainguard/libraries/java/build-configuration/)
- [JavaScript](/chainguard/libraries/javascript/build-configuration/)
- [Python](/chainguard/libraries/python/build-configuration/)

<a name="env"></a>

### Use environment variables for pull token credentials

Using environment variables for username and password is more secure than hard
coding the values in configuration files. In addition, you can use the same
configuration and files for all users to simplify setup and reduce errors.

Use the `env` environment output option to create a snippet for a new token
suitable for integration in a script.

```shell
$ chainctl auth pull-token --output env --repository=java
export CHAINGUARD_JAVA_IDENTITY_ID=[[IDENTITY_ID]]
export CHAINGUARD_JAVA_TOKEN=[[PULL_TOKEN]]
```

Combine the call with `eval` to populate the environment variables directly by
calling `chainctl`:

```shell
eval $(chainctl auth pull-token --output env --repository=java)
```

Equivalent commands for Python and JavaScript are supported and result in values
for the `CHAINGUARD_PYTHON_IDENTITY_ID`/`CHAINGUARD_PYTHON_TOKEN` and
`CHAINGUARD_JAVASCRIPT_IDENTITY_ID`/`CHAINGUARD_JAVASCRIPT_TOKEN` variables.

Use the export commands in a `~/.env` or similar file or use your preferred
secrets management application to reuse the token in multiple sessions. Source
the file or load the secrets from the app to have access to the tokens in your
shell session, including build configurations file that can load from
environment variables, for example a Maven `settings.xml` file.

Running this command as part of a login script or some other automation allows
your organization to replace actual username and password values in your build
tool configuration with environment variable placeholders:

- [Java build tool
  configuration](/chainguard/libraries/java/build-configuration/)
- [JavaScript build tool
  configuration](/chainguard/libraries/javascript/build-configuration/)
- [Python build tool
  configuration](/chainguard/libraries/python/build-configuration/)

#### uv index-scoped environment variables

When using `uv` for Python, you can supply credentials through index-scoped
environment variables instead of a shared secrets file or `.netrc`. For a named
index, uv reads `UV_INDEX_[[NAME]]_USERNAME` and `UV_INDEX_[[NAME]]_PASSWORD`, where
`[[NAME]]` is the index name uppercased with hyphens replaced by underscores.

For an index named `chainguard`, set:

```shell
export UV_INDEX_CHAINGUARD_USERNAME="${CHAINGUARD_PYTHON_IDENTITY_ID}"
export UV_INDEX_CHAINGUARD_PASSWORD="${CHAINGUARD_PYTHON_TOKEN}"
```

This pairs well with the `eval` approach above: generate the
`CHAINGUARD_PYTHON_IDENTITY_ID` and `CHAINGUARD_PYTHON_TOKEN` variables, then
map them to uv's index-scoped names. Refer to the [uv build
configuration](/chainguard/libraries/python/build-configuration/#uv) for index
setup details.

<a id="netrc"></a>

### .netrc for authentication

[curl](https://curl.se/) and a number of other tools support configuration of
username and password authentication details for a specific domain in the
[`.netrc`
file](https://www.gnu.org/software/inetutils/manual/html_node/The-_002enetrc-file.html),
typically located in the user's home directory.

Use this approach for authentication to a repository manager in your
organization or to Chainguard Libraries directly, for example with [pip and
others for Chainguard Libraries for
Python](/chainguard/libraries/python/build-configuration/#pip), with [bazel for
Chainguard Libraries for
Java](/chainguard/libraries/java/build-configuration/#bazel) or for manual
testing with curl.

The following example shows a suitable setup for a repo manager available at
`repo.example.com`. Replace `[[REPOSITORY_MANAGER_USERNAME]]` and `[[REPOSITORY_MANAGER_PASSWORD]]` with your repository manager credentials:

```bash
machine repo.example.com
login [[REPOSITORY_MANAGER_USERNAME]]
password [[REPOSITORY_MANAGER_PASSWORD]]
```

For a direct connection to Chainguard Libraries, for example for testing with
curl, use the following example with the username
`[[IDENTITY_ID]]` and password `[[PULL_TOKEN]]` value for
the pull token for the desired language ecosystem:

```bash
machine libraries.cgr.dev
login [[IDENTITY_ID]]
password [[PULL_TOKEN]]
```

Note that the long string for the password value must use only one line.

When you use this `.netrc` file in a container build, mount it as a build secret rather than copying it into an image layer. See [Container builds](/chainguard/libraries/policies-and-security/build-containers/).

### Verification

Use the credentials for manual testing in a browser or with a script and curl if
you know the URL for a specific library artifact. Refer to the following
sections for more details:

- [Technical details and manual testing for Java
  libraries](/chainguard/libraries/java/overview/#technical-details)
- [Technical details and manual testing for JavaScript
  libraries](/chainguard/libraries/javascript/overview/#technical-details)
- [Technical details and manual testing for Python
  libraries](/chainguard/libraries/python/overview/#technical-details)
- [Use environment variables](#env)
- [.netrc for authentication](#netrc)

<a id="python-keyring"></a>

## Python keyring provider

Python users can leverage an alternative to pull tokens. The [Chainguard keyring
implementation](https://github.com/chainguard-dev/keyrings-chainguard-libraries)
provides short-lived credentials from supported environments, such as local
development and CI/CD platforms that can use [assumable
identities](/platform/administration/assumable-ids/assumable-ids/). For GitHub
Actions, follow
[Create an assumable identity for a GitHub Actions workflow](/platform/administration/assumable-ids/identity-examples/github-identity/)
and bind the `libraries.python.pull` role.

Where possible, Chainguard recommends using short-lived credentials to access
Chainguard Libraries.

To set up the keyring, install the `keyrings-chainguard-libraries` package:

```shell
pip install keyrings-chainguard-libraries
```

*Note:* If you haven't set up access to Chainguard Libraries for Python, the
above command installs the package from PyPI. After installing and configuring
Chainguard Libraries for Python, you can get the private package again, to get
the package built by Chainguard. To re-install the package:

```bash
pip install keyrings-chainguard-libraries --ignore-installed --no-cache-dir
```

Once the keyring package is installed, when you request to install packages from
Chainguard Libraries for Python, the keyring automatically retrieves short-lived
credentials for you, using `chainctl`. The keyring requires `chainctl` to be
installed and logged in on the same machine. It holds the token in memory only,
and it works only for requests that go directly to `libraries.cgr.dev`, not
through an artifact manager. To reduce how often you need to log in again, pair
it with the [token refresh service](#session-tokens).

To use the keyring with a project `uv`, install the keyring:

```shell
uv pip install keyrings-chainguard-libraries
```

*Note:* If you haven't set up access to Chainguard Libraries for Python, the
above command installs the package from PyPI. After installing and configuring
Chainguard Libraries for Python, you can get the private package again, to get
the package built by Chainguard. To re-install the package:

```shell
uv pip install keyrings-chainguard-libraries --reinstall --no-cache
```

By default, [uv disables keyring
auth](https://docs.astral.sh/uv/reference/settings/#keyring-provider).

To enable it in the global uv.toml:

```toml
keyring-provider = "subprocess"
```

To enable it in a project-specific pyproject.toml:

```toml
[tool.uv]
keyring-provider = "subprocess"
```

<a id="pull-token-management"></a>

## Pull token management

Pull tokens are separate identities with username and password that are used for
access to Chainguard Libraries. The tokens have a limited Time to Live (TTL)
with a default of 30 days and a maximum TTL of 365 days.

As a result, pull tokens become invalid after the TTL and are flagged as
expired. For your use of Chainguard Libraries you must replace the token with a
new one.

Expired tokens can no longer be used for access to Chainguard Libraries, but
otherwise do not cause any issues and continue to exist until you delete them.

Inspect all pull tokens for your organization in the Chainguard console:

- Use your authentication details to access the console at
  [https://console.chainguard.dev/](https://console.chainguard.dev/).
- Select **Overview** in the left-hand navigation.
- Select the **Manage pull tokens** link.
    - Alternatively, select **Settings** in the left-hand navigation, and select
    **Access Tokens** in the menu on the settings page.

The list includes the following columns:

- **Name** - the name of the pull token. Expired pull tokens show an
  **Expired** warning.
- **Description** - the description of the pull token.
- **Access** - what the pull token can pull, such as **Java Libraries**.
- **Created** - the date when the pull token was created.
- **Expiration** - string description of the expiration status of the token,
  such as *in 8 months* or *4 days ago*.
- **Actions** - menu button to perform actions on the pull token: **Delete**
  and **Edit**.

Use the action to remove a pull token:

- Locate the row of the desired pull token, typically an expired token.
- Use the menu button in the **Actions** column of the same row and select
  **Delete**.
- Confirm the deletion in the dialog by pressing **Delete pull token**.

Alternatively use chainctl with the [auth
pull-token](/platform/chainctl/chainctl-docs/chainctl_auth_pull-token/) and
[iam identities](/platform/chainctl/chainctl-docs/chainctl_iam_identities/)
commands for various inspection and management tasks.

List all pull tokens with the `list` command:

```shell
chainctl auth pull-token list
```

The displayed list includes the following columns:

- **ID** - the identifying username of the pull token
- **NAME** - the name of the pull token
- **DESCRIPTION** - the description of the pull token
- **ROLES** - the assigned organization and role for the pull token. The value
  shows the name of the organization separate from the role with a colon. Valid
  roles are all pull authorization from for apk packages `apk.pull`, container
  images `registry.pull`, Python libraries `libraries.python.pull`, Java
  libraries `libraries.java.pull`, and JavaScript libraries
  `libraries.javascript.pull` .
- **EXPIRES** - the number of days until the end of the TTL period. Negative
  values indicate expired tokens.

List all pull tokens for Chainguard Libraries for Java that are not yet expired:

```shell
chainctl auth pull-token list --repository=java
```

List all expired pull tokens for Chainguard Libraries for Python:

```shell
chainctl auth pull-token list --repository=python --expired=true
```

Use the [delete command for IAM
identities](/platform/chainctl/chainctl-docs/chainctl_iam_identities_delete/)
to delete a specific pull token using its ID `45a0c61ea6fd97...`:

```shell
chainctl iam identities delete 45a0c61ea6fd97...
```

Use the `--expired` flag with the identifier or name of your organization,
`example` in this sample, to remove all expired static identities, including
expired pull tokens:

```shell
chainctl iam ids rm --expired --parent=example
```

<a id="entitlement"></a>

## Manage library entitlements

An entitlement grants your organization access to a Chainguard Libraries
ecosystem. To add or remove an entitlement, contact your Chainguard account
team.

Once your organization is entitled to an ecosystem, you can list your
entitlements and change their upstream fallback policy yourself with [`chainctl
libraries entitlements`](/platform/chainctl/chainctl-docs/chainctl_libraries_entitlements/).

### Enable upstream fallback

New entitlements have [upstream
fallback](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls)
on by default. To turn on upstream fallback for an entitlement that has it off,
use the `--policy` flag:

```bash
chainctl libraries entitlements create --ecosystems=JAVASCRIPT --policy=CHAINGUARD_AND_UPSTREAM
```

To change the upstream fallback policy on an existing entitlement, rerun the
command with the new `--policy` value. For example, `--policy=CHAINGUARD` serves
only Chainguard-built packages.

### List entitlements

You can verify entitlements for your organization `example.com` to verify which ecosystems are enabled:

```shell
chainctl libraries entitlements list
```

The output includes the ecosystem and configured policy in the table:

```output
Ecosystem Library Entitlements for example (45a0...p7q)

                            ID                             | ECOSYSTEM  |             POLICY
-----------------------------------------------------------|------------|--------------------------------
 45a0c61a2b3c4d5e6f7g8h9i0j1k2l3m4n5o6p7q/12345abc67890 | JAVASCRIPT | POLICY_CHAINGUARD_AND_UPSTREAM
 45a0c61a2b3c4d5e6f7g8h9i0j1k2l3m4n5o6p7q/45678abc67890 | JAVA       | POLICY_CHAINGUARD
 45a0c61a2b3c4d5e6f7g8h9i0j1k2l3m4n5o6p7q/56789abc67890 | PYTHON     | POLICY_CHAINGUARD
```

<a id="policy"></a>

## Manage library policies

Users with the `owner` role can create, update, enable, disable, and list library policies. On the Starter and Team plans, they use [`chainctl policy`](/platform/chainctl/chainctl-docs/chainctl_policy/) commands. On the Enterprise plan, they use [`chainctl libraries policy`](/platform/chainctl/chainctl-docs/chainctl_libraries_policy/) commands. Users with the `limited_owner`, `editor`, or `viewer` role can list them. To let someone else change policies, see [Let a non-owner manage library policies](#custom-policy-role). These policies apply to all packages pulled through Chainguard Repository. The [upstream fallback](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls) must be enabled for an ecosystem in order to use policies.

Learn about how to manage policies in the [Libraries policies page](/chainguard/chainguard-repository/library-policies/).
