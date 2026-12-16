---
title: "How to use Chainguard Helm charts"
linktitle: "Using Chainguard Helm charts"
aliases:
- /chainguard/chainguard-images/how-to-use/use-chainguard-helm-charts/
- /chainguard/containers/how-to-use/use-chainguard-helm-charts/
type: "article"
description: "A primer on how to use Chainguard-provided upstream Helm charts to deploy Chainguard container images"
lead: "A primer on how to use Chainguard-provided upstream Helm charts to deploy Chainguard container images"
date: 2025-07-11T08:49:31+00:00
lastmod: 2026-12-11T14:28:07+00:00
draft: false
tags: ["Chainguard Containers", "Helm charts", "Product"]
images: []
weight: 10
toc: true
---

[Helm](https://helm.sh) is a package manager for Kubernetes that simplifies the installation and management of applications by automating the creation of Kubernetes resources. Helm charts are reusable, versioned packages that define a collection of Kubernetes resources required to run an application or service. You use Helm to define, install, and perform upgrades to your applications on Kubernetes.

For organizations looking to deploy their Chainguard container images with Helm, Chainguard provides upstream-produced Helm charts. These charts are available from the Chainguard Registry and are intended for customers who are either looking to get started with Helm or are looking for better, trusted alternatives to the public charts they may already be using.

> Chainguard also offers a limited set of Helm charts to go with a set of Chainguard-created containers labeled as iamguarded, designed specifically to support organizations migrating off of Bitnami. Learn more about these in [How to use Chainguard iamguarded Helm charts](/chainguard/containers/using-and-deploying/helm-charts/use-chainguard-iamguarded-helm-charts/).

The community charts have been tested by Chainguard to confirm they produce expected deployment results using the following policies:

- Version streaming: Chainguard commits to supporting chart and image versions that match the latest upstream project chart. Within that latest chart we will support the associated image versions.
- Testing policy: We test the latest charts with the supported version streams and functionally validate by deploying the Helm chart in its representative environment and exercising the various functionality of the chart(s). We’ll also continue publishing end-of-life (EOL) version streams as long as they continue to pass our functional validation.

Chainguard makes the provenance of these charts clear. Helm charts are packaged as [OCI artifacts](https://www.chainguard.dev/supply-chain-security-101/what-are-oci-artifacts) using the upstream version adding an appended revision suffix for updates that include material changes to the chart; otherwise, tags will float based as their dependent images update. The OCI artifacts are signed and generate provenance attestations that link to the exact image digests used to ensure that all artifacts are cryptographically verifiable end-to-end for integrity and origin.

You can find Helm charts in the [Chainguard Console](/platform/console/images-directory/#find-helm-charts-in-the-chainguard-console) and in the [Chainguard Directory](/chainguard/containers/registry/chainguard-directory/#find-helm-charts-in-the-chainguard-directory).

Before you can use a chart, it must be added to your organization. Enterprise customers with Catalog licensing can add charts and their required images from the Chainguard Console. For instructions, see [Self-serve Helm charts](/get-started/self-serve/helm-charts/).

The following is an instructional guide for Chainguard users that are looking for Helm charts to use with their Chainguard container images.

You can use these Helm charts with Chainguard FIPS container images by choosing a FIPS chart version during install. For example:

```
helm install --version 3-fips ...
```

## How chart updates deliver image updates

Chainguard rebuilds container images regularly to pick up the latest package versions and CVE fixes. Chart builds run in the same pipeline: whenever Chainguard builds a new image, it automatically kicks off a build for the corresponding Helm chart, which follows shortly after. This keeps your images and charts in sync.

A chart tag refers to a chart version, not to a fixed set of images. While Chainguard maintains a chart version, it rolls the underlying image digests forward within that version's tags, so even a specific tag like `10.5.13-r1` keeps pointing at the latest images for that chart version. As with image tags, you can pick a tag fidelity that matches your upgrade appetite — `latest`, a version stream, or a specific `x.y.y-r#` version.

Which chart versions Chainguard maintains depends on the chart:

- **Charts with a single version stream**: Most charts have one. Only the current chart version gets image digest updates. When a newer chart version ships, older chart versions stay in your registry, but they keep the image digests they had at that point and get no further image updates.
- **Charts with multiple version streams**: A few charts, such as cert-manager, dapr, and keda, have separate version streams that follow the upstream project's release tracks. Each supported stream gets image digest updates until its end-of-life date.

To keep getting image fixes from a single-stream chart, upgrade to the current chart version when it ships.

Helm will not apply these updates on its own. A release picks up newer images only when something triggers a redeploy: a `helm upgrade`, or a controller such as Argo CD or Flux reconciling the release. A chart referenced by tag then pulls the current chart digest along with its newer image digests. Running a `helm upgrade` on the same tag will resolve to its newest digest the tag pins to.

To pin both the chart and its images to a fixed, reproducible set, reference the chart by digest instead of by tag. Your deployment then stays fixed to the exact images the chart referenced when you recorded that digest. To pick up newer images, update your pinned digest to the current one. The [Pin to digest](#pin-to-digest) section covers how to do this.

## Authentication

You will need to authenticate to pull charts. These instructions explain how to use charts and images with the `cgr.dev` repository. If you have mirrored or copied the charts and images to an organization-specific registry, you will need to adapt these instructions to authenticate to your registry, as appropriate.

This section presents multiple authentication methods:

- Use Helm values with `global.imagePullSecrets`
- Deploy a Chainguard Helm chart using a Kubernetes pull secret
- Use cluster node-scoped registry permissions

### Use Helm values with `global.imagePullSecrets`

When performing authentication via a `global.imagePullSecrets` key-value pair, include the following in your `values.yaml` file.

```yaml
global:
  imagePullSecrets:
    - name: chainguard-pull-secret
```

### Deploy a Chainguard Helm chart using a Kubernetes pull secret

To begin, generate a pull token.

```sh
chainctl auth configure-docker --pull-token --save --ttl=24h
```

You don't need to run `chainctl auth login` first; `configure-docker` authenticates you when no valid token is available.

This token expires in 24 hours by default, which can be modified using the
`--ttl` flag. It sets the duration for the validity of the token. The maximum
valid value is `8760h` (equivalent to 365 days), Valid unit strings range from
nanoseconds to hours and are `ns`, `us`, `ms`, `s`, `m`, and `h`, for example
`--ttl=24h`.

You will be asked which location the pull token will be associated with, select the **charts** org under your main org. It will look similar to this example.

```shell
    With which location is the pull token associated?

    [chainguard.edu] chainguard.edu This group holds the private Chainguard Images hosted under    cgr.dev/chainguard.edu
  > ├ [charts]
    └ [iamguarded-charts]
```

Find the username and password that are contained in the pull token, as in this sample output:

```sh
chainctl auth configure-docker --pull-token --save --ttl=24h

  ✔ Selected folder chainguard.edu.

To use this pull token in another environment, run this command:

    docker login "cgr.dev" --username "[[IDENTITY_ID]]" --password "[[PULL_TOKEN]]"

Configuring identity "[[IDENTITY_ID]]" for pulls from cgr.dev (expires 2025-06-12T09:27:45-05:00).
Overwriting existing credentials.
```

Save the credentials as variables, like this.

```sh
HELMUSER="[[IDENTITY_ID]]"

HELMPASS="[[PULL_TOKEN]]"
```

Create your Kubernetes secret using the variables you just created, replacing `[[NAMESPACE]]` with your Kubernetes namespace.

```sh
kubectl create secret docker-registry chainguard-pull-secret \
  --docker-server=cgr.dev \
  --docker-username=$(echo $HELMUSER) \
  --docker-password=$(echo $HELMPASS) \
  -n [[NAMESPACE]]
```

Log in to the `cgr.dev` Helm registry. The secret you just created covers the image pulls your pods make, but it has no effect on the Helm client, which authenticates on its own to fetch the chart.

```sh
helm registry login cgr.dev \
  --username=$HELMUSER \
  --password=$HELMPASS
```

Reference the secret in your Helm installation, replacing `[[ORGANIZATION]]` with your organization's name:

```sh
helm install grafana oci://cgr.dev/[[ORGANIZATION]]/charts/grafana \
  --set "global.imagePullSecrets[0].name=chainguard-pull-secret"
```

When the install is successful, it returns a confirmation message, like this:

```sh
Pulled: cgr.dev/chainguard.edu/charts/grafana:10.5.13
Digest: sha256:2629f907b15f26c706b5668b5700340b851176a10f55cf709f89a3701f2b4220
NAME: grafana
LAST DEPLOYED: Thu Jan 29 08:19:23 2026
NAMESPACE: default
STATUS: deployed
REVISION: 1
NOTES:
1. Get your 'admin' user password by running:

   kubectl get secret --namespace default grafana -o jsonpath="{.data.admin-password}" | base64 --decode ; echo


2. The Grafana server can be accessed via port 80 on the following DNS name from within your cluster:

   grafana.default.svc.cluster.local

   Get the Grafana URL to visit by running these commands in the same shell:
     export POD_NAME=$(kubectl get pods --namespace default -l "app.kubernetes.io/name=grafana,app.kubernetes.io/instance=grafana" -o jsonpath="{.items[0].metadata.name}")
     kubectl --namespace default port-forward $POD_NAME 3000

3. Login with the password from step 1 and the username: admin
#################################################################################
######   WARNING: Persistence is disabled!!! You will lose your data when   #####
######            the Grafana pod is terminated.                            #####
#################################################################################
```

## Best practices with cluster node-scoped registry permissions

If you manage access and permissions at cluster-wide and node-specific levels, these are some best practices to consider.

### Pin to digest

It is strongly recommended that you deploy Chainguard-provided charts by pinning to digest.

Using tags can be problematic because tags are mutable and the images described by the chart will change regularly when the images themselves are updated.

Pinning the chart by digest ensures you are running a consistent set of images and removes the possibility of unexpected breaking changes.

Pin to digests like this:

1. Get the digest.

  ```sh
  crane digest cgr.dev/[[ORGANIZATION]]/charts/grafana:10.5.13
  ```

  Which returns a digest like this:

  ```response
  sha256:38850bacab587e4cf1177d0fe5b8bd62bad27d3f04f5a1c65ddcd86ea9748a73
  ```

1. Use the digest to install your chart, replacing `sha256:[[DIGEST]]` with the response you just received.

  ```sh
  helm install grafana \
  oci://cgr.dev/[[ORGANIZATION]]/charts/grafana@sha256:[[DIGEST]]
  ```

If you must, use tags like this:

```sh
helm install grafana oci://cgr.dev/[[ORGANIZATION]]/charts/grafana --version 10.5.13
```

### Review Helm chart default values

The chart provides security-minded defaults that are sensible but may not suit all use cases. Review the chart's `values.yaml` for the full range of configuration options and adjust as needed.

#### Override the version of an image being deployed with the chart

There may be times when you need to override the version of an image that is set to be deployed with a chart. The override values vary between charts.

Refer to the documentation for charts in the Chainguard Console in the **Helm charts** page, accessible from the sidebar. Find your chart in the list and select it, then click through the tabs across the top of the page to learn more about the chart. For example, you can find the default values for the Grafana Helm chart in [its Default Values tab](https://console.chainguard.dev/org/$ORGANIZATION$/helm/organization/community-chart/grafana/defaultValues).

#### Example of overriding tag and digest

When you override values, you need to stay aware of how the original value was being used and think through the implications of your change.

For example, because Chainguard specifies digests in our chart values, you need to override that digest along with the tag. In the following commands, replace `[[CHART]]` with the chart's name, `[[DIGEST]]` with the image digest, and `[[TAG]]` with the image tag.

Use:

```sh
helm install [[CHART]] --set image.digest=[[DIGEST]]
```

or

```sh
helm install [[CHART]] --set image.tag=[[TAG]] --set image.digest=""
```

**Do not** use:

```sh
helm install [[CHART]] --set image.tag=[[TAG]]
```

Getting this wrong could cause you to unknowingly run the version specified by the digest instead of the version you intend.

## Helm chart usage examples

### Install with details in a file

You can put values in a file, such as our `values.yaml` sample, and then refer to the file in your install command by passing the detail in a flag.

```sh
image:
  registry: cgr.dev
  repository: [[ORGANIZATION]]/grafana # replace [[ORGANIZATION]]
  tag: latest # pin to specific version instead of latest
```

Then you refer to the file like this:

```sh
helm install grafana oci://cgr.dev/[[ORGANIZATION]]/charts/grafana \
  --values ./values.yaml
```

### Install on AWS Elastic Kubernetes Service (EKS) auto mode

When installing on EKS Auto Mode, you may need to create a storage class for the Helm chart's pod(s). This can be done by creating a storage class:

```sh
cat <<EOF | kubectl apply -f -
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-automode
provisioner: ebs.csi.eks.amazonaws.com
parameters:
  type: gp3
  encrypted: "true"
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
EOF
```

You then pass the storage class's name to the `helm install` command. Here, we use `grafana` as an example:

```sh
helm install grafana oci://cgr.dev/[[ORGANIZATION]]/charts/grafana \
  --set "global.imagePullSecrets[0].name=chainguard-pull-secret" \
  --set "persistence.storageClass=gp3-automode"
```

### Install using a mirror

Many customers choose to handle container images by overriding the Chainguard repository and registry and using their own internal mirror. How you set this up depends on your chosen solution, but it does affect these Helm charts. You will need to override values in the Helm chart with the appropriate new values for your mirror.

One way you can do this is with the `chainctl image helm values` command, which generates minimal Helm value overrides that modify image references in a Chainguard Helm chart to refer to a different registry and/or organization that you specify. Refer to [[chainctl images helm values](/platform/chainctl/chainctl-docs/chainctl_images_helm_values/)] for specifics along with:

```sh
chainctl images helm values --help
```

This command is a subcommand of [chainctl images helm](/platform/chainctl/chainctl-docs/chainctl_images_helm/), which groups Helm chart related commands.

## Troubleshooting

To check the Helm configuration, you can run `helm install` with `--dry-run` flag. This will output the generated Kubernetes YAML. Double check the values for the image and `imagePullSecrets` to ensure they point to the correct registry and authentication is in place.

To see the files, run:

```sh
helm pull --untar oci://cgr.dev/[[ORGANIZATION]]/charts/grafana
```

To get the `values.yaml` so you can examine it, run:

```sh
helm show values oci://cgr.dev/[[ORGANIZATION]]/charts/grafana
```

If `helm registry login` fails, or if the login succeeds and the install then returns a `403`, refer to [Troubleshoot registry authentication errors](/chainguard/containers/troubleshooting/registry-errors/). Those two failures have different causes, and that page tells them apart. If the install succeeds and the pods then stay in `ImagePullBackOff`, refer to [Pods stuck in ImagePullBackOff](/chainguard/containers/troubleshooting/registry-errors/#pods-stuck-in-imagepullbackoff).

Refer to the [Helm commands documentation](https://helm.sh/docs/helm/) for more information.
