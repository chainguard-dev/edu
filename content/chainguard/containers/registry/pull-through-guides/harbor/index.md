---
title: "How to sync images from Chainguard's registry to Harbor"
linktitle: "Harbor"
type: "article"
description: "Tutorial outlining how to sync images from Chainguard's registry to Harbor."
date: 2025-08-19T12:00:00-00:00
lastmod: 2026-12-17T12:00:00+00:00
draft: false
tags: ["Chainguard Containers"]
images: []
menu:
  docs:
    parent: "pull-through-guides"
toc: true
weight: 60
aliases:
- /chainguard/chainguard-images/chainguard-registry/pull-through-guides/harbor/
- /chainguard/containers/chainguard-registry/pull-through-guides/harbor/
---

[Harbor](https://goharbor.io) is an open-source artifact registry. It's designed to securely store, manage, and distribute OCI artifacts, including container images and Helm charts by enforcing policies like vulnerability scanning, image signing, and role-based access control. Harbor delivers enterprise-grade compliance, performance, and interoperability across platforms like Kubernetes and Docker, all accessible via a web UI or RESTful API.

This tutorial outlines how to sync images from Chainguard's registry to a Harbor instance. It describes two approaches:

1. A [proxy cache](https://goharbor.io/docs/2.14.0/administration/configure-proxy-cache/), which configures a Harbor project as a pull through cache.
2. A [replication rule](https://goharbor.io/docs/2.14.0/administration/configuring-replication/create-replication-rules/), which copies images to a Harbor project.

{{< note >}}
Chainguard Starter and Chainguard Team organizations can't mirror their Chainguard images or packages into a repository manager. Mirroring requires an Enterprise plan.
{{< /note >}}

## Prerequisites

You need the following in order to complete this tutorial:

* Administrative privileges over a Harbor instance. Refer to the [official Harbor documentation](https://goharbor.io/docs/2.13.0/) to learn how to set this up.
* `chainctl` — Chainguard's command-line interface — installed on your local machine. If you don't have `chainctl` installed, refer to our [How to install `chainctl`](/platform/chainctl-usage/how-to-install-chainctl/) guide to set this up.
* Access to an account with permissions to pull Chainguard container images from your organization's repository within the Chainguard registry. This is necessary, as you will create a pull token for Harbor to use to access the registry, and you cannot generate a pull token that grants broader access than your own.

## Create a registry endpoint

Before configuring a proxy cache or replication rule, you must create a registry endpoint for the Chainguard registry.

If you don't already have one, generate a pull token in your organization:

```shell
chainctl auth configure-docker --pull-token
```

This returns username and password credentials:

```Output
To use this pull token in another environment, run this command:

    docker login "cgr.dev" --username "[[IDENTITY_ID]]" --password "[[PULL_TOKEN]]"
```

Take note of these values, as you'll need them shortly.

Next, open up the Harbor UI and perform the following steps:

1. Navigate to **Administration > Registries**
2. Click the **+ NEW ENDPOINT** button.
3. Configure the endpoint with these details:
    * **Provider** — There is no specific integration with the Chainguard registry, so here you must select the generic `Docker Registry` provider type.
    * **Name** — This is used to refer to your repository. You can choose whatever name you like here, but this guide's examples use the name `cgr.dev`.
    * **Endpoint URL** — This value **must** be `https://cgr.dev`.
    * **Access ID** — Enter the username value returned by the `chainctl auth` command you just ran.
    * **Access Secret** — Here, enter the password value returned by the `chainctl auth` command.
4. Click the **TEST CONNECTION** button to ensure that Harbor can reach `cgr.dev` successfully.
5. Click **OK** to create the endpoint.

After creating the endpoint, you can move on to creating a proxy cache.

## Create a proxy cache

A [*proxy* cache](https://goharbor.io/docs/2.14.0/administration/configure-proxy-cache/) allows Harbor to proxy and cache images from the Chainguard registry.

To configure a cache, perform the following steps in the Harbor UI:

1. Navigate to **Projects**.
2. Click the **+ NEW PROJECT** button.
3. Create the project with these details:
    * **Project Name** — This can be whatever you like. This guide uses the name `cgr-proxy`.
    * **Access Level** — Set this as required for your organization. Checking the **Public** box means `docker login` is not required.
    * **Project quota limits** — Leave at `-1` for unlimited or set as required.
    * **Proxy Cache** — Toggle this on. In the drop-down menu next to the toggle, choose the endpoint you created in the previous step.
    * **Bandwidth** — Leave at `-1` for unlimited or set as required.
4. Click **OK**

If you left the project private, log in to Harbor before you pull. Use a Harbor account with access to the project, such as your administrator account, and replace `[[HARBOR_URL]]` with your Harbor instance's hostname, including the port if it isn't 80 or 443:

```shell
docker login [[HARBOR_URL]]
```

Then pull images from the Harbor project:

```shell
docker pull [[HARBOR_URL]]/cgr-proxy/[[ORGANIZATION]]/[[IMAGE]]:[[TAG]]
```

Be sure to replace the placeholder values (`[[HARBOR_URL]]`, `[[ORGANIZATION]]`, `[[IMAGE]]`, and `[[TAG]]`) to reflect your own setup.

### How the proxy cache handles a changed tag

Container image tags are mutable, so a tag in Chainguard's registry can move to a new digest. When you pull an image by tag that Harbor has already cached, Harbor sends a `HEAD` request to Chainguard's registry and compares the tag's current digest with the digest of its cached copy. Harbor's [proxy cache documentation](https://goharbor.io/docs/2.14.0/administration/configure-proxy-cache/) describes the outcomes:

* If the digests match, Harbor serves the cached image.
* If the digests differ, Harbor pulls the new image from Chainguard's registry, caches it, and serves it.
* If Harbor can't reach Chainguard's registry, it serves the cached image, even if the tag has moved.

If you need the same image on every pull, pull it by digest instead. Harbor serves a cached digest without checking Chainguard's registry:

```shell
docker pull [[HARBOR_URL]]/cgr-proxy/[[ORGANIZATION]]/[[IMAGE]]@[[DIGEST]]
```

Replace `[[DIGEST]]` with the image's full digest, including the `sha256:` prefix. For more about digests, refer to [Pulling by digest](/chainguard/containers/using-and-deploying/using-containers/#pulling-by-digest).

## Create a replication rule

A [*replication rule*](https://goharbor.io/docs/2.14.0/administration/configuring-replication/create-replication-rules/) is an alternative approach to a proxy cache. This section outlines how to configure a replication rule that copies images from the Chainguard registry to a Harbor project.

First, create a project:

1. Navigate to **Projects**.
2. Click the **+ NEW PROJECT** button.
3. Create the project with these details:
    * **Project Name** — This can be whatever you like. This guide uses the name `cgr-mirror`.
    * **Access Level** — Set this as required for your organization. Checking the **Public** box means `docker login` is not required.
    * **Project quota limits** — Leave at `-1` for unlimited or set as required.
    * **Proxy Cache** — Leave this toggled off.
4. Click **OK**

Then, perform the following steps to create a new replication rule:

1. Navigate to **Administration > Replications**.
2. Click the **+ NEW REPLICATION RULE** button.
3. Create a new rule with these details:
    * **Name** — This can be whatever you like. This guide uses the name `cgr-mirror`.
    * **Replication mode** — Must be `Pull-based`.
    * **Source registry** — Specify the `cgr.dev` endpoint.
    * **Source resource filter > Name** — Set this to `[[ORGANIZATION]]/*` to copy every image in your organization, or to `[[ORGANIZATION]]/[[IMAGE]]` to copy one image. Without a name filter, Harbor tries to list every repository your pull token can access, and the replication fails if it can't list any one of them.
    * **Source resource filter > Tag** — (Optional) Set this to copy only matching tags, such as `latest`. An image can have thousands of tags, and without a tag filter, Harbor copies all of them.
    * **Destination > Namespace** — This should be the project you created before.
    * **Destination > Flattening** — Set to `Flatten All Levels`. This removes the organization name from the path.
    * **Trigger Mode** — Set to `Scheduled` to run the replication regularly or `Manual` to trigger on an ad hoc basis.
    * **Bandwidth** — Leave at `-1` for unlimited or set as required.
    * **Override** — Ensure this is enabled so that tags in the destination project are replaced when they change.
4. Click the **Save** button.

To trigger the replication manually, select the `cgr-mirror` rule in the table and click the **REPLICATE** button. Then, navigate to **Projects > cgr-mirror** and observe images populating.

If the `cgr-mirror` project is private, log in with `docker login` as described in the proxy cache section. Then pull images from the project:

```shell
docker pull [[HARBOR_URL]]/cgr-mirror/[[IMAGE]]:[[TAG]]
```

Again, be sure to replace this command's placeholder values as necessary.

## Learn more

If you haven't already done so, you may find it useful to review our [Registry overview](/chainguard/containers/registry/overview/) to learn more about Chainguard's registry. You can also learn more about Chainguard Containers by checking out our [Containers documentation](/chainguard/containers/overview/).

Additionally, if you'd like to learn more about Harbor, we encourage you to refer to the [official Harbor documentation](https://goharbor.io/docs).
