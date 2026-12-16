---
title: "Private Image Uploads"
linktitle: "Private Image Uploads"
description: "Push the container images you build to a private registry in Chainguard Repository at cgruser.dev, pull them with your Chainguard login, and manage their repositories with chainctl"
type: "article"
date: 2026-12-03T22:12:12+00:00
lastmod: 2026-12-16T21:30:00+00:00
draft: false
tags: ["Chainguard Containers", "Procedural", "OCI"]
images: []
toc: true
weight: 30
---

Private Image Uploads lets your organization store the container images it builds in Chainguard Repository. You push them to a private registry at `cgruser.dev/[[ORGANIZATION_ID]]/`, separate from the Chainguard images you pull from `cgr.dev`. Only members and identities with a role in your organization can pull them, and Chainguard keeps an image until you delete it.

{{< beta feature="Private Image Uploads" >}}

To share a throwaway image with no account and no login, use [Chainguard Temporary Registry](/chainguard/containers/registry/temporary-registry/) instead. Anyone who has the reference can pull an image from it, and its images expire within 24 hours.

## Before you begin

You need the following:

* A Chainguard organization. A Starter organization works.
* A role in that organization. Your role sets which steps you can run:
    * With `owner`, or with `limited_owner` in a Starter organization, you can run every step on this page.
    * With `editor`, you can push, pull, and delete images. You can't accept the upload terms.
    * With `viewer`, you can pull images.
* `chainctl` version 0.2.429 or later. To check your version, run `chainctl version`. To install or update `chainctl`, refer to [How to install chainctl](/platform/chainctl-usage/how-to-install-chainctl/).
* Docker, or another client listed in [Supported clients](#supported-clients).

Sign in to `chainctl` before you start:

```shell
chainctl auth login
```

The commands on this page use `[[ORGANIZATION_ID]]` for your organization's ID. To find the ID, run `chainctl iam organizations list -o table`.

## Accept the upload terms

Before anyone in your organization can push, accept the [Secured Platform Terms](https://www.chainguard.dev/legal/secure-platform-terms) as an owner:

```shell
chainctl repository accept-terms --parent [[ORGANIZATION_ID]]
```

The command prompts you before it accepts the terms. In a script, add `--yes`, which accepts them on your organization's behalf without a prompt.

You run this command once, and it covers everyone who pushes for your organization. Until you do, the registry refuses every push. You can pull and delete without accepting the terms. For the command's options, refer to the [`chainctl repository accept-terms` reference](/platform/chainctl/chainctl-docs/chainctl_repository_accept-terms/).

## Optional: Create a repository

When you push to a repository that doesn't exist, the registry creates it. To create a repository before you push, replacing `[[REPOSITORY]]` with a name such as `my-app` or `team/my-app`, run the following command:

```shell
chainctl registry repos create [[REPOSITORY]] --parent [[ORGANIZATION_ID]]
```

The command prints the new repository's name and ID. You need the ID to delete the repository later.

Repository names are lowercase, and a name can have several segments separated by slashes. To record what a repository is for, add `--description`. For the command's other options, refer to the [`chainctl registry repos create` reference](/platform/chainctl/chainctl-docs/chainctl_registry_repos_create/).

## Configure Docker

To let Docker authenticate to `cgruser.dev` with your Chainguard login, add the registry to the hosts that Docker authenticates with the `chainctl` credential helper:

```shell
chainctl auth configure-docker --registered
```

The output lists `cgruser.dev` with the other Chainguard hosts:

```output
Updated auth config for cgr.dev
Updated auth config for skills.cgr.dev
Updated auth config for uploads.cgr.dev
Updated auth config for cgruser.dev
Docker uses the cgr credential helper for these hosts. It takes precedence over `docker login`, so logging in to them with docker has no effect.
```

You need a separate sign-in for the private registry, in addition to `chainctl auth login`. When you don't have one, `chainctl auth configure-docker --registered` opens your browser to sign in. That sign-in lasts 20 hours. When a push or pull fails after it expires, sign in again:

```shell
chainctl auth login --audience https://console-api.enforce.dev,cgruser.dev
```

## Push and pull an image

Tag an image with your organization's path and a repository name, then push it. Replace `[[REPOSITORY]]` with the repository's name, such as `my-app`:

```shell
docker tag my-app:latest cgruser.dev/[[ORGANIZATION_ID]]/[[REPOSITORY]]:latest
docker push cgruser.dev/[[ORGANIZATION_ID]]/[[REPOSITORY]]:latest
```

Pull the image from any machine where you [configured Docker](#configure-docker):

```shell
docker pull cgruser.dev/[[ORGANIZATION_ID]]/[[REPOSITORY]]:latest
```

When you push to the same tag again, the tag moves to the new image. You can still pull the earlier image by its digest. To run the same image you built, pull by the digest that `docker push` printed, replacing `[[DIGEST]]`:

```shell
docker pull cgruser.dev/[[ORGANIZATION_ID]]/[[REPOSITORY]]@sha256:[[DIGEST]]
```

## Manage repositories and images

To list your organization's repositories and their IDs, run the following command:

```shell
chainctl registry repos list --parent [[ORGANIZATION_ID]]
```

To delete a tag or an image, use [crane](https://github.com/google/go-containerregistry/tree/main/cmd/crane):

```shell
crane delete cgruser.dev/[[ORGANIZATION_ID]]/[[REPOSITORY]]:[[TAG]]
```

When you delete by tag, you remove only that tag. When you delete by digest, you remove the image and every tag that points to it.

To delete a repository and the images in it, pass the repository's ID from the list:

```shell
chainctl registry repos delete [[REPOSITORY_ID]]
```

The command asks you to confirm before it deletes the repository. In a script, add `--yes`.

A repository that you create later under the same name starts empty.

For the options of both commands, refer to the [`chainctl registry repos list` reference](/platform/chainctl/chainctl-docs/chainctl_registry_repos_list/) and the [`chainctl registry repos delete` reference](/platform/chainctl/chainctl-docs/chainctl_registry_repos_delete/).

## Pull from Kubernetes

Your cluster can't sign in through a browser, so it pulls with a [pull token](/chainguard/containers/registry/authenticating/#authenticating-with-a-pull-token). A pull token's built-in role covers `cgr.dev` only. To pull from the private registry, the token also needs the built-in `registry.private.pull` role.

1. Create a pull token and load its credentials into your shell:

    ```shell
    eval "$(chainctl auth pull-token create --repository=oci \
      --parent=[[ORGANIZATION_ID]] --name=private-image-pull \
      --save=false --output=env)"
    ```

    The command sets `CHAINGUARD_IDENTITY_ID` to the token's username and `CHAINGUARD_TOKEN` to its password. Your plan sets how long a pull token can last, as described in [Chainguard plans](/get-started/self-serve/plans/).

2. Bind the `registry.private.pull` role to the pull token:

    ```shell
    chainctl iam role-bindings create --parent=[[ORGANIZATION_ID]] \
      --identity="$CHAINGUARD_IDENTITY_ID" --role=registry.private.pull
    ```

    The command asks you to confirm. In a script, add `--yes`.

3. Store the credentials in the cluster as an image pull secret:

    ```shell
    kubectl create secret docker-registry cgruser-pull \
      --docker-server=cgruser.dev \
      --docker-username="$CHAINGUARD_IDENTITY_ID" \
      --docker-password="$CHAINGUARD_TOKEN"
    ```

4. Add the secret to each Pod that runs a private image:

    ```yaml
    apiVersion: v1
    kind: Pod
    metadata:
      name: private-image-example
    spec:
      containers:
        - name: app
          image: cgruser.dev/[[ORGANIZATION_ID]]/[[REPOSITORY]]:latest
      imagePullSecrets:
        - name: cgruser-pull
    ```

Your token can pull from every repository in your organization's private registry. It can't push.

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

Helm appends the chart's name to the path you push to. When you run `helm push demo-0.1.0.tgz oci://cgruser.dev/[[ORGANIZATION_ID]]/charts`, Helm pushes to the repository `charts/demo`.

## Limits and behavior

* **Your plan limits storage.** A push that would go over your plan's storage limit fails with a `413` response. Refer to [Chainguard plans](/get-started/self-serve/plans/#plan-limits).
* **Nothing expires.** Chainguard doesn't remove an image until you delete it or its repository. On Chainguard Temporary Registry, a tag such as `1h` sets a lifetime. Here, it's an ordinary tag.
* **You need credentials for every pull.** The registry has no anonymous access.
* **The registry has no catalog endpoint.** To list repositories, use `chainctl registry repos list`.
* **Your client uploads each layer in one request.** The registry doesn't accept a layer that a client splits across several upload requests. A client can still stream the layer within that one request. The clients in [Supported clients](#supported-clients) upload this way and need no changes.

## Troubleshoot a refused request

The registry returns `401 Unauthorized` to a request that carries no credentials. That response is the first step of a registry login, and it doesn't indicate a problem.

When a push or pull ends with `401 Unauthorized` or `Authentication required`, your client sent no valid credentials. Run `chainctl auth configure-docker --registered`. If the output is `configure platform.registered-registry as a canonical registry host without a scheme or path`, your `chainctl` is earlier than version 0.2.429, or its `platform.registry` setting isn't `https://cgr.dev`. Update `chainctl` or correct the setting, then run the command again. If the command succeeds and the push or pull still ends with a `401`, sign in again with the command in [Configure Docker](#configure-docker). The registry sign-in lasts 20 hours.

When the registry denies access to an authenticated push or pull, it returns the same `403 Forbidden` whatever the cause, so a response never reveals whether a repository exists. When a push or pull returns `403`, check the following:

* **The repository exists, for a pull.** A push creates a missing repository, but a pull from one fails. Run `chainctl registry repos list --parent [[ORGANIZATION_ID]]` to check. For a Helm chart, the repository name ends with the chart's name.
* **The path uses your organization's ID.** The path is `cgruser.dev/[[ORGANIZATION_ID]]/[[REPOSITORY]]`, with the ID that `chainctl iam organizations list -o table` shows. For an organization that isn't verified, a path with the organization's name returns `403`.
* **An owner accepted the terms.** The registry refuses pushes until an owner [accepts the upload terms](#accept-the-upload-terms).
* **Your role can push, for a push.** To push, you need the `owner`, `editor`, or `limited_owner` role. With the `viewer` role, you can pull, but a push returns `403`. A pull token can't push, whatever role you bind to it.
* **Your identity has the `registry.use` capability.** A pull token needs the `registry.private.pull` role, as described in [Pull from Kubernetes](#pull-from-kubernetes).
