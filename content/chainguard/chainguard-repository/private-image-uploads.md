---
title: "Private image uploads"
linktitle: "Private image uploads"
description: "Push the container images you build to a private registry in Chainguard Repository at cgruser.dev, pull them with your Chainguard login, and manage their repositories with chainctl"
type: "article"
date: 2026-12-03T22:12:12+00:00
lastmod: 2026-12-11T18:00:00+00:00
draft: false
tags: ["Chainguard Containers", "Procedural", "OCI"]
images: []
toc: true
weight: 30
---

Private image uploads let your organization store the container images it builds in Chainguard Repository. Your images live in a private registry at `cgruser.dev/[[ORGANIZATION]]/`, separate from the Chainguard images you pull from `cgr.dev`. Only members and identities that hold a role in your organization can pull them, and an image stays until you delete it.

> **Note**: Private image uploads are in beta, and access is by request. At the moment, Chainguard reviews each request before approving it. Until your organization is approved, the registry refuses every push and pull with `403 Forbidden`. To request access, [contact Chainguard](https://www.chainguard.dev/contact).

To share a throwaway image with no account and no login, use [Chainguard Temporary Registry](/chainguard/containers/registry/temporary-registry/) instead. Anyone who has the reference can pull an image from it, and its images expire within 24 hours.

## Before you begin

You need the following:

* A [verified organization](/platform/administration/iam-organizations/verified-orgs/) that's approved for private image uploads. An organization created with a personal email address isn't verified, so it can't use private image uploads.
* The `owner` role in that organization. An owner can run every step on this page.
* `chainctl` version 0.2.420 or later. To check your version, run `chainctl version`. To install or update `chainctl`, refer to [How to install chainctl](/platform/chainctl-usage/how-to-install-chainctl/).
* Docker, or another client listed in [Supported clients](#supported-clients).

Sign in to `chainctl` before you start:

```shell
chainctl auth login
```

The commands on this page use `[[ORGANIZATION]]` for your organization's name, such as `example.com`. To find the name, run `chainctl iam organizations list`. The registry path takes the organization's name. It doesn't accept the organization's ID.

## Accept the upload terms

Before anyone in your organization can push, an owner accepts the [Secured Platform Terms](https://www.chainguard.dev/legal/secure-platform-terms):

```shell
chainctl repository accept-terms --parent [[ORGANIZATION]]
```

An owner runs this command once, and it covers everyone who pushes for the organization. Until an owner accepts, the registry refuses every push. Pulls and deletions don't need the terms. For the command's options, refer to the [`chainctl repository accept-terms` reference](/platform/chainctl/chainctl-docs/chainctl_repository_accept-terms/).

## Configure Docker

To let Docker authenticate to `cgruser.dev` with your Chainguard login, follow these steps:

1. Save the registry's address in your `chainctl` configuration:

    ```shell
    chainctl config set platform.registered-registry cgruser.dev
    ```

2. Add the registry to the hosts that Docker authenticates with the `chainctl` credential helper:

    ```shell
    chainctl auth configure-docker --registered
    ```

    The output lists `cgruser.dev` with the other Chainguard hosts:

    ```output
    Updated auth config for cgr.dev
    Updated auth config for skills.cgr.dev
    Updated auth config for uploads.cgr.dev
    Updated auth config for cgruser.dev
    ```

Save the address with `chainctl config set`. The credential helper reads the setting on every push and pull, so an environment variable set for a single command isn't enough.

The private registry needs a sign-in of its own, in addition to `chainctl auth login`. When you don't have one, `chainctl auth configure-docker --registered` opens your browser to sign in. That sign-in lasts 20 hours. When a push or pull fails after it expires, sign in again:

```shell
chainctl auth login --audience https://console-api.enforce.dev,cgruser.dev
```

## Create a repository

The registry never creates a repository during a push. Create each repository before you push to it, replacing `[[REPOSITORY]]` with a name such as `my-app` or `team/my-app`:

```shell
chainctl registry repos create [[REPOSITORY]] --parent [[ORGANIZATION]]
```

The command prints the new repository's name and ID. You need the ID to delete the repository later.

Repository names are lowercase, and a name can have several segments separated by slashes. To record what a repository holds, add `--description`.

## Push and pull an image

Tag an image with your organization's path and the repository you created, then push it:

```shell
docker tag my-app:latest cgruser.dev/[[ORGANIZATION]]/[[REPOSITORY]]:latest
docker push cgruser.dev/[[ORGANIZATION]]/[[REPOSITORY]]:latest
```

Pull the image from any machine where you [configured Docker](#configure-docker):

```shell
docker pull cgruser.dev/[[ORGANIZATION]]/[[REPOSITORY]]:latest
```

A second push to the same tag moves the tag to the new image. The earlier image stays available by its digest. To run exactly the image you built, pull by the digest that `docker push` printed, replacing `[[DIGEST]]`:

```shell
docker pull cgruser.dev/[[ORGANIZATION]]/[[REPOSITORY]]@sha256:[[DIGEST]]
```

## Manage repositories and images

To list your organization's repositories and their IDs, run the following command:

```shell
chainctl registry repos list --parent [[ORGANIZATION]]
```

To delete a tag or an image, use [crane](https://github.com/google/go-containerregistry/tree/main/cmd/crane):

```shell
crane delete cgruser.dev/[[ORGANIZATION]]/[[REPOSITORY]]:[[TAG]]
```

Deleting by tag removes only that tag. Deleting by digest removes the image and every tag that points to it.

To delete a repository and the images in it, pass the repository's ID from the list:

```shell
chainctl registry repos delete [[REPOSITORY_ID]]
```

A repository that you create later under the same name starts empty.

## Pull from Kubernetes

A cluster can't sign in through a browser, so it pulls with a [pull token](/chainguard/containers/registry/authenticating/#authenticating-with-a-pull-token). A pull token's built-in role covers `cgr.dev` only. The private registry also checks the `registry.use` capability, so the token needs a role that includes it.

1. Create a pull token and load its credentials into your shell:

    ```shell
    eval "$(chainctl auth pull-token create --repository=oci \
      --parent=[[ORGANIZATION]] --name=private-image-pull \
      --save=false --output=env)"
    ```

    The command sets `CHAINGUARD_IDENTITY_ID` to the token's username and `CHAINGUARD_TOKEN` to its password. Your plan sets how long a pull token can last, as described in [Chainguard plans](/get-started/self-serve/plans/).

2. Create a role that can pull from the private registry. You create this role once and reuse it for later tokens:

    ```shell
    chainctl iam roles create private-image-pull --parent=[[ORGANIZATION]] \
      --capabilities=registry.use,repo.list,repo.blobs.get,manifest.list,manifest.metadata.list,tag.list
    ```

3. Bind the role to the pull token:

    ```shell
    chainctl iam role-bindings create --parent=[[ORGANIZATION]] \
      --identity="$CHAINGUARD_IDENTITY_ID" --role=private-image-pull
    ```

4. Store the credentials in the cluster as an image pull secret:

    ```shell
    kubectl create secret docker-registry cgruser-pull \
      --docker-server=cgruser.dev \
      --docker-username="$CHAINGUARD_IDENTITY_ID" \
      --docker-password="$CHAINGUARD_TOKEN"
    ```

5. Name the secret in each Pod that runs a private image:

    ```yaml
    apiVersion: v1
    kind: Pod
    metadata:
      name: private-image-example
    spec:
      containers:
        - name: app
          image: cgruser.dev/[[ORGANIZATION]]/[[REPOSITORY]]:latest
      imagePullSecrets:
        - name: cgruser-pull
    ```

The token can pull from every repository in your organization's private registry. It can't push.

## Log in with a token

For a client or a machine that can't use the credential helper, pass a short-lived token to the client's login command:

```shell
chainctl auth token --audience "https://console-api.enforce.dev,cgruser.dev" | \
  docker login cgruser.dev --username _token --password-stdin
```

The token lasts 60 minutes. It needs both audiences, and the registry refuses a token issued for `cgruser.dev` alone.

On a machine where you ran `chainctl auth configure-docker --registered`, the credential helper takes precedence over `docker login`.

## Supported clients

The private registry works with standard OCI clients. Chainguard has pushed and pulled with the following:

* Docker, including Docker Buildx builds for several platforms with provenance and SBOM attestations
* crane, ko, skopeo, and apko
* ORAS, for artifacts other than container images
* Helm, for charts
* Cosign, which stores a signature as a referrer of the image it signs
* Kubernetes, with an image pull secret

Helm appends the chart's name to the path you push to. Before you run `helm push demo-0.1.0.tgz oci://cgruser.dev/[[ORGANIZATION]]/charts`, create the repository `charts/demo`.

## Limits and behavior

* **Your plan limits storage.** A push that would go over your plan's storage limit fails with a `413` response. Refer to [Chainguard plans](/get-started/self-serve/plans/#plan-limits).
* **Nothing expires.** Chainguard doesn't remove an image until you delete it or its repository.
* **Every pull needs credentials.** The registry has no anonymous access.
* **The registry has no catalog endpoint.** To list repositories, use `chainctl registry repos list`.
* **A layer uploads in one request.** The registry doesn't accept a layer that a client splits across several upload requests. A client can still stream the layer within that one request. The clients in [Supported clients](#supported-clients) upload this way and need no changes.

## Troubleshoot a refused request

When the registry denies access to an authenticated push or pull, it returns the same `403 Forbidden` whatever the cause, so a response never reveals whether a repository exists. When a push or pull returns `403`, check the following:

* **The repository exists.** Run `chainctl registry repos list --parent [[ORGANIZATION]]`, and [create the repository](#create-a-repository) if it's missing. For a Helm chart, the repository name ends with the chart's name.
* **The path uses your organization's name.** The path is `cgruser.dev/[[ORGANIZATION]]/[[REPOSITORY]]`, with the name that `chainctl iam organizations list` shows.
* **Your organization is verified.** The registry finds an organization by its verified name. To check yours, refer to [Check whether your organization is verified](/platform/administration/iam-organizations/verified-orgs/#check-whether-your-organization-is-verified).
* **An owner accepted the terms.** Pushes are refused until an owner [accepts the upload terms](#accept-the-upload-terms).
* **Your sign-in is current.** The registry sign-in lasts 20 hours. Sign in again with the command in [Configure Docker](#configure-docker).
* **The identity holds a role with `registry.use`.** A pull token needs the role described in [Pull from Kubernetes](#pull-from-kubernetes).
* **Your organization is approved.** During the beta, Chainguard reviews each access request before approving it.

A request that carries no credentials returns `401 Unauthorized` instead. That response is the first step of a registry login, and it doesn't indicate a problem.

If `chainctl auth configure-docker --registered` fails with `configure platform.registered-registry as a canonical registry host without a scheme or path`, the registry's address isn't saved. Run the first step in [Configure Docker](#configure-docker), then run the command again.
