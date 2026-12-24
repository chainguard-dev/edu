---
title: "Private Library Uploads"
linktitle: "Private Library Uploads"
description: "Publish the Java, .NET, Go, Python, and JavaScript packages you build to Chainguard Repository with mvn deploy, dotnet nuget push, chainctl, twine, uv, or npm publish, then install them from the same endpoint as Chainguard Libraries"
type: "article"
date: 2026-12-17T00:00:00+00:00
lastmod: 2026-12-17T22:37:08+00:00
draft: false
tags: ["Chainguard Libraries", "Procedural"]
images: []
toc: true
weight: 35
---

Private Library Uploads lets your organization publish the packages it builds to Chainguard Repository. You upload them with your ecosystem's own tools, and your builds install them from the same `libraries.cgr.dev` endpoint as your [Chainguard Libraries](/chainguard/libraries/introduction/overview/) dependencies. Only members and identities with a role in your organization can install them.

{{< beta feature="Private Library Uploads" >}}

You can upload packages for the following ecosystems:

* Java, with Maven
* .NET, with the `dotnet` CLI
* Go, with `chainctl`
* Python, with twine or uv
* JavaScript, with the npm CLI

The beta doesn't include the following:

* **Console visibility.** Uploaded packages don't appear in the Chainguard Console. To list them, use [`chainctl`](#manage-your-uploads).
* **Scanning.** Chainguard doesn't scan uploaded packages.
* **Policy controls.** [Library policies](/chainguard/chainguard-repository/library-policies/) don't apply to uploads. A cooldown never holds back an uploaded version, though it still applies to the open source dependencies an upload pulls in. You can't turn uploads off as a source.
* **Repository targeting.** Every [repository](/chainguard/libraries/repositories/overview/) in your organization serves your uploads. You can't upload to one repository or exclude one.
* **Every tool in an ecosystem.** Chainguard has tested only the tools in the preceding list. For example, Chainguard hasn't tested publishing with yarn or pnpm.

## Before you begin

You need the following:

* A Chainguard organization with a Chainguard Libraries entitlement for each ecosystem you upload to. To add an entitlement, contact your Chainguard account team.
* A role that can upload, as described in [Grant upload roles](#grant-upload-roles).
* `chainctl` version 0.2.430 or later, which you need to list your uploads. To check your version, run `chainctl version`. To install or update `chainctl`, refer to [How to install chainctl](/platform/chainctl-usage/how-to-install-chainctl/).
* The build tools for your ecosystem.

The commands on this page use `[[ORGANIZATION]]` for your organization's name or ID. To find them, run `chainctl iam organizations list -o table`.

## Accept the upload terms

Before anyone in your organization can upload, an `owner` must accept the [Secured Platform Terms](https://www.chainguard.dev/legal/secure-platform-terms):

```shell
chainctl repository accept-terms --parent [[ORGANIZATION]]
```

The command prompts you before it accepts the terms. In a script, add `--yes`, which accepts them on your organization's behalf without a prompt.

In a Starter organization, the `limited_owner` role can accept the terms too.

You run this command once, and it covers everyone who uploads for your organization. Until you do, every upload fails. Private Image Uploads uses the same terms, so if your organization already accepted them for image uploads, the command reports that and doesn't prompt you again. For the command's options, refer to the [`chainctl repository accept-terms` reference](/platform/chainctl/chainctl-docs/chainctl_repository_accept-terms/).

## Grant upload roles

To upload, a user or identity needs one of the following roles:

| Role | Lets you upload |
| --- | --- |
| `repository.publisher` | Packages for every supported ecosystem |
| `libraries.[[ECOSYSTEM]].push` | Packages for one ecosystem: `java`, `dotnet`, `go`, `python`, or `javascript` |
| `owner` | Packages for every supported ecosystem |
| `limited_owner` | Packages for every supported ecosystem, in a Starter organization |

The `editor` role can't upload.

Bind the role at your organization itself. When you bind a push role on a folder or a child organization, every upload fails with an error. To bind a role, use the Chainguard Console or `chainctl`, replacing `[[IDENTITY_ID]]` with the ID of the user or identity:

```shell
chainctl iam role-bindings create --parent=[[ORGANIZATION]] \
  --identity=[[IDENTITY_ID]] --role=repository.publisher
```

A role binding doesn't change a token you already have. After you bind a role, the user who receives it must sign in again, as described in [Sign in to upload](#sign-in-to-upload).

Only the `owner` role can delete uploaded versions. The `limited_owner` role can't delete them. For the roles that list uploads and report storage, refer to [Manage your uploads](#manage-your-uploads). For the other Libraries roles, refer to [Roles for Chainguard Libraries](/chainguard/libraries/introduction/access/#roles).

## Sign in to upload

Uploads use a short-lived token for the `libraries.cgr.dev` audience. Sign in with that audience:

```shell
chainctl auth login --audience libraries.cgr.dev
```

Each upload procedure on this page then mints a token with `chainctl auth token` just before it uploads. The token expires within an hour, so mint a new one for each upload. Uploads don't accept pull tokens or other long-lived credentials.

When you belong to more than one organization, an upload fails unless the token covers exactly one of them. Narrow the token to one organization:

```shell
chainctl auth token --audience libraries.cgr.dev --scope [[ORGANIZATION]]
```

For Go, pass `--parent` to `chainctl libraries go upload` instead.

## Upload from CI

To upload from a CI system, create an [assumable identity](/platform/administration/assumable-ids/assumable-ids/) for the CI workload and bind it a push role or `repository.publisher`, as described in [Grant upload roles](#grant-upload-roles).

CI uploads need a Team or Enterprise plan. In a Starter organization, you can't bind a push role to a CI identity, so only the organization's owner can upload.

In the CI job, sign in as the identity, then mint the token and upload in the same job. For GitHub Actions, this means the following:

* Give the job the `id-token: write` permission.
* Sign in with the [`chainguard-dev/setup-chainctl`](https://github.com/chainguard-dev/setup-chainctl) action, setting its `identity` input to the identity's ID.
* Run the upload commands from the ecosystem's section on this page in a later step of the same job.

For npm, also pass `--provenance=false` to `npm publish`, as described in [Upload JavaScript packages](#upload-javascript-packages).

## Java

### Upload Java artifacts

You upload Java artifacts with `mvn deploy`.

1. [Sign in to upload](#sign-in-to-upload).

2. In `~/.m2/settings.xml`, add a server entry that reads the token from an environment variable:

    ```xml
    <settings>
      <servers>
        <server>
          <id>chainguard-upload</id>
          <username>_token</username>
          <password>${env.CHAINGUARD_TOKEN}</password>
        </server>
      </servers>
    </settings>
    ```

    Give this entry a different `id` from the server entry that installs packages from Chainguard Libraries. The install entry uses a pull token, and Maven uses the credentials of the entry whose `id` matches.

3. In your project's `pom.xml`, point `distributionManagement` at Chainguard. The `id` must match the server entry:

    ```xml
    <distributionManagement>
      <repository>
        <id>chainguard-upload</id>
        <url>https://libraries.cgr.dev/java/</url>
      </repository>
    </distributionManagement>
    ```

4. Mint a token and deploy:

    ```shell
    export CHAINGUARD_TOKEN=$(chainctl auth token --audience libraries.cgr.dev)
    mvn deploy
    ```

The token expires within an hour, so a build that runs longer fails to upload. For a large project, build first, then mint the token and deploy:

```shell
mvn clean install
export CHAINGUARD_TOKEN=$(chainctl auth token --audience libraries.cgr.dev)
mvn deploy
```

### Install Java artifacts

To install an uploaded artifact, configure Maven to use Chainguard Libraries as described in [Configure direct access](/chainguard/libraries/java/build-configuration/#configure-direct-access), then add the dependency as usual:

```xml
<dependency>
  <groupId>com.example.team</groupId>
  <artifactId>lib</artifactId>
  <version>1.4.0</version>
</dependency>
```

## .NET

### Upload .NET packages

You upload .NET packages with `dotnet nuget push`.

1. [Sign in to upload](#sign-in-to-upload).

2. Build your package:

    ```shell
    dotnet pack -c Release -o ./out
    ```

3. Mint a token and push the package, passing the token with `--api-key`:

    ```shell
    export CHAINGUARD_TOKEN=$(chainctl auth token --audience libraries.cgr.dev)
    dotnet nuget push ./out/Example.Team.Lib.1.4.0.nupkg \
      --source https://libraries.cgr.dev/dotnet/v3/index.json \
      --api-key "$CHAINGUARD_TOKEN"
    ```

Upload to the default `/dotnet/` endpoint. You can install a private package from the `/dotnet-upstream/` and `/dotnet-remediated/` endpoints too.

### Install .NET packages

To install an uploaded package, configure NuGet to use Chainguard Libraries as described in [Configure .NET build tools](/chainguard/libraries/dotnet/build-configuration/), then reference the package as usual:

```xml
<PackageReference Include="Example.Team.Lib" Version="1.4.0" />
```

## Go

### Upload Go modules

The Go toolchain can't upload modules, so you upload them with `chainctl`.

1. [Sign in to upload](#sign-in-to-upload).

2. Optional: Check the module before you upload it. The `--dry-run` flag builds and validates the module zip and reports its size without uploading it:

    ```shell
    chainctl libraries go upload \
      --module-path example.com/team/lib \
      --version v1.4.0 \
      --source ./lib \
      --dry-run
    ```

3. Upload the module:

    ```shell
    chainctl libraries go upload \
      --module-path example.com/team/lib \
      --version v1.4.0 \
      --source ./lib
    ```

The command takes the following flags:

* `--module-path`: the module path, which must match the `module` directive in the source directory's `go.mod`.
* `--version`: a canonical semantic version, such as `v1.4.0`. Its major version must match the module path, so a `/v2` module uploads `v2.x.y` versions.
* `--source`: the directory that contains the module's source code.
* `--parent`: the organization to upload to. You need this flag only when you can upload to more than one organization.

For the command's other options, refer to the [`chainctl libraries go upload` reference](/platform/chainctl/chainctl-docs/chainctl_libraries_go_upload/).

### Install Go modules

To install an uploaded module, configure Go to use Chainguard Libraries as described in [Configure Go build tools](/chainguard/libraries/go/build-configuration/), then add the module as usual:

```shell
go get example.com/team/lib@v1.4.0
```

Check the following settings for your uploaded modules:

* **Don't match them with `GOPRIVATE` or `GONOPROXY`.** Go fetches a module that matches either variable from its source repository and never asks Chainguard for it. If you used these variables for a private module, as [Private modules](/chainguard/libraries/go/overview/#private-modules) describes, remove the module's path from them when you start uploading it.
* **Exclude them from checksum database lookups.** Uploaded versions never appear in `sum.golang.org`, and Chainguard serves no checksum database. The recommended configuration sets `GONOSUMDB='*'`, which already covers them. If you set a narrower `GONOSUMDB` pattern, add your uploaded module paths to it.

## Python

### Upload Python packages

You upload Python packages with twine or `uv publish`. You can upload wheels and source distributions.

1. [Sign in to upload](#sign-in-to-upload).

2. Build your package:

    ```shell
    python -m build --outdir dist .
    ```

3. Mint a token and upload to the `/python/legacy/` endpoint. Both tools need a username, and any placeholder such as `__token__` works.

    With twine:

    ```shell
    export TWINE_USERNAME=__token__
    export TWINE_PASSWORD=$(chainctl auth token --audience libraries.cgr.dev)
    twine upload --repository-url https://libraries.cgr.dev/python/legacy/ dist/*
    ```

    With uv:

    ```shell
    export UV_PUBLISH_USERNAME=__token__
    export UV_PUBLISH_PASSWORD=$(chainctl auth token --audience libraries.cgr.dev)
    uv publish --publish-url https://libraries.cgr.dev/python/legacy/ dist/*
    ```

A version can hold several files, so you can upload more wheels, such as one for each platform, to a version you already uploaded.

### Install Python packages

To install an uploaded package, configure pip or uv to use Chainguard Libraries as described in [Configure Python build tools](/chainguard/libraries/python/build-configuration/), then install the package as usual:

```shell
pip install example-team-lib==1.4.0
```

## JavaScript

### Upload JavaScript packages

You upload JavaScript packages with `npm publish`.

1. Configure npm to authenticate to Chainguard:

    ```shell
    chainctl auth configure npm
    ```

2. In `package.json`, check the package's name and version. The name is the name you publish under, such as `@example-team/lib`. The version must be a canonical semantic version, such as `1.4.0`, with no leading `v` and no build metadata.

3. Publish the package, passing the `/javascript/` endpoint explicitly:

    ```shell
    npm publish --registry https://libraries.cgr.dev/javascript/
    ```

    Always pass `--registry`. The `.npmrc` file that `chainctl auth configure npm` writes can point npm at a repository URL, and repository URLs are read-only.

To set a dist-tag, add `--tag [[TAG]]` to `npm publish`. When no publish sets the `latest` tag, Chainguard serves the highest release as `latest`.

In GitHub Actions, also pass `--provenance=false`. An upload accepts only the package tarball, so Chainguard refuses a publish that attaches a provenance bundle.

### Install JavaScript packages

To install an uploaded package, configure npm to use Chainguard Libraries as described in [Configure JavaScript build tools](/chainguard/libraries/javascript/build-configuration/), then install the package as usual:

```shell
npm install @example-team/lib@1.4.0
```

## Manage your uploads

Use `chainctl libraries storage` to list, inspect, and delete your organization's uploads. In these commands, replace `[[ECOSYSTEM]]` with `java`, `dotnet`, `go`, `python`, or `javascript`.

| Command | Shows | Needs |
| --- | --- | --- |
| `chainctl libraries storage list --ecosystem [[ECOSYSTEM]] --parent [[ORGANIZATION]]` | Each package your organization uploaded in one ecosystem, with its number of live versions | A Libraries pull or push role for the ecosystem, `repository.publisher`, or `owner` |
| `chainctl libraries storage versions [[ECOSYSTEM]] [[NAME]] --parent [[ORGANIZATION]]` | Each live version of one package, with the identity that uploaded it and when | A Libraries pull or push role for the ecosystem, `repository.publisher`, or `owner` |
| `chainctl libraries storage usage --parent [[ORGANIZATION]]` | Storage used and the number of versions for each ecosystem | The `owner` role |

All three commands take `-o json`. Keep the following in mind when you read the output:

* `storage list` needs `--ecosystem`. It can't list every ecosystem at once.
* Deleted versions aren't listed.
* Names print in Chainguard's normalized form, so a Python or NuGet name can differ from how you uploaded it. For example, `Foo_Bar` prints as `foo-bar`.
* Versions sort character by character, so `1.10` comes before `1.9`.
* The uploader is shown as an identity ID, not a person's name.
* Only Go reliably reports usage. For other ecosystems, `storage usage` can return a `FAILED_PRECONDITION` error.

### Delete a version

To delete one uploaded version and its files, run the following command as an owner:

```shell
chainctl libraries storage delete [[ECOSYSTEM]] [[NAME]] [[VERSION]] --parent [[ORGANIZATION]]
```

The command asks you to confirm. In a script, add `--yes`. `storage list` and `storage versions` print names and versions in the form this command takes.

`[[NAME]]` is the package name as the ecosystem spells it: `groupId:artifactId` for Java, the NuGet package ID, the Go module path, the Python project name, or the npm name with its scope. When a name or version starts with `-`, put the arguments after `--`:

```shell
chainctl libraries storage delete --parent=[[ORGANIZATION]] -- java com.example:app -rc1
```

For npm, when you delete the version that has the `latest` tag, the tag moves to the highest remaining release.

For the options of these commands, refer to the [`chainctl libraries storage` reference](/platform/chainctl/chainctl-docs/chainctl_libraries_storage/).

## How uploads work

### Package names

Chainguard refuses an upload whose package name matches a package that Chainguard builds or mirrors. The upload fails with a `409` response and the message `is a public package`. Chainguard discourages uploading under the name of an open source package. To get fixes for an open source package, rely on the version Chainguard maintains.

Chainguard checks the name against its own catalog, not against the upstream registry. You can upload a name that exists in an upstream registry such as PyPI when Chainguard doesn't mirror it yet.

Chainguard checks the name on your organization's first upload of it. After that, your organization owns the name. When you install that name from Chainguard, you get only your own versions, even if Chainguard later builds or mirrors a package with the same name. In this beta, you can't change this behavior.

Each ecosystem compares names in its own way:

* **Java:** the `groupId:artifactId` portion of the Maven coordinate, compared exactly, including case.
* **.NET:** the package ID from the `.nuspec` file, compared without case. `Newtonsoft.Json` and `newtonsoft.json` are the same package.
* **Go:** the full module path, compared exactly, including case. A major version suffix makes a different module, so `example.com/mod` and `example.com/mod/v2` are separate.
* **Python:** the name normalized per [PEP 503](https://peps.python.org/pep-0503/#normalized-names): lowercase, with each run of `-`, `_`, and `.` collapsed to one `-`. `Foo_Bar`, `foo.bar`, and `foo-bar` are the same package.
* **JavaScript:** the full npm package name, including any scope, compared without case.

### Versions can't change

Chainguard never replaces the files of a version you uploaded:

* When you upload the same files to an existing version, such as from a reproducible build, the upload succeeds and changes nothing.
* When you upload different files to an existing version, the upload fails. Publish a new version instead.
* When you upload to a version you deleted, the upload fails.

### Deleted versions stay reserved

When you delete a version, nobody can install it, and nobody can upload that version again. This keeps a version number from ever pointing at different files. A version whose upload never finished isn't reserved.

## Security considerations

* **Your uploads replace the public package only when Chainguard is your only source.** Once your organization owns a name, Chainguard serves only your versions of it. If your client also uses another index or registry, such as PyPI as an extra index, a second registry in `.npmrc`, or a `direct` fallback in `GOPROXY`, it can still resolve the name from there.
* **Go has no checksum verification for uploads.** No checksum database covers your uploaded modules, so Go can't confirm that a module's contents match what you uploaded.
* **Credential files hold secrets in plain text.** The `.netrc`, `nuget.config`, and `.npmrc` files that hold Chainguard credentials store them in plain text. Don't commit them to source control.
* **Policies and scanning don't cover uploads.** Chainguard doesn't scan uploaded packages, and library policies don't apply to them.

## Limits and known issues

The following apply to every ecosystem:

* Uploads need a short-lived token from `chainctl`. Long-lived upload credentials aren't available.
* Identities that you create with `chainctl iam identities create github` don't work for GitHub repositories created after July 15, 2026.
* Versions can't contain Chainguard's reserved qualifiers: `-cgr`, `-cgp`, or `-cgb`.

### Java

* `-SNAPSHOT` versions aren't supported.
* With parallel uploads (Maven Resolver 1.9.5 or later, with `aether.connector.basic.parallelPut`), redeploying a version whose earlier upload never finished can leave a `.asc` signature that doesn't match the JAR. Deploy a new version number instead.
* Each file can be up to 256 MiB, and the project's `pom.xml` can be up to 4 MiB.

### .NET

* Symbols packages (`.snupkg`) aren't supported.
* Package search isn't supported, so `dotnet package search` and the Visual Studio **Browse** tab don't list your packages. Restoring by exact ID and version works.
* Each push can be up to 512 MiB.

### Go

* You must pass the module path and version to `chainctl libraries go upload`. It can't read them from the source code.
* Each module zip can be up to 500 MiB.

### Python

* You can upload only wheels (`.whl`) and source distributions (`.tar.gz`, `.zip`, or `.tar.bz2`).
* Versions are compared per PEP 440, so `1.0` and `1.0.0` are the same version. A local version segment that contains `cgr`, `cgp`, or `cgb`, such as `+cgr.1`, is reserved.
* Private packages are served on the Simple API only. The JSON API (`/pypi/[[PACKAGE]]/json`) returns `404` for them, so tools that read it don't see your packages.
* You can't yank an uploaded version.
* Each upload can be up to 1 GiB.

### JavaScript

* `npm publish --provenance` isn't supported.
* `npm deprecate` and `npm dist-tag add` and `rm` aren't supported. Set tags with `npm publish --tag`. Republishing an existing version with a different tag fails with a `409` response.
* Publish to `/javascript/`. Repository URLs, such as `/javascript/~/[[ORGANIZATION]]/[[REPOSITORY]]/`, are read-only.
* A version's `package.json` metadata can be up to 1 MiB, and a package can have up to 512 dist-tags.
* Each upload can be up to 1 GiB.

## Troubleshoot a refused upload

### The push role must be bound at the organization

The upload fails with the following error:

```output
push denied: the push role must be bound at the organization itself, not at a sub-group or folder
```

Bind `repository.publisher` or the ecosystem's push role at your organization, not at a folder or child organization, as described in [Grant upload roles](#grant-upload-roles).

### The token can push to several organizations

The upload fails with the following error:

```output
push requires a token for exactly one organization; this token can push to several
```

Narrow the token to one organization with `--scope`, as described in [Sign in to upload](#sign-in-to-upload). For Go, pass `--parent`.

### The organization hasn't accepted the terms

The upload fails with an error that starts with the following:

```output
push denied: this organization has not accepted
```

Ask an owner to [accept the upload terms](#accept-the-upload-terms).

### The upload fails after you receive a role

A token keeps the roles you had when it was minted. If you received a push role after you signed in, sign in again:

```shell
chainctl auth login --audience libraries.cgr.dev
```

If the upload still fails, clear the cached token, then sign in again:

```shell
chainctl auth logout --audience libraries.cgr.dev
chainctl auth login --audience libraries.cgr.dev
```
