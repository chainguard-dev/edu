---
title: "Chainguard Libraries repositories overview"
linktitle: "Repositories overview"
description: "Create named repositories in Chainguard Libraries, each with its own URL and upstream fallback setting"
type: "article"
date: 2026-11-12T09:00:00+00:00
lastmod: 2026-12-18T09:00:00+00:00
draft: false
tags: ["Chainguard Libraries", "Overview"]
weight: 10
toc: true
---

{{< beta feature="Repositories in Chainguard Libraries" >}}

## How repositories work

Chainguard Libraries gives your organization one URL per ecosystem, such as
`https://libraries.cgr.dev/javascript/` for JavaScript. Each URL serves
packages that Chainguard builds from source. If your organization turned on
[upstream
fallback](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls),
it also serves packages from the public registry, such as the public npm
registry, that Chainguard hasn't built.

These URLs are your organization's *default repository*. If you don't create
any other repository, nothing changes: the URLs keep working as before.

A *repository* is an additional, named set of URLs in the same organization.
Each repository has its own upstream fallback setting and can have its own
policy. In this beta, Chainguard Libraries serves repository URLs for
JavaScript, Java, Go, .NET, and Python. A common setup uses two repositories:

* A `prod` repository with upstream fallback off, so CI installs only packages
  that Chainguard builds.
* A `dev` repository with upstream fallback on, so engineers can install any
  package.

Repository URLs have the following form, where `example.com` is the
organization name and `prod` is the repository name:

| Ecosystem | Repository URL |
| --- | --- |
| JavaScript | `https://libraries.cgr.dev/javascript/~/example.com/prod/` |
| Java | `https://libraries.cgr.dev/java/~/example.com/prod/` |
| Java remediated builds | `https://libraries.cgr.dev/java-remediated/~/example.com/prod/` |
| Go | `https://libraries.cgr.dev/go/~/example.com/prod/` |
| .NET | `https://libraries.cgr.dev/dotnet/~/example.com/prod/v3/index.json` |
| Python | `https://libraries.cgr.dev/python/~/example.com/prod/simple/` |
| Python remediated builds | `https://libraries.cgr.dev/python-remediated/~/example.com/prod/simple/` |

To manage repositories, update `chainctl` to the latest release. Java
repositories need `chainctl` v0.2.408 or later. To see the default
repository's upstream list marked as read-only, use v0.2.431 or later; earlier
versions show the list without the read-only note. For instructions, refer to
[How to install `chainctl`](/platform/chainctl-usage/how-to-install-chainctl/).

## Plan limits

The number of repositories you can create depends on your plan:

| Plan | Repositories |
| --- | --- |
| Starter | The default repository only |
| Team | The default repository and one named repository |
| Enterprise | The default repository and as many named repositories as you need |

If you run `chainctl libraries repos create` in a Starter organization,
`chainctl` returns the following message:

```text
Starter plans include only the default repository; upgrade to Team for more.
```

## Create a repository

To create a repository named `prod`, run the following command:

```shell
chainctl libraries repos create prod
```

The output shows the repository URL for each ecosystem your organization is
entitled to, for example:

```text
Repository prod is ready.
URLs:
  JAVASCRIPT  https://libraries.cgr.dev/javascript/~/example.com/prod/
  JAVA        https://libraries.cgr.dev/java/~/example.com/prod/
```

Running `create` again with the same name doesn't fail or create a second
repository: `chainctl` prints that the existing repository is ready and shows
its URL.

A repository can't use the name of a folder that already exists in the
organization. `chainctl` returns an error instead of turning the existing folder
into a repository.

## View repositories

To list the repositories in an organization, run the following command:

```shell
chainctl libraries repos list
```

The output is a table with the `NAME`, `CREATED`, and `STATE` columns. The
list includes the default repository, named `default`, and every named
repository. A repository that's working shows the state `ready`.

To view the details of one repository, pass its name:

```shell
chainctl libraries repos describe prod
```

The output shows the repository's state, its creation time, the URL for each
ecosystem, and its upstream fallback setting: either `Upstream fallback: on`
or `Upstream fallback: off (every upstream registry is disabled)`.

A URL marked `(not serving yet)` belongs to an ecosystem that doesn't serve
repository URLs in this beta. Requests to it return HTTP `503` or HTTP
`403`, depending on the ecosystem.

To view the default repository, omit the name:

```shell
chainctl libraries repos describe
```

The output shows the default repository's URLs and the following line:

```text
This is the organization's default repository. Its upstream fallback follows the organization's Libraries entitlement.
```

## Turn upstream fallback on or off

Every repository lists the public npm registry as `npmjs`. A new repository
starts with `npmjs` enabled if your organization's Libraries entitlement
includes upstream fallback, and disabled if it doesn't.

Without that entitlement, upstream fallback stays off even if you enable
`npmjs`, and `describe` says so.

To view a repository's upstream registries, run the following command:

```shell
chainctl libraries repos upstreams list --parent example.com/prod --ecosystem javascript
```

To turn upstream fallback off, disable `npmjs`:

```shell
chainctl libraries repos upstreams disable npmjs --parent example.com/prod --ecosystem javascript
```

The command prints `Disabled upstream registry npmjs for JAVASCRIPT in
repository prod.` and a warning that upstream fallback is now off for
JavaScript.

A change to upstream fallback takes effect within about a minute. Chainguard
Libraries caches resolved package versions for one minute, so a pull right
after you disable `npmjs` can still return the upstream version.

To turn upstream fallback on again, enable `npmjs`:

```shell
chainctl libraries repos upstreams enable npmjs --parent example.com/prod --ecosystem javascript
```

With upstream fallback off, the repository serves packages that Chainguard
builds, and returns HTTP `404` for packages that Chainguard hasn't built. With
upstream fallback on, the repository serves both.

You can enable, disable, and reorder the upstream registries that Chainguard
provides. You can't add your own registries. If your organization downgrades
to Starter and keeps a named repository, you can disable an upstream registry
but not enable or reorder one.

The default repository's upstream list is read-only. It holds the upstream
registries that Chainguard provides, in the order they're tried. They're
enabled if your organization's Libraries entitlement includes upstream
fallback for the ecosystem, and disabled if it doesn't. To view it, pass the
organization alone, or `example.com/default`, as `--parent`:

```shell
chainctl libraries repos upstreams list --parent example.com --ecosystem java
```

For an organization whose entitlement includes upstream fallback for Java, the
output looks like the following:

```text
      NAME      |                          URL                           | ENABLED
----------------|--------------------------------------------------------|---------
 maven-central  | https://repo1.maven.org/maven2                         | yes
 google-maven   | https://dl.google.com/dl/android/maven2                | yes
 gradle-plugins | https://plugins.gradle.org/m2                          | yes
 confluent      | https://packages.confluent.io/maven                    | yes
 jboss-releases | https://repository.jboss.org/nexus/repository/releases | yes

Upstream fallback: on

The default repository's upstream list is read-only: it follows the organization's Libraries entitlement.
To enable, disable or reorder upstream registries, create a named repository with "chainctl libraries repos create".
```

You can't enable, disable, or reorder the default repository's upstream
registries. `chainctl` refuses with an error that points you to a named
repository. To change the order or turn an upstream registry off, [create a
named repository](#create-a-repository) and change its list instead.

With `-o json`, the output includes `"readOnly":true` for the default
repository.

### Java upstream registries

A Java repository lists five upstream registries, in this order:
`maven-central`, `google-maven`, `gradle-plugins`, `confluent`, and
`jboss-releases`. As with `npmjs`, a new repository starts with all five
enabled if your organization's Libraries entitlement includes upstream fallback
for Java, and disabled if it doesn't. The repository tries the enabled
registries in the order of the list. With none enabled, upstream fallback is
off for Java.

To view, disable, or enable a Java upstream registry, pass `--ecosystem java`:

```shell
chainctl libraries repos upstreams list --parent example.com/prod --ecosystem java
chainctl libraries repos upstreams disable google-maven --parent example.com/prod --ecosystem java
chainctl libraries repos upstreams enable google-maven --parent example.com/prod --ecosystem java
```

To change the order, list every registry once, the first tried first:

```shell
chainctl libraries repos upstreams reorder maven-central gradle-plugins google-maven confluent jboss-releases \
  --parent example.com/prod --ecosystem java
```

### Go upstream registry

A Go repository lists one upstream registry, `proxy-golang`, the public Go
module proxy. As with `npmjs`, a new repository starts with it enabled if your
organization's Libraries entitlement includes upstream fallback for Go, and
disabled if it doesn't.

To view, disable, or enable it, pass `--ecosystem go`:

```shell
chainctl libraries repos upstreams list --parent example.com/prod --ecosystem go
chainctl libraries repos upstreams disable proxy-golang --parent example.com/prod --ecosystem go
chainctl libraries repos upstreams enable proxy-golang --parent example.com/prod --ecosystem go
```

### .NET upstream registry

A .NET repository lists one upstream registry, `nuget`, the public NuGet
Gallery. As with `npmjs`, a new repository starts with it enabled if your
organization's Libraries entitlement includes upstream fallback for .NET, and
disabled if it doesn't.

To view, disable, or enable it, pass `--ecosystem dotnet`:

```shell
chainctl libraries repos upstreams list --parent example.com/prod --ecosystem dotnet
chainctl libraries repos upstreams disable nuget --parent example.com/prod --ecosystem dotnet
chainctl libraries repos upstreams enable nuget --parent example.com/prod --ecosystem dotnet
```

### Python upstream registry

A Python repository lists one upstream registry, `pypi`, the public Python
Package Index. As with `npmjs`, a new repository starts with it enabled if your
organization's Libraries entitlement includes upstream fallback for Python, and
disabled if it doesn't.

To view, disable, or enable it, pass `--ecosystem python`:

```shell
chainctl libraries repos upstreams list --parent example.com/prod --ecosystem python
chainctl libraries repos upstreams disable pypi --parent example.com/prod --ecosystem python
chainctl libraries repos upstreams enable pypi --parent example.com/prod --ecosystem python
```

## Configure credentials

Two kinds of pull token work with repositories:

* An organization pull token works on the default repository URL and on every
  repository URL in the organization.
* A pull token bound to a repository works only on that repository's URLs. On
  the default repository URL or on another repository's URL, the request
  returns HTTP `403`. A Java token bound to a repository works on both of its
  Java URLs, and a Python token on both of its Python URLs.

To create a pull token bound to the `prod` repository, run the following
command:

```shell
chainctl auth pull-token create --repository=javascript --parent example.com/prod --name ci-prod
```

For Java, pass `--repository=java`:

```shell
chainctl auth pull-token create --repository=java --parent example.com/prod --name ci-prod-java
```

For Go, pass `--repository=go`:

```shell
chainctl auth pull-token create --repository=go --parent example.com/prod --name ci-prod-go
```

For .NET, pass `--repository=dotnet`:

```shell
chainctl auth pull-token create --repository=dotnet --parent example.com/prod --name ci-prod-dotnet
```

For Python, pass `--repository=python`:

```shell
chainctl auth pull-token create --repository=python --parent example.com/prod --name ci-prod-python
```

For more information about pull tokens, refer to [Chainguard Libraries
access](/chainguard/libraries/introduction/access/).

## Configure JavaScript clients

The following sections show how to point JavaScript clients at a repository
URL.

### npm

To point npm at a repository and write a pull token in one step, run the
following command:

```shell
chainctl auth configure npm --pull-token --parent example.com/prod
```

The command writes a `.npmrc` file that contains the following lines:

```properties
registry=https://libraries.cgr.dev/javascript/~/example.com/prod/
//libraries.cgr.dev/javascript/:_auth=[[BASE64_ENCODED_TOKEN]]
//libraries.cgr.dev/javascript-upstream/:_auth=[[BASE64_ENCODED_TOKEN]]
```

npm matches credentials by URL prefix, so the credential keyed to
`//libraries.cgr.dev/javascript/` also covers the repository URL. If you run
the command again, it keeps the repository URL.

If the project already installed packages from the default repository, its
`package-lock.json` pins every package to the default repository URL, for
example:

```json
"resolved": "https://libraries.cgr.dev/javascript/lodash/-/lodash-4.17.21.tgz"
```

npm ignores `registry` for packages already in the lockfile and fetches each
`resolved` URL as written, so every request still goes to the default
repository. A pull token bound to the repository returns HTTP `403` there. An
organization pull token works, but npm installs from the default repository,
so the repository's upstream fallback setting never applies.

To fix this, regenerate the lockfile once:

```shell
rm package-lock.json && npm install
```

After that, every `resolved` URL is under the repository URL, and `npm ci`
pulls through the repository.

### pnpm

In `.npmrc`, set `registry` to the repository URL and key the credential to
either `//libraries.cgr.dev/javascript/` or `//libraries.cgr.dev/`. Both keys
work:

```properties
registry=https://libraries.cgr.dev/javascript/~/example.com/prod/
//libraries.cgr.dev/javascript/:_auth=[[BASE64_ENCODED_TOKEN]]
```

### Yarn Classic

In `.npmrc`, set `registry` to the repository URL, key the credential to the
full repository URL, and set `always-auth=true`:

```properties
registry=https://libraries.cgr.dev/javascript/~/example.com/prod/
//libraries.cgr.dev/javascript/~/example.com/prod/:_auth=[[BASE64_ENCODED_TOKEN]]
always-auth=true
```

Yarn Classic doesn't send a credential keyed to
`//libraries.cgr.dev/javascript/` to a repository URL. With that key, the
request fails with HTTP `401`, which Yarn Classic reports as `Couldn't find
package`.

### Yarn

In `.yarnrc.yml`, set `npmRegistryServer` to the repository URL. Add an
`npmRegistries` entry keyed by the same full URL, with `npmAuthIdent` and
`npmAlwaysAuth: true`:

```yaml
npmRegistryServer: "https://libraries.cgr.dev/javascript/~/example.com/prod/"
npmRegistries:
  "//libraries.cgr.dev/javascript/~/example.com/prod/":
    npmAuthIdent: "[[BASE64_ENCODED_TOKEN]]"
    npmAlwaysAuth: true
```

An entry keyed by `//libraries.cgr.dev/javascript` doesn't authenticate
requests to a repository URL. Yarn reports `YN0033: No authentication
configured for request`.

## Configure Java clients

`chainctl auth configure` has no Maven or Gradle form. Copy the repository
URLs into your build configuration, and use a pull token bound to the
repository. If your organization's entitlement includes remediated builds,
list the remediated URL first, as for the default repository in [Configure
Java build tools](/chainguard/libraries/java/build-configuration/#direct-access).

### Maven

In `~/.m2/settings.xml`, add a mirror that sends every repository except the
remediated one to the repository URL, so Maven never falls back to Maven
Central. List the repository URLs for dependencies and plugins, and give each
`id` a `server` entry with the pull token:

```xml
<settings>
  <mirrors>
    <mirror>
      <id>chainguard-java</id>
      <url>https://libraries.cgr.dev/java/~/example.com/prod/</url>
      <mirrorOf>*,!chainguard-remediated</mirrorOf>
    </mirror>
  </mirrors>
  <activeProfiles>
    <activeProfile>chainguard</activeProfile>
  </activeProfiles>
  <profiles>
    <profile>
      <id>chainguard</id>
      <repositories>
        <repository>
          <id>chainguard-remediated</id>
          <url>https://libraries.cgr.dev/java-remediated/~/example.com/prod/</url>
        </repository>
        <repository>
          <id>chainguard-java</id>
          <url>https://libraries.cgr.dev/java/~/example.com/prod/</url>
        </repository>
      </repositories>
      <pluginRepositories>
        <pluginRepository>
          <id>chainguard-remediated</id>
          <url>https://libraries.cgr.dev/java-remediated/~/example.com/prod/</url>
        </pluginRepository>
        <pluginRepository>
          <id>chainguard-java</id>
          <url>https://libraries.cgr.dev/java/~/example.com/prod/</url>
        </pluginRepository>
      </pluginRepositories>
    </profile>
  </profiles>
  <servers>
    <server>
      <id>chainguard-remediated</id>
      <username>${env.CHAINGUARD_JAVA_IDENTITY_ID}</username>
      <password>${env.CHAINGUARD_JAVA_TOKEN}</password>
    </server>
    <server>
      <id>chainguard-java</id>
      <username>${env.CHAINGUARD_JAVA_IDENTITY_ID}</username>
      <password>${env.CHAINGUARD_JAVA_TOKEN}</password>
    </server>
  </servers>
</settings>
```

If your `settings.xml` already has a mirror or repository for
`https://libraries.cgr.dev/java/`, change its URL to the repository URL. A pull
token bound to the repository returns HTTP `403` on the default repository URL.

### Gradle

In `build.gradle`, replace the `repositories` block with the repository URLs.
Remove `mavenCentral()` and every other repository: Gradle tries the next
repository when one returns HTTP `404`, so an artifact the repository refuses
would resolve from there instead.

```groovy
repositories {
    maven {
        url = uri("https://libraries.cgr.dev/java-remediated/~/example.com/prod/")
        credentials {
            username = providers.environmentVariable("CHAINGUARD_JAVA_IDENTITY_ID").orNull
            password = providers.environmentVariable("CHAINGUARD_JAVA_TOKEN").orNull
        }
    }
    maven {
        url = uri("https://libraries.cgr.dev/java/~/example.com/prod/")
        credentials {
            username = providers.environmentVariable("CHAINGUARD_JAVA_IDENTITY_ID").orNull
            password = providers.environmentVariable("CHAINGUARD_JAVA_TOKEN").orNull
        }
    }
}
```

To resolve plugins through the repository too, point `pluginManagement` in
`settings.gradle` at the repository URL:

```groovy
pluginManagement {
    repositories {
        maven {
            url = uri("https://libraries.cgr.dev/java/~/example.com/prod/")
            credentials {
                username = providers.environmentVariable("CHAINGUARD_JAVA_IDENTITY_ID").orNull
                password = providers.environmentVariable("CHAINGUARD_JAVA_TOKEN").orNull
            }
        }
    }
}
```

## Configure Go clients

`chainctl auth configure` has no Go form. Set `GOPROXY` to the repository URL
as its only entry, and skip the public checksum database, which doesn't list
Chainguard builds:

```shell
go env -w GOPROXY=https://libraries.cgr.dev/go/~/example.com/prod/
go env -w GONOSUMDB='*'
```

Put the pull token in `~/.netrc`:

```shell
cat >> ~/.netrc <<EOF
machine libraries.cgr.dev
login ${CHAINGUARD_GO_IDENTITY_ID}
password ${CHAINGUARD_GO_TOKEN}
EOF
chmod 600 ~/.netrc
```

The go command reads one login for each host, so this entry applies to every
repository URL on `libraries.cgr.dev`. An organization pull token works on
every repository and on the default repository. A token bound to one
repository works only on that repository, so a machine that pulls from two
repositories needs an organization token.

You can't upload modules to a repository URL.

## Configure .NET clients

To point NuGet at a repository and write a pull token in one step, run the
following command in your project directory:

```shell
chainctl auth configure nuget --pull-token --repo-name example.com/prod
```

The command creates a pull token for the whole organization; for a token that
works only on `prod`, pass `--parent=example.com/prod` instead of `--repo-name`.

If the directory has no `nuget.config`, the command creates one that names the
repository as the only package source, so a restore can't fall back to
nuget.org:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
  <packageSources>
    <clear />
    <add key="chainguard" value="https://libraries.cgr.dev/dotnet/~/example.com/prod/v3/index.json" />
  </packageSources>
  <disabledPackageSources>
    <clear />
  </disabledPackageSources>
  <packageSourceCredentials>
    <chainguard>
      <add key="Username" value="[[IDENTITY_ID]]" />
      <add key="ClearTextPassword" value="[[PULL_TOKEN]]" />
    </chainguard>
  </packageSourceCredentials>
</configuration>
```

If a `nuget.config` already exists, the command adds the `chainguard` source and
its credentials and keeps the file's other sources.

You can't push packages to a repository URL.

## Configure Python clients

Point Python clients at the repository's simple index,
`https://libraries.cgr.dev/python/~/example.com/prod/simple/`. The pip and uv
examples read the pull token from a `~/.netrc` entry for `libraries.cgr.dev`,
as described in [.netrc for authentication](/chainguard/libraries/introduction/access/#netrc).

A `~/.netrc` file holds one login for each host, so the `libraries.cgr.dev`
entry applies to every repository URL. An organization pull token works on
every repository and on the default repository. A token bound to one
repository works only on that repository, so a machine that pulls from two
repositories needs an organization token in `~/.netrc`. To use two bound
tokens with uv instead, give each index its own credentials with [uv
index-scoped environment
variables](/chainguard/libraries/introduction/access/#uv-index-scoped-environment-variables).
Poetry stores a token for each source, as shown later.

### pip

To install from the repository with pip, pass its URL as the index:

```shell
pip install --index-url https://libraries.cgr.dev/python/~/example.com/prod/simple/ requests
```

### uv

To install from the repository with uv, pass its URL as the index:

```shell
uv pip install --index-url https://libraries.cgr.dev/python/~/example.com/prod/simple/ requests
```

To lock a project against the repository, pass its URL as the default index:

```shell
uv lock --default-index https://libraries.cgr.dev/python/~/example.com/prod/simple/
```

Every file URL in `uv.lock` then points at the repository.

### Poetry

To store the pull token for Poetry and add the repository as the project's
primary source, run the following commands, replacing `[[IDENTITY_ID]]` and `[[PULL_TOKEN]]` with your pull token's username and password:

```shell
poetry config http-basic.chainguard-prod [[IDENTITY_ID]] [[PULL_TOKEN]]
poetry source add --priority=primary chainguard-prod https://libraries.cgr.dev/python/~/example.com/prod/simple/
```

Use a different source name for each repository. Poetry caches package
information by source name, so two repositories added under one name can share
cached information.

### Remediated builds

The repository's remediated URL,
`https://libraries.cgr.dev/python-remediated/~/example.com/prod/simple/`,
serves only remediated builds. To use them, add it as an index alongside the
main URL, as shown for the default repository in [Python build
configuration](/chainguard/libraries/python/build-configuration/).

CUDA indexes aren't available on repository URLs. You can't upload packages to
a repository URL.

## Responses from a repository URL

The following table shows what a client receives from a repository URL. In the
examples, `prod` has upstream fallback off and `dev` has it on. Chainguard
builds `lodash`. For a package that Chainguard doesn't build but the public npm
registry hosts, the examples use `five`.

| Request | Response |
| --- | --- |
| `npm install lodash` on `prod` or `dev` | Installs the package |
| `npm install five` on `prod` | HTTP `404` |
| `npm install five` on `dev` | Installs the package |
| A Java artifact that Chainguard builds, on `prod` or `dev` | Served |
| A Java artifact that only an upstream registry holds, on `prod` | HTTP `404` |
| A Java artifact that only an upstream registry holds, on `dev` | Served |
| `go mod download` of a module that Chainguard builds, on `prod` or `dev` | Downloads the module |
| `go mod download` of a module that only the public Go module proxy has, on `prod` | HTTP `404` |
| `go mod download` of a module that only the public Go module proxy has, on `dev` | Downloads the module |
| `dotnet restore` of a package that Chainguard builds, on `prod` or `dev` | Restores the package |
| `dotnet restore` of a package that only nuget.org has, on `prod` | HTTP `404`; the restore fails with `NU1101` |
| `dotnet restore` of a package that only nuget.org has, on `dev` | Restores the package |
| `pip install` of a package that Chainguard builds, on `prod` or `dev` | Installs the package |
| `pip install` of a package that only PyPI has, on `prod` | HTTP `404` |
| `pip install` of a package that only PyPI has, on `dev` | Installs the package |
| A request without credentials | HTTP `401` |
| A request to a repository that doesn't exist | HTTP `403` |
| A repository-bound token used on another repository or on the default repository | HTTP `403` |

## Delete a repository

To delete the `dev` repository, run the following command:

```shell
chainctl libraries repos delete dev
```

The command asks you to confirm. To skip the confirmation, pass `--yes`.

If pull tokens or policy bindings still reference the repository, `chainctl`
returns an error that names them, for example:

```text
Repository dev has 1 pull token (ci-dev). Delete them first or pass --force.
```

To delete the repository together with its pull tokens, policies, and policy
bindings, pass `--force`.

If someone deletes the repository's folder through IAM, `describe` shows the
state `folder missing` and tells you to run `chainctl libraries repos delete
NAME` to remove the repository.

## Policies and access

A JavaScript, Java, Go, .NET, or Python repository can have its own
[policy](/chainguard/chainguard-repository/library-policies/), with its own
cooldown, allow list, and block list. A repository without its own policy
uses the organization's. The organization's block list and malware blocking
apply in every repository, and a repository's allow list can't override them.

To give the `prod` repository its own policy, create the policy in the
repository and enable it there:

```shell
chainctl libraries policy create --name=prod-policy --parent=example.com/prod --cooldown-days=3
chainctl libraries policy enable prod-policy --parent=example.com/prod --ecosystem=JAVA --mode=ENFORCE
```

For Go, pass `--ecosystem=GO`:

```shell
chainctl libraries policy enable prod-policy --parent=example.com/prod --ecosystem=GO --mode=ENFORCE
```

For .NET, pass `--ecosystem=DOTNET`:

```shell
chainctl libraries policy enable prod-policy --parent=example.com/prod --ecosystem=DOTNET --mode=ENFORCE
```

For Python, pass `--ecosystem=PYTHON`:

```shell
chainctl libraries policy enable prod-policy --parent=example.com/prod --ecosystem=PYTHON --mode=ENFORCE
```

You can enable a policy in a repository only after the organization has an
enforced policy for the same ecosystem.

An identity bound at a repository can pull packages only from that repository.
To manage repositories, an identity needs the following capabilities at the
organization:

| Action | Capability |
| --- | --- |
| Create a repository | `repositories.create` |
| Delete a repository | `repositories.delete` |
| Enable, disable, or reorder upstream registries | `repositories.update` |
| List or describe repositories | `repositories.list` |

Only the `owner` role has the three write capabilities. The `viewer` and
`editor` roles have `repositories.list` only.

## Not available in this beta

The following features aren't available in this beta:

* CUDA Python registries on repository URLs.
* Upstream registries that you add, or that need their own credentials.
* Creating, viewing, or deleting repositories in the Chainguard Console. The
  Console's **Repositories** page manages policies, overrides, and policy
  activity. It doesn't list repositories.
