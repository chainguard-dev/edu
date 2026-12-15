---
title: "Chainguard products changelog"
linktitle: "Changelog"
type: "article"
description: "Weekly changelog of Chainguard product updates — product announcements, breaking changes, container images reaching end-of-life or the end of their grace period, and images newly added to it."
date: 2026-07-28T00:00:00+00:00
lastmod: 2026-12-15T14:18:04+00:00
draft: false
tags: ["Chainguard Containers", "Changelog"]
images: []
weight: 80
toc: true
tocEndLevel: 2
---

This page logs Chainguard product updates week by week, newest first: product announcements, breaking changes, container images that reached end-of-life or the end of their grace period, and images newly added to the catalog. Each event is listed once, in the week it first appeared.

Breaking changes and product announcements cover the entire Chainguard portfolio, while end-of-life, availability, and new-image entries relate specifically to Chainguard Containers. This page summarizes the changes most likely to affect your work rather than every change Chainguard ships. Routine updates, such as new tags for existing images, are not listed individually. For the current tags and versions of any container image, refer to its entry in the [Chainguard Directory](https://images.chainguard.dev/directory).

## Week of 2026-12-14

{{< changelog-label "Product Announcements" >}}

### Chainguard Repository adds private uploads, virtual repositories, and a temporary registry (beta)

_Launched December 8, 2026._

Chainguard Repository now stores the packages and images you build next to the open source you pull from Chainguard. Five features are in beta:

- **Private package uploads:** publish your own JavaScript, Java, Go, Python, and .NET packages and pull them from the same endpoint as your open source. This extends the Go and Java beta from November 2026. Ask your account team to join.
- **Private image uploads:** push the container images you build to `cgruser.dev` under the same Chainguard login you use for Chainguard Containers. An organization owner accepts the upload terms once, with `chainctl repository accept-terms`, before the first push.
- **Temporary registry:** push and pull an image with no account. Each image deletes itself within 24 hours. For details, refer to [Chainguard Temporary Registry](/chainguard/containers/registry/temporary-registry/).
- **Virtual repositories:** give each environment, such as production or development, its own endpoint with its own upstream settings, cooldown, blocklist, and allowlist. Manage them with `chainctl`.
- **Policy management in the Chainguard Console:** view each policy in effect, see what it blocked and why, test a policy with a dry run, and grant an override for a specific artifact. The console covers [container policies](/chainguard/chainguard-repository/container-policies/) now; to manage [library policies](/chainguard/chainguard-repository/library-policies/) there, contact your account team.

For details, read [Chainguard Repository is now your trusted place to pull and store artifacts](https://www.chainguard.dev/unchained/chainguard-repository-is-now-your-trusted-place-to-pull-and-store-artifacts) and the [Chainguard Repository overview](/chainguard/chainguard-repository/overview/).

### cg-pcre2 and experimental `-theseus` images

_Launched December 10, 2026._

cg-pcre2 is a memory-safe Rust rewrite of PCRE2, the regular expression library in about a quarter of the Chainguard Containers catalog, including `nginx`, `php`, and `haproxy`. It matches the ABI of PCRE2 10.49, so software built against PCRE2 loads it directly. It's the third Guarded Component from Chainguard Project Theseus, after challoc and Thwart, and its source is on [GitHub](https://github.com/chainguard-project-theseus/cg-pcre2).

cg-pcre2 ships in new experimental `-theseus` images, such as `nginx-theseus` and `php-theseus`, listed under this week's new images. A `-theseus` image is the standard image with every applicable Guarded Component swapped in. Run them in test or staging environments, not production.

To get `-theseus` images, opt in with a Custom Assembly overlay, for one repository or your whole organization. Your organization needs an entitlement for each matching standard image, such as `nginx` for `nginx-theseus`. For the steps, refer to [Test Guarded Components with experimental -theseus images](/chainguard/containers/guarded-components/). For background, read [Introducing cg-pcre2: A memory-safe rewrite of PCRE2 available in experimental images](https://www.chainguard.dev/unchained/introducing-cg-pcre2-a-memory-safe-rewrite-of-pcre2-available-in-experimental-images).

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `py3-numpy:2.2` | 2026-12-09 | 2027-06-09 |

{{< changelog-label "New Images" >}}

Chainguard built 70 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/falco-driver-loader/versions"><code>falco-driver-loader</code></a></td><td>application +fips</td><td>2026-12-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/istio-proxy-openssl-fips/versions"><code>istio-proxy-openssl-fips</code></a></td><td>fips</td><td>2026-12-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/neo4j-fips/versions"><code>neo4j-fips</code></a></td><td>fips</td><td>2026-12-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/apparmor-loader/versions"><code>apparmor-loader</code></a></td><td>application +fips</td><td>2026-12-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/opensandbox-execd/versions"><code>opensandbox-execd</code></a></td><td>application</td><td>2026-12-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/opensandbox-image-committer/versions"><code>opensandbox-image-committer</code></a></td><td>application</td><td>2026-12-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/opensandbox-ingress/versions"><code>opensandbox-ingress</code></a></td><td>application</td><td>2026-12-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-manila-csi-plugin/versions"><code>openstack-manila-csi-plugin</code></a></td><td>application +fips</td><td>2026-12-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/shield-fetch/versions"><code>shield-fetch</code></a></td><td>application</td><td>2026-12-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/signoz-schema-migrator/versions"><code>signoz-schema-migrator</code></a></td><td>application +fips</td><td>2026-12-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/activemq-artemis-broker-kubernetes/versions"><code>activemq-artemis-broker-kubernetes</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/aerospike-kubernetes-operator/versions"><code>aerospike-kubernetes-operator</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/docker-dind-rootless/versions"><code>docker-dind-rootless</code></a></td><td>application +fips</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/gdal-theseus/versions"><code>gdal-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/git-sync-theseus/versions"><code>git-sync-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/git-theseus/versions"><code>git-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/haproxy-ingress-theseus/versions"><code>haproxy-ingress-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/haproxy-theseus/versions"><code>haproxy-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/httpd-theseus/versions"><code>httpd-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/ingress-nginx-controller-theseus/versions"><code>ingress-nginx-controller-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/ingress-nginx-custom-error-pages-theseus/versions"><code>ingress-nginx-custom-error-pages-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/mariadb-theseus/versions"><code>mariadb-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/nginx-theseus/versions"><code>nginx-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openbao-plugin-kms-azure/versions"><code>openbao-plugin-kms-azure</code></a></td><td>application +fips</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openresty-theseus/versions"><code>openresty-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openscap-theseus/versions"><code>openscap-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/php-theseus/versions"><code>php-theseus</code></a></td><td>base</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/postgis-theseus/versions"><code>postgis-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/r-base-theseus/versions"><code>r-base-theseus</code></a></td><td>base</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/semgrep-theseus/versions"><code>semgrep-theseus</code></a></td><td>application</td><td>2026-12-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/activemq-artemis-broker-init/versions"><code>activemq-artemis-broker-init</code></a></td><td>application</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/apache-kyuubi/versions"><code>apache-kyuubi</code></a></td><td>application +fips</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/boky-postfix-theseus/versions"><code>boky-postfix-theseus</code></a></td><td>application</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/clamav-theseus/versions"><code>clamav-theseus</code></a></td><td>application</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cloud-provider-harvester/versions"><code>cloud-provider-harvester</code></a></td><td>application</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-tyk-gateway-ee/versions"><code>commercial-tyk-gateway-ee</code></a></td><td>commercial +fips</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/hive/versions"><code>hive</code></a></td><td>application +fips</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kestra/versions"><code>kestra</code></a></td><td>application</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/multus-cni-thick/versions"><code>multus-cni-thick</code></a></td><td>application +fips</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/numaflow/versions"><code>numaflow</code></a></td><td>application +fips</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-cloud-controller-manager/versions"><code>openstack-cloud-controller-manager</code></a></td><td>application +fips</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/signoz/versions"><code>signoz</code></a></td><td>application +fips</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/supabase-studio-fips/versions"><code>supabase-studio-fips</code></a></td><td>fips</td><td>2026-12-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/datahub-actions/versions"><code>datahub-actions</code></a></td><td>application</td><td>2026-12-11</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/datahub-mae-consumer/versions"><code>datahub-mae-consumer</code></a></td><td>application +fips</td><td>2026-12-11</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/celery-exporter/versions"><code>celery-exporter</code></a></td><td>application +fips</td><td>2026-12-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cloudnative-pg-timescaledb-oss/versions"><code>cloudnative-pg-timescaledb-oss</code></a></td><td>application</td><td>2026-12-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/concourse-oci-build-task/versions"><code>concourse-oci-build-task</code></a></td><td>application</td><td>2026-12-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/helmunittest-helm-unittest/versions"><code>helmunittest-helm-unittest</code></a></td><td>application +fips</td><td>2026-12-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/maxmindinc-geoipupdate/versions"><code>maxmindinc-geoipupdate</code></a></td><td>application</td><td>2026-12-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/pelias-libpostal-service/versions"><code>pelias-libpostal-service</code></a></td><td>application +fips</td><td>2026-12-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/trino-gateway/versions"><code>trino-gateway</code></a></td><td>application</td><td>2026-12-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/wildbitca-provider-family-cloudflare/versions"><code>wildbitca-provider-family-cloudflare</code></a></td><td>application</td><td>2026-12-14</td></tr>
</tbody>
</table>

## Week of 2026-12-07

{{< changelog-label "Product Announcements" >}}

### Premium Chainguard Containers in Amazon ECR Public

_Launched November 30, 2026._

Amazon ECR Public now supports premium repositories, and Chainguard is a launch partner. Chainguard offers 76 premium container images in the [Amazon ECR Public Gallery](https://gallery.ecr.aws/), next to the free Chainguard images already there. Of the 76, 75 have a FIPS variant and 66 have a Helm chart.

You buy the images through the gallery or AWS Marketplace and can pull them right away, with billing through your AWS account. Amazon ECR Public checks for an active subscription on every pull, IAM policies control who can pull, and Amazon ECR pull through cache keeps the images in sync in a private registry. For details, read [Chainguard is a launch partner for premium repositories in Amazon ECR Public](https://www.chainguard.dev/unchained/chainguard-is-a-launch-partner-for-premium-repositories-in-amazon-ecr-public) and the AWS [repository types](https://docs.aws.amazon.com/AmazonECR/latest/public/public-repository-types.html) documentation.

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `eks-distro:1.34` | 2026-12-02 | 2027-12-02 |

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `nodejs:25` | 2026-06-01 | 2026-12-01 |

{{< changelog-label "New Images" >}}

Chainguard built 63 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td colspan="3">
<details>
<summary><strong><code>terrakube-*</code></strong> — 4 images</summary>
<table>
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/terrakube-api-server/versions"><code>terrakube-api-server</code></a></td><td>application</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/terrakube-executor/versions"><code>terrakube-executor</code></a></td><td>application</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/terrakube-open-registry/versions"><code>terrakube-open-registry</code></a></td><td>application</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/terrakube-ui/versions"><code>terrakube-ui</code></a></td><td>application</td><td>2026-11-30</td></tr>
</tbody>
</table>
</details>
</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/activemq-artemis-operator/versions"><code>activemq-artemis-operator</code></a></td><td>application +fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/ascender-operator/versions"><code>ascender-operator</code></a></td><td>application +fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/envoy-openssl/versions"><code>envoy-openssl</code></a></td><td>application +fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/escalator/versions"><code>escalator</code></a></td><td>application +fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/md2conf/versions"><code>md2conf</code></a></td><td>application</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/modelexpress/versions"><code>modelexpress</code></a></td><td>application</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/newrelic-dotnet-agent/versions"><code>newrelic-dotnet-agent</code></a></td><td>application</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/nvidia-container-toolkit-fips/versions"><code>nvidia-container-toolkit-fips</code></a></td><td>fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/pyptp/versions"><code>pyptp</code></a></td><td>application</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/strimzi-maven-builder/versions"><code>strimzi-maven-builder</code></a></td><td>application +fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/tippecanoe/versions"><code>tippecanoe</code></a></td><td>application +fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/trivy-ui/versions"><code>trivy-ui</code></a></td><td>application +fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/trust-pkg-debian-trixie/versions"><code>trust-pkg-debian-trixie</code></a></td><td>application</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/wait4x-fips/versions"><code>wait4x-fips</code></a></td><td>fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-function-aws-query/versions"><code>crossplane-function-aws-query</code></a></td><td>application +fips</td><td>2026-12-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-ironic-oshelm-fips/versions"><code>openstack-ironic-oshelm-fips</code></a></td><td>fips</td><td>2026-12-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/redis-theseus/versions"><code>redis-theseus</code></a></td><td>application</td><td>2026-12-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sveltos-addon-controller/versions"><code>sveltos-addon-controller</code></a></td><td>application</td><td>2026-12-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/valkey-theseus/versions"><code>valkey-theseus</code></a></td><td>application</td><td>2026-12-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/adb/versions"><code>adb</code></a></td><td>application</td><td>2026-12-02</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/klipper-lb/versions"><code>klipper-lb</code></a></td><td>application +fips</td><td>2026-12-02</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/strimzi-buildah/versions"><code>strimzi-buildah</code></a></td><td>application +fips</td><td>2026-12-02</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sveltos-event-manager/versions"><code>sveltos-event-manager</code></a></td><td>application +fips</td><td>2026-12-02</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/valkey-operator/versions"><code>valkey-operator</code></a></td><td>application +fips</td><td>2026-12-02</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/datahub-mce-consumer/versions"><code>datahub-mce-consumer</code></a></td><td>application +fips</td><td>2026-12-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/datahub-upgrade/versions"><code>datahub-upgrade</code></a></td><td>application +fips</td><td>2026-12-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/fluent-plugin-kafka/versions"><code>fluent-plugin-kafka</code></a></td><td>application</td><td>2026-12-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/hadoop/versions"><code>hadoop</code></a></td><td>application +fips</td><td>2026-12-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openbao-snapshot-agent/versions"><code>openbao-snapshot-agent</code></a></td><td>application +fips</td><td>2026-12-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openmetadata-server/versions"><code>openmetadata-server</code></a></td><td>application +fips</td><td>2026-12-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openmpi/versions"><code>openmpi</code></a></td><td>application +fips</td><td>2026-12-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-cinder-csi-plugin/versions"><code>openstack-cinder-csi-plugin</code></a></td><td>application +fips</td><td>2026-12-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-ovn-oshelm/versions"><code>openstack-ovn-oshelm</code></a></td><td>application +fips</td><td>2026-12-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/angie/versions"><code>angie</code></a></td><td>application +fips</td><td>2026-12-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cyberchef/versions"><code>cyberchef</code></a></td><td>application</td><td>2026-12-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/harvester-csi-driver/versions"><code>harvester-csi-driver</code></a></td><td>application</td><td>2026-12-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openbao-csi-provider/versions"><code>openbao-csi-provider</code></a></td><td>application +fips</td><td>2026-12-04</td></tr>
</tbody>
</table>

## Week of 2026-11-30

{{< changelog-label "Product Announcements" >}}

### Thwart, a Project Theseus template engine for Java

_Launched November 24, 2026._

Thwart is the second Guarded Component in Project Theseus: an experimental template engine for Spring web applications. It compiles templates to Java at build time, so nothing interprets a template at runtime and server-side template injection can't happen.

Thwart replaces Thymeleaf, JSP, FreeMarker, and Velocity on Java 8 and later. Migrating changes your templates, so Thwart ships tooling that a coding agent can use to move an existing app onto it. The source is on [GitHub](https://github.com/chainguard-project-theseus/thwart) under the Apache 2.0 license. For details, read [Project Theseus: Thwart removes template injection from Java web apps](https://www.chainguard.dev/unchained/project-theseus-thwart-removes-template-injection-from-java-web-apps).

{{< changelog-label "Breaking Changes" >}}

### chainctl moves from a Homebrew formula to a cask

_Effective November 24, 2026._

Chainguard's Homebrew tap, `chainguard-dev/tap`, now ships `chainctl` as a cask instead of a formula. The formula stays at version 0.2.407 and gets no further updates. New installations with `brew install chainguard-dev/tap/chainctl` get the cask and need no extra steps.

- **Affected:** anyone who installed `chainctl` with Homebrew before November 24, 2026. Homebrew moves these installations to the cask only if the cask is trusted, and the documented install command trusted only the formula. As a result, `brew update` prints `Not automatically installing chainguard-dev/tap/chainctl because the migration target is not trusted` one time, and `chainctl` then stays at 0.2.407 without further warnings.
- **Action:** run `brew list --formula chainctl`. If it lists files, follow [Move a formula installation to the cask](/platform/chainctl-usage/how-to-install-chainctl/#move-a-formula-installation-to-the-cask), which trusts the cask, removes the formula, and reinstalls `chainctl` from the cask.

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `longhorn-backing-image-manager:1.9` | 2026-11-27 | 2027-05-27 |
| `longhorn-instance-manager:1.9` | 2026-11-27 | 2027-05-27 |
| `longhorn-ui:1.9` | 2026-11-27 | 2027-05-27 |
| `liberica:8` | 2026-11-30 | 2027-05-30 |
| `libreoffice:26.2` | 2026-11-30 | 2027-05-30 |

{{< changelog-label "New Images" >}}

Chainguard built 84 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td colspan="3">
<details>
<summary><strong><code>karmada-*</code></strong> — 8 images</summary>
<table>
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/karmada-webhook/versions"><code>karmada-webhook</code></a></td><td>application</td><td>2026-11-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/karmada-aggregated-apiserver/versions"><code>karmada-aggregated-apiserver</code></a></td><td>application</td><td>2026-11-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/karmada-controller-manager/versions"><code>karmada-controller-manager</code></a></td><td>application</td><td>2026-11-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/karmada-descheduler/versions"><code>karmada-descheduler</code></a></td><td>application</td><td>2026-11-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/karmada-metrics-adapter/versions"><code>karmada-metrics-adapter</code></a></td><td>application</td><td>2026-11-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/karmada-scheduler/versions"><code>karmada-scheduler</code></a></td><td>application</td><td>2026-11-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/karmada-search/versions"><code>karmada-search</code></a></td><td>application</td><td>2026-11-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/karmada-agent/versions"><code>karmada-agent</code></a></td><td>application</td><td>2026-11-26</td></tr>
</tbody>
</table>
</details>
</td></tr>
<tr><td colspan="3">
<details>
<summary><strong><code>openstack-*</code></strong> — 7 images</summary>
<table>
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-placement-oshelm-fips/versions"><code>openstack-placement-oshelm-fips</code></a></td><td>fips</td><td>2026-11-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-cinder-oshelm-fips/versions"><code>openstack-cinder-oshelm-fips</code></a></td><td>fips</td><td>2026-11-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-neutron-oshelm-fips/versions"><code>openstack-neutron-oshelm-fips</code></a></td><td>fips</td><td>2026-11-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-manila-oshelm-fips/versions"><code>openstack-manila-oshelm-fips</code></a></td><td>fips</td><td>2026-11-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-client-oshelm-fips/versions"><code>openstack-client-oshelm-fips</code></a></td><td>fips</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-octavia-oshelm-fips/versions"><code>openstack-octavia-oshelm-fips</code></a></td><td>fips</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-barbican-oshelm-fips/versions"><code>openstack-barbican-oshelm-fips</code></a></td><td>fips</td><td>2026-11-30</td></tr>
</tbody>
</table>
</details>
</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/go-httpbin/versions"><code>go-httpbin</code></a></td><td>application</td><td>2026-11-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/pdc-agent/versions"><code>pdc-agent</code></a></td><td>application</td><td>2026-11-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/starrocks-be/versions"><code>starrocks-be</code></a></td><td>application +fips</td><td>2026-11-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sveltos-sveltoscluster-manager/versions"><code>sveltos-sveltoscluster-manager</code></a></td><td>application +fips</td><td>2026-11-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/agentgateway-controller/versions"><code>agentgateway-controller</code></a></td><td>application</td><td>2026-11-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/airflow-pgbouncer-exporter/versions"><code>airflow-pgbouncer-exporter</code></a></td><td>application +fips</td><td>2026-11-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cubejs/versions"><code>cubejs</code></a></td><td>application</td><td>2026-11-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/lean/versions"><code>lean</code></a></td><td>base</td><td>2026-11-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sail-operator/versions"><code>sail-operator</code></a></td><td>application +fips</td><td>2026-11-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sveltos-classifier/versions"><code>sveltos-classifier</code></a></td><td>application +fips</td><td>2026-11-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/binfmt/versions"><code>binfmt</code></a></td><td>application</td><td>2026-11-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cubestore/versions"><code>cubestore</code></a></td><td>application +fips</td><td>2026-11-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/data-prepper-fips/versions"><code>data-prepper-fips</code></a></td><td>fips</td><td>2026-11-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/grafana-operator-iamguarded/versions"><code>grafana-operator-iamguarded</code></a></td><td>application +fips</td><td>2026-11-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/wait4x/versions"><code>wait4x</code></a></td><td>application</td><td>2026-11-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/ejbca-cert-manager-issuer/versions"><code>ejbca-cert-manager-issuer</code></a></td><td>application +fips</td><td>2026-11-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/image-pull-secrets-provisioner/versions"><code>image-pull-secrets-provisioner</code></a></td><td>application +fips</td><td>2026-11-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/noir/versions"><code>noir</code></a></td><td>application +fips</td><td>2026-11-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/thanos-geomys-fips/versions"><code>thanos-geomys-fips</code></a></td><td>fips</td><td>2026-11-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/arcadedb/versions"><code>arcadedb</code></a></td><td>application +fips</td><td>2026-11-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/spilo-fips/versions"><code>spilo-fips</code></a></td><td>fips</td><td>2026-11-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/starrocks-fe-fips/versions"><code>starrocks-fe-fips</code></a></td><td>fips</td><td>2026-11-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/airbyte-source-declarative-manifest/versions"><code>airbyte-source-declarative-manifest</code></a></td><td>application +fips</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/apache-iceberg-fips/versions"><code>apache-iceberg-fips</code></a></td><td>fips</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/apprise/versions"><code>apprise</code></a></td><td>application</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/buildbarn-bb-runner-installer/versions"><code>buildbarn-bb-runner-installer</code></a></td><td>application</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/chaos-coredns/versions"><code>chaos-coredns</code></a></td><td>application</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cryostat-cryostat/versions"><code>cryostat-cryostat</code></a></td><td>application</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/healthchecks/versions"><code>healthchecks</code></a></td><td>application +fips</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/holmesgpt/versions"><code>holmesgpt</code></a></td><td>application +fips</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/installer-base/versions"><code>installer-base</code></a></td><td>application +fips</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/mago/versions"><code>mago</code></a></td><td>application</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/opensearchservice-controller/versions"><code>opensearchservice-controller</code></a></td><td>application +fips</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/py3-prek/versions"><code>py3-prek</code></a></td><td>application</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/query-exporter/versions"><code>query-exporter</code></a></td><td>application</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sap-machine/versions"><code>sap-machine</code></a></td><td>application +fips</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/snipe-it/versions"><code>snipe-it</code></a></td><td>application</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/talos-imager/versions"><code>talos-imager</code></a></td><td>application</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/windmill-extra/versions"><code>windmill-extra</code></a></td><td>application</td><td>2026-11-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/apm-agent-java/versions"><code>apm-agent-java</code></a></td><td>application +fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/aws-api-mcp-server/versions"><code>aws-api-mcp-server</code></a></td><td>application +fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/batfish/versions"><code>batfish</code></a></td><td>application</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cpptrace/versions"><code>cpptrace</code></a></td><td>application</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cyclops/versions"><code>cyclops</code></a></td><td>application +fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/datafusion/versions"><code>datafusion</code></a></td><td>application</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/fail2ban/versions"><code>fail2ban</code></a></td><td>application</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kmcp-controller/versions"><code>kmcp-controller</code></a></td><td>application +fips</td><td>2026-11-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubefledged-controller/versions"><code>kubefledged-controller</code></a></td><td>application</td><td>2026-11-30</td></tr>
</tbody>
</table>

## Week of 2026-11-23

{{< changelog-label "Product Announcements" >}}

### Athena Partner API

_Launched November 19, 2026._

Athena shield partners can now use an API, through `chainctl` or REST, to register the mitigations they can deliver and report the ones they ship. The API replaces the hand-reviewed capability manifests partners used before:

- Partners register the mitigation methods they support, such as WAF rules, detection signatures, and virtual patches. Chainguard reviews and approves each method.
- Approved partners receive findings through the Athena OSV API, limited to the ones they can mitigate.
- Partners report a status for each finding: `MITIGATED`, `DECLINED`, or `FAILED`. Chainguard shares which findings have a partner mitigation in place with Athena members.

To get Athena partner permissions, contact your Chainguard account team. For details, read [Announcing the Athena Partner API](https://www.chainguard.dev/unchained/announcing-the-athena-partner-api).

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `spark:4.0` | 2026-11-23 | 2027-05-23 |

{{< changelog-label "New Images" >}}

Chainguard built 19 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-function-python/versions"><code>crossplane-function-python</code></a></td><td>application</td><td>2026-11-16</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/codex-security/versions"><code>codex-security</code></a></td><td>application</td><td>2026-11-17</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/temporal-worker-controller/versions"><code>temporal-worker-controller</code></a></td><td>application +fips</td><td>2026-11-17</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/calico-calico/versions"><code>calico-calico</code></a></td><td>application +fips</td><td>2026-11-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/calico-third-party-cni-plugins/versions"><code>calico-third-party-cni-plugins</code></a></td><td>application +fips</td><td>2026-11-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sglang/versions"><code>sglang</code></a></td><td>ai</td><td>2026-11-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/starrocks-fe/versions"><code>starrocks-fe</code></a></td><td>application</td><td>2026-11-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sveltos-shard-controller/versions"><code>sveltos-shard-controller</code></a></td><td>application +fips</td><td>2026-11-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/arize-phoenix/versions"><code>arize-phoenix</code></a></td><td>application</td><td>2026-11-19</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/debezium-connect-fips/versions"><code>debezium-connect-fips</code></a></td><td>fips</td><td>2026-11-19</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sveltos-healthcheck-manager/versions"><code>sveltos-healthcheck-manager</code></a></td><td>application +fips</td><td>2026-11-19</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/karmada-operator/versions"><code>karmada-operator</code></a></td><td>application</td><td>2026-11-20</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/karmada-scheduler-estimator/versions"><code>karmada-scheduler-estimator</code></a></td><td>application</td><td>2026-11-20</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/oc-mirror-fips/versions"><code>oc-mirror-fips</code></a></td><td>fips</td><td>2026-11-22</td></tr>
</tbody>
</table>

## Week of 2026-11-16

{{< changelog-label "Product Announcements" >}}

### Project Theseus

_Launched November 13, 2026._

Project Theseus is a new Chainguard initiative to rebuild the core components of open source and eliminate entire classes of bugs, rather than patching the same kinds of vulnerabilities again and again. It's an experiment and a set of public repositories:

- Each component's source is public on GitHub from the day Chainguard announces it.
- Conformance results and performance comparisons follow as they're ready, along with formal proofs for the most critical pieces.
- Chainguard's catalog of production images, and the packages behind them, shapes each component's design and serves as its test bed.

The first component is [challoc](https://github.com/chainguard-dev/challoc), a memory allocator written in Rust, built to replace glibc malloc, jemalloc, tcmalloc, and mimalloc. Chainguard images don't change. For details, read [Introducing Project Theseus, starting with challoc](https://www.chainguard.dev/unchained/introducing-project-theseus-starting-with-challoc).

### Athena's second wave of vulnerability disclosures

_Launched November 12, 2026._

Athena disclosed 12 more silent vulnerabilities, which upstream projects fixed without saying so. All 12 are in Java projects, across nine libraries, and two are critical authentication bypasses. Chainguard Libraries customers can get remediated versions from Chainguard Repository, published at the same time as the advisories:

- Each advisory is in Chainguard's free, public VEX feed, with affected versions listed.
- Each remediated version keeps the package coordinates your application already uses and adds a Chainguard version qualifier (`-0cgr.n`), so adopting it takes a lockfile change and a rebuild.

For the full list, read [Athena's second wave](https://www.chainguard.dev/unchained/athenas-second-wave).

### Chainguard Starter and Chainguard Team self-serve plans

_Launched November 17, 2026._

You can now sign up for Chainguard and start pulling images without talking to sales:

- **Chainguard Starter** is free and needs no credit card. It gives a small team access to Chainguard Containers, Chainguard Libraries, and other Chainguard products, within usage limits.
- **Chainguard Team** is a paid plan that raises most Starter limits and adds ticket support. You pay by card.

Enterprise plans, which add features such as FIPS images, SSO, and custom policies, remain available by contract. To discuss one, [contact Chainguard](https://www.chainguard.dev/contact). To compare plans, refer to [Chainguard plans](/get-started/self-serve/plans/). For prices, refer to the [Chainguard pricing page](https://www.chainguard.dev/pricing).

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `mattermost:11.4` | 2026-05-15 | 2026-11-15 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `dotnet:8` | 2026-11-10 | 2027-05-10 |
| `dotnet:9` | 2026-11-10 | 2027-05-10 |
| `helm:3` | 2026-11-11 | 2027-05-11 |
| `cockroach:25.2` | 2026-11-12 | 2027-05-12 |
| `cockroach-openssl:25.2` | 2026-11-12 | 2027-05-12 |
| `pg_partman:14` | 2026-11-12 | 2027-05-12 |
| `pgvector:14` | 2026-11-12 | 2027-05-12 |
| `postgresql:14` | 2026-11-12 | 2027-05-12 |

{{< changelog-label "New Images" >}}

Chainguard built 25 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/aws-route53-controller/versions"><code>aws-route53-controller</code></a></td><td>application +fips</td><td>2026-11-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/grafana-pyroscope-fips/versions"><code>grafana-pyroscope-fips</code></a></td><td>fips</td><td>2026-11-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-openvswitch-oshelm/versions"><code>openstack-openvswitch-oshelm</code></a></td><td>application +fips</td><td>2026-11-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/chainguard-k8s-node-gcp/versions"><code>chainguard-k8s-node-gcp</code></a></td><td>base</td><td>2026-11-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/dify-web/versions"><code>dify-web</code></a></td><td>application +fips</td><td>2026-11-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/k8s-node-collector/versions"><code>k8s-node-collector</code></a></td><td>application</td><td>2026-11-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kata-monitor/versions"><code>kata-monitor</code></a></td><td>application +fips</td><td>2026-11-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kgateway-envoy-wrapper/versions"><code>kgateway-envoy-wrapper</code></a></td><td>application +fips</td><td>2026-11-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kgateway-sds/versions"><code>kgateway-sds</code></a></td><td>application +fips</td><td>2026-11-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/logstash-with-opensearch-syslog-output-plugins/versions"><code>logstash-with-opensearch-syslog-output-plugins</code></a></td><td>application +fips</td><td>2026-11-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/querybook/versions"><code>querybook</code></a></td><td>application +fips</td><td>2026-11-11</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/gitaly-init-cgroups/versions"><code>gitaly-init-cgroups</code></a></td><td>application +fips</td><td>2026-11-12</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/neuvector-registry-adapter/versions"><code>neuvector-registry-adapter</code></a></td><td>application +fips</td><td>2026-11-12</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/oc-mirror/versions"><code>oc-mirror</code></a></td><td>application</td><td>2026-11-12</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/gosu-fips/versions"><code>gosu-fips</code></a></td><td>fips</td><td>2026-11-13</td></tr>
</tbody>
</table>

## Week of 2026-11-09

{{< changelog-label "Product Announcements" >}}

### SCIM 2.0 user provisioning and group-to-role mapping

_Launched November 5, 2026._

Chainguard now supports SCIM 2.0 provisioning from Okta and Microsoft Entra ID. Your identity provider can now manage Chainguard access for you:

- Provision and deactivate Chainguard users
- Map identity provider groups to built-in or custom Chainguard roles

Existing users keep their access when you turn on provisioning, and administrators can turn provisioning off if needed. For details, refer to [Provision Chainguard users with SCIM](/platform/administration/custom-idps/scim-provisioning/scim-overview/). For setup steps, refer to the guides for [Okta](/platform/administration/custom-idps/scim-provisioning/okta-scim/) and [Microsoft Entra ID](/platform/administration/custom-idps/scim-provisioning/ms-entra-id-scim/).

### Breaking-change endpoint for Chainguard Athena

_Launched November 5, 2026._

Chainguard Athena members can now opt into a separate `cgb` endpoint. It delivers package fixes that include breaking API or interface changes, along with backward-compatible fixes. The existing `cgp` endpoint continues to deliver backward-compatible fixes only, so current setups don't change.

Use `cgb` when a vulnerability fix requires a breaking change, and keep routine patching on `cgp`. OSV and VEX feeds identify `.cgb` versions as fixed. For more, refer to [Chainguard endpoints now handle breaking changes](https://www.chainguard.dev/unchained/chainguard-endpoints-now-handle-breaking-changes).

### Private package uploads for Chainguard Repository (beta)

_Launched November 4, 2026._

Chainguard Repository now offers an invite-only beta for publishing internal Go modules and Java packages. Your uploaded packages resolve through the same authenticated endpoint as open source and Chainguard-remediated packages:

- Your uploaded versions take precedence during resolution.
- Dependencies your packages declare still pass through upstream policy gates.

The beta doesn't scan the contents of uploaded packages and has no Chainguard Console upload interface.

### Guarded Entrypoint for Custom Assembly (beta)

_Launched November 4, 2026._

Guarded Entrypoint adds a Chainguard-built startup wrapper to a Custom Assembly image, so you no longer need a derived image to configure startup. The wrapper can:

- Resolve environment variable secrets from Google Secret Manager, Vault, or Consul
- Build a Java truststore at runtime
- Run TCP or file preflight checks
- Override the application command

It forwards signals to the application and preserves its exit code. Because you deploy the image Chainguard built and signed, you keep its provenance and Chainguard's rebuilds. For details, refer to [Guarded Entrypoint for Custom Assembly](/chainguard/containers/custom-assembly/guarded-entrypoint/overview/).

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `knative-operator:1.20` | 2026-05-06 | 2026-11-06 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `vitess:23` | 2026-11-04 | 2027-05-04 |
| `ruby3.2-rails:8.0` | 2026-11-07 | 2027-05-07 |
| `ruby3.3-rails:8.0` | 2026-11-07 | 2027-05-07 |
| `ruby3.4-rails:8.0` | 2026-11-07 | 2027-05-07 |
| `ruby4.0-rails:8.0` | 2026-11-07 | 2027-05-07 |

{{< changelog-label "New Images" >}}

Chainguard built 41 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td colspan="3">
<details>
<summary><strong><code>openstack-*</code></strong> — 7 images (with FIPS variants)</summary>
<table>
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-mariadb-oshelm/versions"><code>openstack-mariadb-oshelm</code></a></td><td>application +fips</td><td>2026-11-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-nova-api-kolla/versions"><code>openstack-nova-api-kolla</code></a></td><td>application</td><td>2026-11-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-nova-compute-kolla/versions"><code>openstack-nova-compute-kolla</code></a></td><td>application</td><td>2026-11-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-nova-conductor-kolla/versions"><code>openstack-nova-conductor-kolla</code></a></td><td>application</td><td>2026-11-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-nova-novncproxy-kolla/versions"><code>openstack-nova-novncproxy-kolla</code></a></td><td>application</td><td>2026-11-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-nova-scheduler-kolla/versions"><code>openstack-nova-scheduler-kolla</code></a></td><td>application</td><td>2026-11-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-nova-ssh-kolla/versions"><code>openstack-nova-ssh-kolla</code></a></td><td>application</td><td>2026-11-06</td></tr>
</tbody>
</table>
</details>
</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kube-startup-cpu-boost/versions"><code>kube-startup-cpu-boost</code></a></td><td>application</td><td>2026-11-02</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/netbox-operator/versions"><code>netbox-operator</code></a></td><td>application +fips</td><td>2026-11-02</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/supabase-postgres/versions"><code>supabase-postgres</code></a></td><td>application</td><td>2026-11-02</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/adoptium-jdk-openssl-fips/versions"><code>adoptium-jdk-openssl-fips</code></a></td><td>fips</td><td>2026-11-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/amazon-corretto-jdk-openssl-fips/versions"><code>amazon-corretto-jdk-openssl-fips</code></a></td><td>fips</td><td>2026-11-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/buildpack-deps/versions"><code>buildpack-deps</code></a></td><td>base</td><td>2026-11-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-provider-opentofu/versions"><code>crossplane-provider-opentofu</code></a></td><td>application +fips</td><td>2026-11-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/pg-protocol/versions"><code>pg-protocol</code></a></td><td>application</td><td>2026-11-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/rancher-turtles/versions"><code>rancher-turtles</code></a></td><td>application</td><td>2026-11-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/spark-operator-kubectl/versions"><code>spark-operator-kubectl</code></a></td><td>application</td><td>2026-11-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-insights/versions"><code>crossplane-azure-insights</code></a></td><td>application</td><td>2026-11-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/debezium-server/versions"><code>debezium-server</code></a></td><td>application +fips</td><td>2026-11-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/supabase-postgres-meta-fips/versions"><code>supabase-postgres-meta-fips</code></a></td><td>fips</td><td>2026-11-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/argo-workflows-crdinstaller/versions"><code>argo-workflows-crdinstaller</code></a></td><td>application +fips</td><td>2026-11-05</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/aws-cloudwatch-controller/versions"><code>aws-cloudwatch-controller</code></a></td><td>application +fips</td><td>2026-11-05</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/dra-driver-nvidia-gpu/versions"><code>dra-driver-nvidia-gpu</code></a></td><td>application +fips</td><td>2026-11-05</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/velero-plugin-for-openstack/versions"><code>velero-plugin-for-openstack</code></a></td><td>application +fips</td><td>2026-11-05</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/buildkite-agent-metrics/versions"><code>buildkite-agent-metrics</code></a></td><td>application</td><td>2026-11-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubevirt-gpu-device-plugin/versions"><code>kubevirt-gpu-device-plugin</code></a></td><td>application +fips</td><td>2026-11-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/vgpu-device-manager/versions"><code>vgpu-device-manager</code></a></td><td>ai +fips</td><td>2026-11-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/zenoh/versions"><code>zenoh</code></a></td><td>application</td><td>2026-11-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cypress-included/versions"><code>cypress-included</code></a></td><td>application</td><td>2026-11-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/nginx-gateway-fabric/versions"><code>nginx-gateway-fabric</code></a></td><td>application +fips</td><td>2026-11-07</td></tr>
</tbody>
</table>

## Week of 2026-11-02

{{< changelog-label "Product Announcements" >}}

### GitLab Enterprise Edition is now available as a Chainguard Commercial Build

_Launched October 29, 2026._

Chainguard now builds and maintains GitLab Enterprise Edition (EE) as a Commercial Build, Chainguard's bespoke paid build service. Commercial software often ships as binaries or on general-purpose base images, carrying OS-level vulnerabilities, no SBOM, and no CVE remediation SLAs, which makes it hard to hold every containerized workload to one security standard.

The GitLab EE image provides:

- Minimal, hardened images with zero known CVEs
- Full provenance, SBOMs, and cryptographic signatures
- FIPS readiness
- Continuous maintenance and vulnerability remediation, built in Chainguard's SLSA Level 3 Factory
- CVE remediation SLAs: 7 days for critical; 14 days for high, medium, and low

Customers keep their existing GitLab license; Chainguard provides and maintains the hardened image, removing the need to repackage, harden, and patch GitLab internally. For more, see [Introducing Chainguard Commercial Builds](https://www.chainguard.dev/unchained/introducing-chainguard-commercial-builds).

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `knative-eventing:1.20` | 2026-04-29 | 2026-10-29 |
| `knative-serving:1.20` | 2026-04-29 | 2026-10-29 |
| `vitess:22` | 2026-04-29 | 2026-10-29 |
| `mysql:8.0` | 2026-04-30 | 2026-10-30 |
| `nodejs:20` | 2026-04-30 | 2026-10-30 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `kube-conformance:1.34` | 2026-10-27 | 2027-04-27 |
| `kubernetes:1.34` | 2026-10-27 | 2027-04-27 |
| `rke2-runtime:1.34` | 2026-10-27 | 2027-04-27 |
| `python:3.10` | 2026-10-31 | 2027-04-30 |
| `tekton-pipelines:1.6` | 2026-10-31 | 2027-04-30 |

{{< changelog-label "New Images" >}}

Chainguard built 63 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/cvat-ui/versions"><code>cvat-ui</code></a></td><td>application</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/etcd-defrag/versions"><code>etcd-defrag</code></a></td><td>application</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/k3s-fips/versions"><code>k3s-fips</code></a></td><td>fips</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/keto/versions"><code>keto</code></a></td><td>application</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubescape-host-scanner/versions"><code>kubescape-host-scanner</code></a></td><td>application</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/lmstack-lora-controller/versions"><code>lmstack-lora-controller</code></a></td><td>application +fips</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/nats-boot-config/versions"><code>nats-boot-config</code></a></td><td>application</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openfga-cli/versions"><code>openfga-cli</code></a></td><td>application +fips</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/rancher-system-agent/versions"><code>rancher-system-agent</code></a></td><td>application</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/supabase-postgres-meta/versions"><code>supabase-postgres-meta</code></a></td><td>application</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/tenv/versions"><code>tenv</code></a></td><td>application</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/terraform-docs/versions"><code>terraform-docs</code></a></td><td>application</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/toxiproxy/versions"><code>toxiproxy</code></a></td><td>application</td><td>2026-10-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/aguara/versions"><code>aguara</code></a></td><td>application</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/argocd-operator/versions"><code>argocd-operator</code></a></td><td>application</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/chaos-dlv/versions"><code>chaos-dlv</code></a></td><td>application</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/dufs/versions"><code>dufs</code></a></td><td>application</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/elastic-connectors/versions"><code>elastic-connectors</code></a></td><td>application +fips</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/envoy-sidecar-helper/versions"><code>envoy-sidecar-helper</code></a></td><td>application</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/extension-auto-registration-kubernetes/versions"><code>extension-auto-registration-kubernetes</code></a></td><td>application +fips</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/k8s-metacollector/versions"><code>k8s-metacollector</code></a></td><td>application</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubeconform/versions"><code>kubeconform</code></a></td><td>application</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/migrate/versions"><code>migrate</code></a></td><td>application</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/nuclio-dashboard/versions"><code>nuclio-dashboard</code></a></td><td>application +fips</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/oathkeeper-maester/versions"><code>oathkeeper-maester</code></a></td><td>application</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/osv-scanner/versions"><code>osv-scanner</code></a></td><td>application +fips</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/prometheus-prefect-exporter/versions"><code>prometheus-prefect-exporter</code></a></td><td>application</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/prometheus-rds-exporter/versions"><code>prometheus-rds-exporter</code></a></td><td>application +fips</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/temporal-benchmark-workers/versions"><code>temporal-benchmark-workers</code></a></td><td>application</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/version-checker/versions"><code>version-checker</code></a></td><td>application</td><td>2026-10-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-provider-grafana/versions"><code>crossplane-provider-grafana</code></a></td><td>application +fips</td><td>2026-10-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-provider-helm/versions"><code>crossplane-provider-helm</code></a></td><td>application +fips</td><td>2026-10-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kafka-synth-client/versions"><code>kafka-synth-client</code></a></td><td>application</td><td>2026-10-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/supabase-storage-api-fips/versions"><code>supabase-storage-api-fips</code></a></td><td>fips</td><td>2026-10-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sveltos-access-manager/versions"><code>sveltos-access-manager</code></a></td><td>application +fips</td><td>2026-10-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/agentgateway/versions"><code>agentgateway</code></a></td><td>application</td><td>2026-10-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/betterleaks/versions"><code>betterleaks</code></a></td><td>application</td><td>2026-10-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/chrony/versions"><code>chrony</code></a></td><td>application +fips</td><td>2026-10-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cimg-base/versions"><code>cimg-base</code></a></td><td>application</td><td>2026-10-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/data-prepper/versions"><code>data-prepper</code></a></td><td>application</td><td>2026-10-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kapitan/versions"><code>kapitan</code></a></td><td>application</td><td>2026-10-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/litellm-fips/versions"><code>litellm-fips</code></a></td><td>fips</td><td>2026-10-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/aide/versions"><code>aide</code></a></td><td>application</td><td>2026-10-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cimg-node/versions"><code>cimg-node</code></a></td><td>application</td><td>2026-10-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/curl-jq/versions"><code>curl-jq</code></a></td><td>application +fips</td><td>2026-10-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/datahub-frontend-react/versions"><code>datahub-frontend-react</code></a></td><td>application</td><td>2026-10-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kine/versions"><code>kine</code></a></td><td>application</td><td>2026-10-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/podman/versions"><code>podman</code></a></td><td>application +fips</td><td>2026-10-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/velero-plugin-for-alicloud/versions"><code>velero-plugin-for-alicloud</code></a></td><td>application +fips</td><td>2026-10-30</td></tr>
</tbody>
</table>

## Week of 2026-10-26

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `airflow:2` | 2026-04-22 | 2026-10-22 |
| `airflow-core:2` | 2026-04-22 | 2026-10-22 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `apache-pulsar:4.0` | 2026-10-21 | 2027-04-21 |
| `rancher:2.11` | 2026-10-24 | 2027-04-24 |
| `rancher-agent:2.11` | 2026-10-24 | 2027-04-24 |
| `rancher-charts:2.11` | 2026-10-24 | 2027-04-24 |
| `rancher-dashboard:2.11` | 2026-10-24 | 2027-04-24 |
| `rancher-kontainer-driver-metadata:2.11` | 2026-10-24 | 2027-04-24 |
| `rancher-ui:2.11` | 2026-10-24 | 2027-04-24 |

{{< changelog-label "New Images" >}}

Chainguard built 47 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td colspan="3">
<details>
<summary><strong><code>commercial-gitlab-*</code></strong> — 5 images (with FIPS variants)</summary>
<table>
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-gitlab-geo-logcursor-ee/versions"><code>commercial-gitlab-geo-logcursor-ee</code></a></td><td>commercial +fips</td><td>2026-10-19</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-gitlab-sidekiq-ee/versions"><code>commercial-gitlab-sidekiq-ee</code></a></td><td>commercial +fips</td><td>2026-10-19</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-gitlab-toolbox-ee/versions"><code>commercial-gitlab-toolbox-ee</code></a></td><td>commercial +fips</td><td>2026-10-19</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-gitlab-webservice-ee/versions"><code>commercial-gitlab-webservice-ee</code></a></td><td>commercial +fips</td><td>2026-10-19</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-gitlab-workhorse-ee/versions"><code>commercial-gitlab-workhorse-ee</code></a></td><td>commercial +fips</td><td>2026-10-19</td></tr>
</tbody>
</table>
</details>
</td></tr>
<tr><td colspan="3">
<details>
<summary><strong><code>sentry-*</code></strong> — 6 images (with FIPS variants)</summary>
<table>
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/sentry/versions"><code>sentry</code></a></td><td>application +fips</td><td>2026-10-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sentry-launchpad/versions"><code>sentry-launchpad</code></a></td><td>application +fips</td><td>2026-10-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sentry-relay/versions"><code>sentry-relay</code></a></td><td>application +fips</td><td>2026-10-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sentry-taskbroker/versions"><code>sentry-taskbroker</code></a></td><td>application +fips</td><td>2026-10-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sentry-uptime-checker/versions"><code>sentry-uptime-checker</code></a></td><td>application +fips</td><td>2026-10-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sentry-vroom/versions"><code>sentry-vroom</code></a></td><td>application +fips</td><td>2026-10-23</td></tr>
</tbody>
</table>
</details>
</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/automq/versions"><code>automq</code></a></td><td>application +fips</td><td>2026-10-19</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/gke-deploy/versions"><code>gke-deploy</code></a></td><td>application +fips</td><td>2026-10-19</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/aws-elasticache-controller/versions"><code>aws-elasticache-controller</code></a></td><td>application +fips</td><td>2026-10-20</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/node-red/versions"><code>node-red</code></a></td><td>application</td><td>2026-10-21</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sloth/versions"><code>sloth</code></a></td><td>application +fips</td><td>2026-10-21</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/vllm-omni/versions"><code>vllm-omni</code></a></td><td>ai +fips</td><td>2026-10-21</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/aws-sns-controller/versions"><code>aws-sns-controller</code></a></td><td>application +fips</td><td>2026-10-22</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/gitleaks/versions"><code>gitleaks</code></a></td><td>application +fips</td><td>2026-10-22</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubernetes-csi-driver-smb/versions"><code>kubernetes-csi-driver-smb</code></a></td><td>application +fips</td><td>2026-10-22</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/mpi-operator/versions"><code>mpi-operator</code></a></td><td>application +fips</td><td>2026-10-22</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/supabase-storage-api/versions"><code>supabase-storage-api</code></a></td><td>application</td><td>2026-10-22</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/snuba/versions"><code>snuba</code></a></td><td>application +fips</td><td>2026-10-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/supabase-studio/versions"><code>supabase-studio</code></a></td><td>application</td><td>2026-10-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/symbolicator/versions"><code>symbolicator</code></a></td><td>application +fips</td><td>2026-10-23</td></tr>
</tbody>
</table>

## Week of 2026-10-19

{{< changelog-label "Product Announcements" >}}

### Custom Assembly Overlays is now available in Early Access

_Launched October 13, 2026._

Custom Assembly Overlays applies custom packages and configurations to specific image tags within a multi-version repository, rather than across every tag. Per-image Custom Assembly applies changes to all tags in a repository, which can break builds when a package requires a specific runtime — for example, adding a Python 3.13 package to a Python 3.11 image. Overlays limit customizations to compatible tags, so unrelated versions keep building while one repository still serves every team.

Key capabilities:

- **Targeted bindings:** apply overlays to exact tags (such as `3.13`), variants (such as `-dev` images), all tags in a repository, or every repository in an organization, including repositories created later.
- **Reusable overlays:** define packages, environment variables, annotations, certificates, and user accounts once, then reuse them across bindings with `chainctl` or Terraform.
- **Version templates:** add `py{{major}}.{{minor}}-cryptography` once, and each tag resolves it to its own version — `3.12` tags get `py3.12-cryptography`, `3.14` tags get `py3.14-cryptography`.
- **Terraform resource:** manage overlays and bindings with the new [`image_overlay`](https://registry.terraform.io/providers/chainguard-dev/chainguard/latest/docs/resources/image_overlay) resource.

Chainguard Containers customers who don't use unique tags can start today, beginning with repositories that have no existing per-image customizations. See the [Custom Assembly Overlays documentation](/chainguard/containers/custom-assembly/overlays/).

### Chainguard Libraries for .NET is now available in Beta

_Launched October 14, 2026._

[Chainguard Libraries for .NET](/chainguard/libraries/dotnet/) extends Chainguard Libraries into the .NET ecosystem, covering C#, F#, and Visual Basic. It replaces public NuGet feeds with a secure-by-default Chainguard endpoint that filters dependencies through automated malware and greyware scanning and customizable organization policies, reducing exposure to supply chain attacks.

### Chainguard Libraries for Go is now available in Beta

_Launched October 14, 2026._

[Chainguard Libraries for Go](/chainguard/libraries/go/) extends Chainguard Libraries into the Go ecosystem. It provides a secure endpoint for pulling Go packages, reducing exposure to malicious modules and the operational burden of CVE remediation. The release includes organization policies, malware and greyware scanning, CVE remediation, and private package uploads (in beta).

### Chainguard Harness is now available in Beta

_Launched October 14, 2026._

Chainguard Harness uses a frontier AI model to find real, exploitable vulnerabilities in application code, surfaces only findings that reproduce in a running application, and returns fixes reviewed by a Chainguard engineer. It catches what static scanners miss — logic flaws, injection, and resource exhaustion that appear only at runtime — without requiring your own access to frontier models. The beta waitlist is open at [chainguard.dev/harness](https://www.chainguard.dev/harness).

### Chainguard Checks is now available in Beta

_Launched October 14, 2026._

Chainguard Checks replaces slow, vulnerable CI runners with fast, hardened microVMs that handle credentials securely and enforce egress policies by default. Where Chainguard Actions secures the actions that define build and test steps, Chainguard Checks secures where those steps run. Engineers and agents can run CI tests before submitting code, so pull requests pass the first time. A free 30-day trial is available at [chainguard.dev/checks](https://chainguard.dev/checks).

### Chainguard Workspaces is now available in Beta

_Launched October 14, 2026._

Chainguard Workspaces gives each AI coding agent an isolated, hardened microVM with no access to developer credentials and fast start, revert, and resume. Running agents directly on developer machines exposes SSH keys, cloud credentials, and internal networks to prompt injection and rogue dependencies, and concurrent agents collide over ports, processes, and shared local state. Workspaces contains each agent workflow instead. A free 30-day trial is available at [chainguard.dev/workspaces](https://chainguard.dev/workspaces).

{{< changelog-label "Breaking Changes" >}}

### Artifact signatures moving to Sigstore v3 — upgrade to Cosign v3.1.1

_Effective December 15, 2026._

Chainguard is moving the signature and attestation format for the container images and Helm charts it signs from Sigstore v2 to Sigstore v3. Chainguard dual-signs every artifact with both formats from November 16, 2026 to December 15, 2026, then signs new artifacts with the v3 format only. Verifying the v3 format requires Cosign v3.1.1 or later. Cosign v3 verifies both formats, so you can upgrade today; it is already the default in Homebrew and most install paths. Already-published artifacts keep verifying, because Cosign v3 still reads v2 signatures.

- **Affected:** anyone using Cosign to verify Chainguard container images or Helm charts. Staying on Cosign v2 (or v3.1.0 and earlier) past December 15, 2026 leaves you unable to verify artifacts Chainguard publishes after that date. Two cases need more than a version bump: custom verification tooling built against the Cosign libraries, because the library API changed in v3; and mirroring Chainguard artifacts into a registry that doesn't support the OCI 1.1 Referrers API, because signatures may not copy alongside the mirrored artifacts.
- **Action:** upgrade to Cosign v3.1.1 or later before December 15, 2026 — see the [Cosign install guide](/open-source/sigstore/cosign/how-to-install-cosign/). Run `cosign version` to check your current version. If you built custom verification tooling against the Cosign libraries, review it against the v3 libraries. If you mirror artifacts, confirm your registry supports the OCI 1.1 Referrers API. For either case, contact your account team for help.

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `envoy:1.34` | 2026-04-15 | 2026-10-15 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `camunda-zeebe:8.7` | 2026-10-13 | 2027-04-13 |
| `envoy:1.36` | 2026-10-14 | 2027-04-14 |
| `kuma:2.7` | 2026-10-19 | 2027-04-19 |

{{< changelog-label "New Images" >}}

Chainguard built 45 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td colspan="3">
<details>
<summary><strong><code>crossplane-*</code></strong> — 9 images (with FIPS variants)</summary>
<table>
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-function-kcl/versions"><code>crossplane-function-kcl</code></a></td><td>application +fips</td><td>2026-10-12</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-gcp-bigquery/versions"><code>crossplane-gcp-bigquery</code></a></td><td>application +fips</td><td>2026-10-15</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-gcp-cloudfunctions/versions"><code>crossplane-gcp-cloudfunctions</code></a></td><td>application +fips</td><td>2026-10-15</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-gcp-cloudrun/versions"><code>crossplane-gcp-cloudrun</code></a></td><td>application +fips</td><td>2026-10-15</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-gcp-cloudscheduler/versions"><code>crossplane-gcp-cloudscheduler</code></a></td><td>application +fips</td><td>2026-10-15</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-gcp-datastream/versions"><code>crossplane-gcp-datastream</code></a></td><td>application +fips</td><td>2026-10-15</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-gcp-secretmanager/versions"><code>crossplane-gcp-secretmanager</code></a></td><td>application +fips</td><td>2026-10-15</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azuread/versions"><code>crossplane-azuread</code></a></td><td>application</td><td>2026-10-16</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-provider-nop/versions"><code>crossplane-provider-nop</code></a></td><td>application</td><td>2026-10-16</td></tr>
</tbody>
</table>
</details>
</td></tr>
<tr><td colspan="3">
<details>
<summary><strong><code>openstack-*</code></strong> — 6 images (with FIPS variants)</summary>
<table>
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-designate-oshelm/versions"><code>openstack-designate-oshelm</code></a></td><td>application +fips</td><td>2026-10-13</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-heat-oshelm/versions"><code>openstack-heat-oshelm</code></a></td><td>application +fips</td><td>2026-10-13</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-ironic-oshelm/versions"><code>openstack-ironic-oshelm</code></a></td><td>application</td><td>2026-10-13</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-ceph-config-helper-fips/versions"><code>openstack-ceph-config-helper-fips</code></a></td><td>fips</td><td>2026-10-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-glance-oshelm-fips/versions"><code>openstack-glance-oshelm-fips</code></a></td><td>fips</td><td>2026-10-15</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-horizon-oshelm/versions"><code>openstack-horizon-oshelm</code></a></td><td>application</td><td>2026-10-15</td></tr>
</tbody>
</table>
</details>
</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubevirt-cdi-importer/versions"><code>kubevirt-cdi-importer</code></a></td><td>application +fips</td><td>2026-10-13</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/logstash-fips/versions"><code>logstash-fips</code></a></td><td>fips</td><td>2026-10-13</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/mountpoint-s3-csi-driver-fips/versions"><code>mountpoint-s3-csi-driver-fips</code></a></td><td>fips</td><td>2026-10-13</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openspec/versions"><code>openspec</code></a></td><td>application +fips</td><td>2026-10-13</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/tekton-entrypoint-geomys-fips/versions"><code>tekton-entrypoint-geomys-fips</code></a></td><td>fips</td><td>2026-10-13</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/agent-sandbox/versions"><code>agent-sandbox</code></a></td><td>application +fips</td><td>2026-10-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-nginx-ingress-plus-fips/versions"><code>commercial-nginx-ingress-plus-fips</code></a></td><td>commercial</td><td>2026-10-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/eclipse-mosquitto-fips/versions"><code>eclipse-mosquitto-fips</code></a></td><td>fips</td><td>2026-10-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/opentelemetry-dotnet-instrumentation/versions"><code>opentelemetry-dotnet-instrumentation</code></a></td><td>application +fips</td><td>2026-10-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/vouch-proxy/versions"><code>vouch-proxy</code></a></td><td>application</td><td>2026-10-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/goose/versions"><code>goose</code></a></td><td>application</td><td>2026-10-16</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/graphql-exporter/versions"><code>graphql-exporter</code></a></td><td>application</td><td>2026-10-16</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/nemo-gym/versions"><code>nemo-gym</code></a></td><td>ai</td><td>2026-10-16</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/nemo-skills/versions"><code>nemo-skills</code></a></td><td>ai</td><td>2026-10-16</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openscap-fips/versions"><code>openscap-fips</code></a></td><td>fips</td><td>2026-10-16</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/pgroll/versions"><code>pgroll</code></a></td><td>application</td><td>2026-10-16</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/siderolabs-util-linux-tools/versions"><code>siderolabs-util-linux-tools</code></a></td><td>application</td><td>2026-10-16</td></tr>
</tbody>
</table>

## Week of 2026-10-12

{{< changelog-label "Product Announcements" >}}

### Chainguard Actions is now generally available

_Launched October 6, 2026._

Chainguard Actions provides more than 1,000 continuously hardened, drop-in
replacements for GitHub Actions. This release adds:

- Hardening and pinning of transitive action dependencies.
- A hardening report (`Hardening.md`) for every action that lists the
  vulnerabilities removed.
- Self-serve action requests, with a one-business-day SLA so coverage stays
  gapless.
- Automated migration through the Chainguard App or the migration skill.

### The Chainguard Compliance Dashboard is now generally available

_Launched October 7, 2026._

The Chainguard Compliance Dashboard gives security and compliance teams a
centralized view of container compliance, vulnerability posture, and
audit-ready reporting in the Chainguard Console. It continuously logs image
attestations and real-time CVE status, so you don't have to scrape SBOMs or
stitch together periodic scanner reports between audit cycles.

In the Chainguard Console, every FIPS image now shows:

- OpenSCAP scan results against the DISA General Purpose Operating System
  (GPOS) SRG.
- FIPS 140-3 validation details.

Each architecture has a downloadable XCCDF report you can include as
supporting evidence in FedRAMP and other audit packages.

### Guardener is available in Early Access

_Launched October 8, 2026._

Guardener, Chainguard's AI-native adoption agent, automates container
discovery and migration across your organization. In Early Access, Guardener
provides:

- Continuous repository scanning across Dockerfiles, Helm charts, and
  Kubernetes manifests.
- Automated pull requests, configured in YAML, that run image swaps.
- Non-blocking pull request guardrails that guide engineers toward hardened
  images in daily workflows.

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `prometheus:3.10` | 2026-04-08 | 2026-10-08 |

{{< changelog-label "New Images" >}}

Chainguard built 17 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/aws-sqs-controller/versions"><code>aws-sqs-controller</code></a></td><td>application +fips</td><td>2026-10-05</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/zeek/versions"><code>zeek</code></a></td><td>application +fips</td><td>2026-10-05</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/istioctl/versions"><code>istioctl</code></a></td><td>application +fips</td><td>2026-10-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/llm-d-router-coordinator/versions"><code>llm-d-router-coordinator</code></a></td><td>application +fips</td><td>2026-10-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/llm-d-router-disagg-sidecar/versions"><code>llm-d-router-disagg-sidecar</code></a></td><td>application +fips</td><td>2026-10-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/llm-d-router-endpoint-picker/versions"><code>llm-d-router-endpoint-picker</code></a></td><td>application +fips</td><td>2026-10-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-keystone-oshelm-fips/versions"><code>openstack-keystone-oshelm-fips</code></a></td><td>fips</td><td>2026-10-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/verdaccio/versions"><code>verdaccio</code></a></td><td>application</td><td>2026-10-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/whereabouts-fips/versions"><code>whereabouts-fips</code></a></td><td>fips</td><td>2026-10-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-barbican-oshelm/versions"><code>openstack-barbican-oshelm</code></a></td><td>application</td><td>2026-10-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-manila-oshelm/versions"><code>openstack-manila-oshelm</code></a></td><td>application</td><td>2026-10-09</td></tr>
</tbody>
</table>

## Week of 2026-10-05

{{< changelog-label "Product Announcements" >}}

### First Athena vulnerability disclosures

_Launched September 28, 2026._

[Athena](https://www.chainguard.dev/athena), the industry coalition for coordinated defense of open source software, published its first 14 vulnerability disclosures. All 14 are silent vulnerabilities in Java projects: bugs that a later upstream release fixed but that never received a CVE, so vulnerability scanners couldn't flag the affected versions. The batch includes one critical, one high, eight medium, and four low-severity vulnerabilities.

For each disclosure, Chainguard publishes:

- Patch files for every affected version, in the public [Athena repository](https://github.com/chainguard-dev/athena) under each project's original license.
- An advisory in the [Chainguard Libraries VEX feed](/chainguard/libraries/policies-and-security/cve-remediation/#vex), so [scanners that integrate with Chainguard Libraries](/chainguard/libraries/policies-and-security/scanners/) now report these vulnerabilities.
- A remediated version of each affected artifact in Chainguard Repository, for Chainguard Libraries customers.

To adopt a fix, replace the affected version in your lockfile with the remediated version and rebuild. The remediated version keeps the same package coordinates and adds a `-0.cgr.N` suffix, as described in [CVE remediation for Chainguard Libraries](/chainguard/libraries/policies-and-security/cve-remediation/).

Ten new mitigation and detection partners also joined the coalition. For the full partner list and a walkthrough of four of the disclosed vulnerabilities, read the [announcement](https://www.chainguard.dev/unchained/athenas-disclosures-begin).

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `istio:1.27` | 2026-03-30 | 2026-09-30 |
| `istio-cni:1.27` | 2026-03-30 | 2026-09-30 |
| `istio-envoy:1.27` | 2026-03-30 | 2026-09-30 |
| `istio-operator:1.27` | 2026-03-30 | 2026-09-30 |
| `istio-pilot-agent:1.27` | 2026-03-30 | 2026-09-30 |
| `istio-pilot-discovery:1.27` | 2026-03-30 | 2026-09-30 |
| `ruby:3.2` | 2026-03-31 | 2026-09-30 |
| `ztunnel:1.27` | 2026-03-30 | 2026-09-30 |
| `haproxy:2.4` | 2026-04-01 | 2026-10-01 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `nextcloud-server:32` | 2026-09-30 | 2027-03-30 |
| `zabbix:7.4` | 2026-09-30 | 2027-03-30 |
| `zabbix-agent2:7.4` | 2026-09-30 | 2027-03-30 |
| `tekton-pipelines:1.4` | 2026-10-04 | 2027-04-04 |
| `tekton-pipelines:1.5` | 2026-10-04 | 2027-04-04 |

{{< changelog-label "New Images" >}}

Chainguard built 37 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td colspan="3">
<details>
<summary><strong><code>crossplane-*</code></strong> — 8 images (with FIPS variants)</summary>
<table>
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-compute/versions"><code>crossplane-azure-compute</code></a></td><td>application</td><td>2026-09-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-containerservice/versions"><code>crossplane-azure-containerservice</code></a></td><td>application</td><td>2026-09-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-eventhub/versions"><code>crossplane-azure-eventhub</code></a></td><td>application</td><td>2026-09-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-network/versions"><code>crossplane-azure-network</code></a></td><td>application</td><td>2026-09-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-operationalinsights/versions"><code>crossplane-azure-operationalinsights</code></a></td><td>application</td><td>2026-09-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-aws-s3vectors/versions"><code>crossplane-aws-s3vectors</code></a></td><td>application +fips</td><td>2026-09-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-cognitiveservices/versions"><code>crossplane-azure-cognitiveservices</code></a></td><td>application</td><td>2026-09-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-function-extra-resources/versions"><code>crossplane-function-extra-resources</code></a></td><td>application +fips</td><td>2026-09-30</td></tr>
</tbody>
</table>
</details>
</td></tr>
<tr><td colspan="3">
<details>
<summary><strong><code>openstack-*</code></strong> — 10 images</summary>
<table>
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-ceph-config-helper/versions"><code>openstack-ceph-config-helper</code></a></td><td>application</td><td>2026-10-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-cinder-oshelm/versions"><code>openstack-cinder-oshelm</code></a></td><td>application</td><td>2026-10-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-client-oshelm/versions"><code>openstack-client-oshelm</code></a></td><td>application</td><td>2026-10-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-glance-oshelm/versions"><code>openstack-glance-oshelm</code></a></td><td>application</td><td>2026-10-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-keystone-oshelm/versions"><code>openstack-keystone-oshelm</code></a></td><td>application</td><td>2026-10-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-neutron-oshelm/versions"><code>openstack-neutron-oshelm</code></a></td><td>application</td><td>2026-10-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-nova-oshelm/versions"><code>openstack-nova-oshelm</code></a></td><td>application</td><td>2026-10-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-octavia-oshelm/versions"><code>openstack-octavia-oshelm</code></a></td><td>application</td><td>2026-10-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-placement-oshelm/versions"><code>openstack-placement-oshelm</code></a></td><td>application</td><td>2026-10-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-libvirt-oshelm/versions"><code>openstack-libvirt-oshelm</code></a></td><td>application</td><td>2026-10-02</td></tr>
</tbody>
</table>
</details>
</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/longhorn-engine-fips/versions"><code>longhorn-engine-fips</code></a></td><td>fips</td><td>2026-09-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/nemo-rl/versions"><code>nemo-rl</code></a></td><td>ai</td><td>2026-09-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/pmm-server/versions"><code>pmm-server</code></a></td><td>application</td><td>2026-09-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/ray-fips/versions"><code>ray-fips</code></a></td><td>fips</td><td>2026-09-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/datadog-serverless-init/versions"><code>datadog-serverless-init</code></a></td><td>application +fips</td><td>2026-09-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/elasticsearch-iamguarded-fips/versions"><code>elasticsearch-iamguarded-fips</code></a></td><td>fips</td><td>2026-09-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-kyverno-cli/versions"><code>commercial-kyverno-cli</code></a></td><td>commercial</td><td>2026-09-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-kyverno-readiness-checker/versions"><code>commercial-kyverno-readiness-checker</code></a></td><td>commercial</td><td>2026-09-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kserve-llmisvc-controller/versions"><code>kserve-llmisvc-controller</code></a></td><td>ai +fips</td><td>2026-10-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/playwright-chromium/versions"><code>playwright-chromium</code></a></td><td>application</td><td>2026-10-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/aws-lambda-provided/versions"><code>aws-lambda-provided</code></a></td><td>application +fips</td><td>2026-10-02</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/floci/versions"><code>floci</code></a></td><td>application</td><td>2026-10-02</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/livekit-sip/versions"><code>livekit-sip</code></a></td><td>application +fips</td><td>2026-10-02</td></tr>
</tbody>
</table>

## Week of 2026-09-28

{{< changelog-label "Product Announcements" >}}

### FIPS 140-3 validation with post-quantum key exchange

_Launched September 24, 2026._

NIST has validated the Chainguard FIPS Provider for OpenSSL v3.6 under FIPS 140-3 ([Certificate #5523](https://csrc.nist.gov/projects/cryptographic-module-validation-program/certificate/5523)). The module includes:

- Hybrid post-quantum key exchange for TLS, which pairs a classical key exchange with ML-KEM, as an approved FIPS service.
- The standardized post-quantum algorithms ML-KEM, ML-DSA, and SLH-DSA, alongside classical FIPS algorithms such as AES, SHA-2, SHA-3, ECDSA, and RSA.
- Fixes for known CVEs inside the validated module boundary.

Chainguard FIPS container images can [opt in to the v3.6 module](/platform/fips/verify-fips/#opt-in-to-different-fips-provider-versions) starting October 1, 2026. SHA-1 is not an approved algorithm in v3.6, so check [how your workloads use non-approved algorithms](/platform/fips/non-approved-algorithms/) before you switch. For more on the validation and CNSA 2.0, read the [announcement](https://www.chainguard.dev/unchained/announcing-chainguards-industry-first-validated-fips-140-3-module-delivering-post-quantum-readiness).

### Chainguard Libraries for Go and .NET (invite-only beta)

_Launched September 28, 2026._

Chainguard Libraries now covers the Go and .NET ecosystems through an invite-only beta. Organizations accepted into the beta can pull Go and .NET packages from Chainguard Libraries and evaluate them in their existing development workflows.

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `longhorn-ui:1.10` | 2026-09-25 | 2027-03-25 |

{{< changelog-label "New Images" >}}

Chainguard built 19 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/chainguard-server-hypervisor-gcp/versions"><code>chainguard-server-hypervisor-gcp</code></a></td><td>base</td><td>2026-09-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kured/versions"><code>kured</code></a></td><td>application +fips</td><td>2026-09-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/conftest/versions"><code>conftest</code></a></td><td>application +fips</td><td>2026-09-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/foundry/versions"><code>foundry</code></a></td><td>application</td><td>2026-09-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/keepalived/versions"><code>keepalived</code></a></td><td>application +fips</td><td>2026-09-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/mcp-grafana-fips/versions"><code>mcp-grafana-fips</code></a></td><td>fips</td><td>2026-09-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/nix/versions"><code>nix</code></a></td><td>application</td><td>2026-09-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/ray/versions"><code>ray</code></a></td><td>application</td><td>2026-09-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/vault-secrets-webhook/versions"><code>vault-secrets-webhook</code></a></td><td>application +fips</td><td>2026-09-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/argocd-agent/versions"><code>argocd-agent</code></a></td><td>application</td><td>2026-09-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kates/versions"><code>kates</code></a></td><td>application +fips</td><td>2026-09-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubernetes-pause-fips/versions"><code>kubernetes-pause-fips</code></a></td><td>fips</td><td>2026-09-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/victoriatraces/versions"><code>victoriatraces</code></a></td><td>application +fips</td><td>2026-09-25</td></tr>
</tbody>
</table>

## Week of 2026-09-21

{{< changelog-label "Product Announcements" >}}

### Sovereign Artifacts beta for EU data residency

_Launched September 15, 2026._

[Sovereign Artifacts](https://www.chainguard.dev/unchained/announcing-the-sovereign-artifacts-beta) is a data-sovereignty capability for Chainguard Containers and Chainguard Libraries. For enrolled customers, it stores artifact bytes in an EU region, serves them from there, and backfills existing artifacts automatically. Pulls from Europe run about 30 percent faster.

During the beta, authentication and build pipelines continue to run on US infrastructure.

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `mattermost:11.2` | 2026-03-15 | 2026-09-15 |
| `datadog-agent:7.76` | 2026-03-18 | 2026-09-18 |
| `external-secrets-operator:2.1` | 2026-03-20 | 2026-09-20 |
| `harbor:2.12` | 2026-03-20 | 2026-09-20 |
| `harbor-db:2.12` | 2026-03-20 | 2026-09-20 |
| `kuma:2.10` | 2026-03-20 | 2026-09-20 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `openjdk:26` | 2026-09-17 | 2027-03-17 |
| `ceph:19` | 2026-09-19 | 2027-03-19 |

{{< changelog-label "New Images" >}}

Chainguard built 18 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/cursor-agent/versions"><code>cursor-agent</code></a></td><td>application</td><td>2026-09-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/chainguard-desktop-workstation-pc/versions"><code>chainguard-desktop-workstation-pc</code></a></td><td>base</td><td>2026-09-15</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-avocado/versions"><code>commercial-avocado</code></a></td><td>commercial</td><td>2026-09-15</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/rustfs/versions"><code>rustfs</code></a></td><td>application</td><td>2026-09-15</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cloudzero-agent/versions"><code>cloudzero-agent</code></a></td><td>application +fips</td><td>2026-09-16</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/trivy-k8s-wrapper/versions"><code>trivy-k8s-wrapper</code></a></td><td>application +fips</td><td>2026-09-16</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/access-log-exporter/versions"><code>access-log-exporter</code></a></td><td>application +fips</td><td>2026-09-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/datahub-gms/versions"><code>datahub-gms</code></a></td><td>application +fips</td><td>2026-09-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kates-connect/versions"><code>kates-connect</code></a></td><td>application +fips</td><td>2026-09-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubeflow-trainer-controller-manager/versions"><code>kubeflow-trainer-controller-manager</code></a></td><td>application +fips</td><td>2026-09-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/tracee/versions"><code>tracee</code></a></td><td>application +fips</td><td>2026-09-18</td></tr>
</tbody>
</table>

## Week of 2026-09-14

{{< changelog-label "Breaking Changes" >}}

### sonar-scanner-cli default user change

_Effective October 12, 2026._

Chainguard's `sonar-scanner-cli` image changes its default user from `root` (UID 0) to `nonroot` (UID 65532), aligning it with the upstream image and the principle of least privilege. The default working directory `/usr/src` is owned by `65532:0` with mode `0775`, and the scanner's scratch directory moves from `<project>/.scannerwork` to `/tmp/.scannerwork`.

- **Affected:** organizations running `sonar-scanner-cli` as root by default — including derived images that install packages or write to system paths as root, pipelines that read `report-task.txt` from the old `.scannerwork` location, and scans that write output files into the mounted project directory. Deployments that already override the container user, or that mount a project and run the image as-is, are unaffected.
- **Action:** derived images that need root for build steps should add `USER root` before those steps and switch back to `USER 65532` afterward. Pipelines reading `report-task.txt` from the workspace should read it from `/tmp/.scannerwork`, or set `-Dsonar.working.directory=<project>/.scannerwork` and ensure the workspace is writable by the container user. To restore the previous behavior temporarily, run with `--user 0` (Docker), `USER root` (Dockerfile), or `runAsUser: 0` (Kubernetes), or pin to a digest built before the effective date.

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `apache-pulsar:4.1` | 2026-03-08 | 2026-09-08 |
| `gatekeeper:3.20` | 2026-03-09 | 2026-09-09 |
| `telegraf:1.36` | 2026-03-09 | 2026-09-09 |
| `cert-manager:1.18` | 2026-03-10 | 2026-09-10 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `kuma:2.12` | 2026-09-09 | 2027-03-09 |

{{< changelog-label "New Images" >}}

Chainguard built 26 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/clamav-prometheus-exporter/versions"><code>clamav-prometheus-exporter</code></a></td><td>application +fips</td><td>2026-09-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-marketplaceordering/versions"><code>crossplane-azure-marketplaceordering</code></a></td><td>application</td><td>2026-09-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kserve-sklearnserver/versions"><code>kserve-sklearnserver</code></a></td><td>ai</td><td>2026-09-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-spilo-fips/versions"><code>commercial-spilo-fips</code></a></td><td>fips</td><td>2026-09-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/graphql-hive-gateway/versions"><code>graphql-hive-gateway</code></a></td><td>application</td><td>2026-09-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/jupyterhub-k8s-singleuser-sample/versions"><code>jupyterhub-k8s-singleuser-sample</code></a></td><td>application +fips</td><td>2026-09-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/nuxeo-2025/versions"><code>nuxeo-2025</code></a></td><td>application</td><td>2026-09-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/chainguard-server-hypervisor-aws/versions"><code>chainguard-server-hypervisor-aws</code></a></td><td>base</td><td>2026-09-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/mongodb-kubernetes/versions"><code>mongodb-kubernetes</code></a></td><td>application +fips</td><td>2026-09-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/opentelemetry-python-instrumentation-fips/versions"><code>opentelemetry-python-instrumentation-fips</code></a></td><td>fips</td><td>2026-09-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/strimzi-kafka-fips/versions"><code>strimzi-kafka-fips</code></a></td><td>fips</td><td>2026-09-09</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-aws-emrcontainers/versions"><code>crossplane-aws-emrcontainers</code></a></td><td>application +fips</td><td>2026-09-11</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kro/versions"><code>kro</code></a></td><td>application +fips</td><td>2026-09-11</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/pyrra/versions"><code>pyrra</code></a></td><td>application +fips</td><td>2026-09-11</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/starboard-exporter/versions"><code>starboard-exporter</code></a></td><td>application +fips</td><td>2026-09-11</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/krakend/versions"><code>krakend</code></a></td><td>application +fips</td><td>2026-09-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/mongodb-search/versions"><code>mongodb-search</code></a></td><td>application +fips</td><td>2026-09-14</td></tr>
</tbody>
</table>

## Week of 2026-09-07

{{< changelog-label "Product Announcements" >}}

### Chainguard Containers for Go 1.27

_Launched August 31, 2026._

Chainguard now ships Go 1.27 in three images: `go`, `go-fips`, and `go-openssl-fips`. The new `go-openssl-fips` image selects its FIPS-validated cryptographic module at deployment rather than at build time.

Choosing a FIPS module for Go previously meant choosing a toolchain at compile time. Teams compiled against either the host's OpenSSL FIPS provider (`go-msft-fips`) or the Go Cryptographic Module (`go-geomys-fips`), so supporting both required two pipelines producing two artifacts. The new Go FIPS toolchain ships one artifact that picks the validated module after the build, at the point of deployment. A single build cross-compiles from one command, runs wherever you deploy, keeps your validated module and FedRAMP authorization intact, and is ready for CNSA 2.0 — all without recompilation.

Go 1.26 and earlier behave as before and remain supported until end-of-life, so you can migrate on your own schedule.

For more information, refer to [Getting started with the Go Chainguard Container](/chainguard/containers/getting-started/languages-and-runtimes/go/).

### Chainguard Libraries in JFrog

_Launched September 2, 2026._

JFrog Catalog now recognizes Chainguard-built packages, so joint Chainguard and JFrog customers can pull Chainguard Libraries through JFrog without build errors. This is what underpins JFrog's Zero-Touch Remediation: when a scan finds a vulnerable artifact, teams can take the patched Chainguard package in place, without changing developer workflows or forcing a major version upgrade.

- Java support shipped with this announcement; JavaScript and Python are scheduled to follow by the end of September 2026.
- JFrog Xray scanning and Curation policies work as before.
- Nothing changes for Chainguard Libraries customers who don't use JFrog.

For more information, refer to [Chainguard Libraries overview](/chainguard/libraries/introduction/overview/).

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `neo4j:2026.01` | 2026-03-06 | 2026-09-06 |
| `rust:1.93` | 2026-03-06 | 2026-09-06 |

{{< changelog-label "New Images" >}}

Chainguard built 39 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td colspan="3">
<details>
<summary><strong><code>kubeflow-pipelines-*</code></strong> — 10 images</summary>
<table>
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubeflow-pipelines-api-server-fips/versions"><code>kubeflow-pipelines-api-server-fips</code></a></td><td>fips</td><td>2026-08-31</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubeflow-pipelines-cache-deployer-fips/versions"><code>kubeflow-pipelines-cache-deployer-fips</code></a></td><td>fips</td><td>2026-08-31</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubeflow-pipelines-cache-server-fips/versions"><code>kubeflow-pipelines-cache-server-fips</code></a></td><td>fips</td><td>2026-08-31</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubeflow-pipelines-driver-fips/versions"><code>kubeflow-pipelines-driver-fips</code></a></td><td>fips</td><td>2026-08-31</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubeflow-pipelines-frontend-fips/versions"><code>kubeflow-pipelines-frontend-fips</code></a></td><td>fips</td><td>2026-08-31</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubeflow-pipelines-metadata-envoy-fips/versions"><code>kubeflow-pipelines-metadata-envoy-fips</code></a></td><td>fips</td><td>2026-08-31</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubeflow-pipelines-metadata-writer-fips/versions"><code>kubeflow-pipelines-metadata-writer-fips</code></a></td><td>fips</td><td>2026-08-31</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubeflow-pipelines-persistenceagent-fips/versions"><code>kubeflow-pipelines-persistenceagent-fips</code></a></td><td>fips</td><td>2026-08-31</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubeflow-pipelines-scheduledworkflow-fips/versions"><code>kubeflow-pipelines-scheduledworkflow-fips</code></a></td><td>fips</td><td>2026-08-31</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubeflow-pipelines-viewer-crd-controller-fips/versions"><code>kubeflow-pipelines-viewer-crd-controller-fips</code></a></td><td>fips</td><td>2026-08-31</td></tr>
</tbody>
</table>
</details>
</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/dbmate/versions"><code>dbmate</code></a></td><td>application +fips</td><td>2026-08-31</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/go-openssl-fips/versions"><code>go-openssl-fips</code></a></td><td>fips</td><td>2026-09-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/hadolint/versions"><code>hadolint</code></a></td><td>application +fips</td><td>2026-09-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/jruby/versions"><code>jruby</code></a></td><td>base</td><td>2026-09-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kserve-huggingfaceserver/versions"><code>kserve-huggingfaceserver</code></a></td><td>ai +fips</td><td>2026-09-01</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/gubernator/versions"><code>gubernator</code></a></td><td>application +fips</td><td>2026-09-02</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kates-tester/versions"><code>kates-tester</code></a></td><td>application +fips</td><td>2026-09-02</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/fortiotel/versions"><code>fortiotel</code></a></td><td>application +fips</td><td>2026-09-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/packer/versions"><code>packer</code></a></td><td>application +fips</td><td>2026-09-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/security-profiles-operator/versions"><code>security-profiles-operator</code></a></td><td>application</td><td>2026-09-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/aws-lambda-dotnet/versions"><code>aws-lambda-dotnet</code></a></td><td>application +fips</td><td>2026-09-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/mongodb-kubernetes-readinessprobe/versions"><code>mongodb-kubernetes-readinessprobe</code></a></td><td>application +fips</td><td>2026-09-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/opentelemetry-go-instrumentation/versions"><code>opentelemetry-go-instrumentation</code></a></td><td>application +fips</td><td>2026-09-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/prom-label-proxy/versions"><code>prom-label-proxy</code></a></td><td>application +fips</td><td>2026-09-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kserve-sklearnserver-fips/versions"><code>kserve-sklearnserver-fips</code></a></td><td>fips</td><td>2026-09-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/presidio-anonymizer/versions"><code>presidio-anonymizer</code></a></td><td>application +fips</td><td>2026-09-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/redpanda-console-fips/versions"><code>redpanda-console-fips</code></a></td><td>fips</td><td>2026-09-07</td></tr>
</tbody>
</table>

## Week of 2026-08-31

{{< changelog-label "Product Announcements" >}}

### chainctl fixes for standard Windows accounts

_Launched August 26, 2026._

Several `chainctl` workflows now work for standard, non-administrator Windows users:

- Configuring Docker credentials no longer requires symlinks or Developer Mode.
- Self-update replaces the running executable correctly and checks release attestations before installing.
- Library verification checks signatures in-process and cleans up its temporary directories reliably.
- Authentication failures report an error instead of a misleading 0.00% coverage result.

These are targeted fixes. Chainguard's official Windows support tier is unchanged.

### Custom container policies (open beta)

_Launched August 25, 2026._

Organizations enabled for the beta can now write their own container pull policies instead of relying only on Chainguard's system policies. Custom policies are [Rego](https://www.openpolicyagent.org/docs/policy-language) expressions submitted as YAML manifests and managed with `chainctl`, so you can keep them in git and validate them in CI.

- Policies can declare parameters, with values set per binding.
- `chainctl policies custom validate` reports the exact line and column of an error before the policy is stored.
- Evaluation runs in a sandbox with no network or filesystem access.
- A custom policy in `ENFORCE` mode blocks pulls, but cannot loosen a system policy.

For more information, refer to [Writing custom policies](/chainguard/chainguard-repository/container-policies/#writing-custom-policies).

### Build pinning for Chainguard Libraries

_Launched August 24, 2026._

Build pinning is now enabled for all organizations using Chainguard Libraries with upstream fallback, across JavaScript, Python, and Java. The first time your organization pulls a package version, Chainguard records which copy you received — the upstream mirror or the Chainguard rebuild — and keeps resolving that version to the same copy until you choose to move forward. This keeps your lockfiles and checksums valid as Chainguard's library coverage grows.

Organizations that do not use upstream fallback see no change. To review what your organization holds, or to opt out, refer to [`chainctl libraries cache`](/platform/chainctl/chainctl-docs/chainctl_libraries_cache/).

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `rancher:2.9` | 2026-02-26 | 2026-08-26 |
| `rancher-agent:2.9` | 2026-02-26 | 2026-08-26 |
| `rancher-charts:2.9` | 2026-02-26 | 2026-08-26 |
| `rancher-dashboard:2.9` | 2026-02-26 | 2026-08-26 |
| `rancher-kontainer-driver-metadata:2.9` | 2026-02-26 | 2026-08-26 |
| `rancher-system-charts:2.9` | 2026-02-26 | 2026-08-26 |
| `rancher-ui:2.9` | 2026-02-26 | 2026-08-26 |
| `kube-conformance:1.32` | 2026-02-28 | 2026-08-28 |
| `kubernetes:1.32` | 2026-02-28 | 2026-08-28 |
| `nextcloud-server:31` | 2026-02-28 | 2026-08-28 |
| `rke2-runtime:1.32` | 2026-02-28 | 2026-08-28 |
| `teleport:17` | 2026-02-28 | 2026-08-28 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `istio:1.29` | 2026-08-31 | 2027-02-28 |
| `istio-cni:1.29` | 2026-08-31 | 2027-02-28 |
| `istio-envoy:1.29` | 2026-08-31 | 2027-02-28 |
| `istio-operator:1.29` | 2026-08-31 | 2027-02-28 |
| `istio-pilot-agent:1.29` | 2026-08-31 | 2027-02-28 |
| `istio-pilot-discovery:1.29` | 2026-08-31 | 2027-02-28 |
| `teleport:18` | 2026-08-31 | 2027-02-28 |
| `ztunnel:1.29` | 2026-08-31 | 2027-02-28 |

{{< changelog-label "New Images" >}}

Chainguard built 21 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/dynatrace-operator/versions"><code>dynatrace-operator</code></a></td><td>application +fips</td><td>2026-08-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/netshoot/versions"><code>netshoot</code></a></td><td>application +fips</td><td>2026-08-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/strimzi-drain-cleaner/versions"><code>strimzi-drain-cleaner</code></a></td><td>application +fips</td><td>2026-08-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kube-logging-operator-fluentd-drain-watch/versions"><code>kube-logging-operator-fluentd-drain-watch</code></a></td><td>application +fips</td><td>2026-08-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/mlrun-api-fips/versions"><code>mlrun-api-fips</code></a></td><td>fips</td><td>2026-08-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/mlrun-fips/versions"><code>mlrun-fips</code></a></td><td>fips</td><td>2026-08-25</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/redpanda-console/versions"><code>redpanda-console</code></a></td><td>application</td><td>2026-08-26</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/apache-polaris/versions"><code>apache-polaris</code></a></td><td>application +fips</td><td>2026-08-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kserve-pmmlserver/versions"><code>kserve-pmmlserver</code></a></td><td>ai +fips</td><td>2026-08-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kserve-xgbserver/versions"><code>kserve-xgbserver</code></a></td><td>ai +fips</td><td>2026-08-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/nomad/versions"><code>nomad</code></a></td><td>application +fips</td><td>2026-08-28</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/victorialogs-vlagent/versions"><code>victorialogs-vlagent</code></a></td><td>application +fips</td><td>2026-08-28</td></tr>
</tbody>
</table>

## Week of 2026-08-24

{{< changelog-label "Product Announcements" >}}

### SCIM user provisioning (Early Access)

_Launched August 20, 2026._

Chainguard now supports SCIM user provisioning for Okta and Microsoft Entra ID in Early Access. Assigning a user to the provisioning application creates and updates their Chainguard provisioning record through the SCIM `/Users` resource; deactivating or unassigning them blocks the next login or token refresh once the current token expires, within about an hour. Roles stay under Chainguard's control through default roles, manual bindings, and group-based role mapping. SCIM group provisioning is not available, so leave your identity provider's SCIM group push turned off.

For more information, refer to [SCIM user provisioning](/platform/administration/custom-idps/scim-provisioning/).

### Chainguard API v2 is generally available

_Launched August 19, 2026._

Chainguard API v2 is now generally available at `/v2/`, replacing the `v2beta1` designation with a stable contract covering organization and access management, registry metadata, vulnerability and security advisories, event subscriptions, and library artifacts. It standardizes cursor-based pagination, server-side ordering, resource naming, dedicated resource lookups, partial updates, and typed error details, and ships an OpenAPI specification and v2 Go SDK clients. Existing `v2beta1` integrations keep their request and response shapes and need only update the path prefix. API v1 remains supported during the transition.

For more information, refer to [Migrating from API v1 to API v2](/platform/api/api-v2-migration/).

### Self-serve Helm chart provisioning

_Launched August 18, 2026._

Catalog customers can now provision Chainguard Helm charts from the Chainguard Console instead of filing a request ticket. When you select a chart, the Console identifies the required images your organization is missing, adds them in a single request, and starts provisioning the chart asynchronously; the chart appears in your registry once synchronization completes, without EOL tags. Dependency resolution does not detect renamed images.

For more information, refer to [Self-serve Helm charts](/get-started/self-serve/helm-charts/).

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `datadog-agent:7.75` | 2026-02-23 | 2026-08-23 |
| `flux:2.5` | 2026-02-24 | 2026-08-24 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `grafana:12.3` | 2026-08-19 | 2027-02-19 |
| `py3-numpy:2.1` | 2026-08-19 | 2027-02-19 |

{{< changelog-label "New Images" >}}

Chainguard built 27 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td colspan="3">
<details>
<summary><strong><code>airbyte-*</code></strong> — 5 images (with FIPS variants)</summary>
<table>
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/airbyte-bootloader/versions"><code>airbyte-bootloader</code></a></td><td>application +fips</td><td>2026-08-21</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/airbyte-cron/versions"><code>airbyte-cron</code></a></td><td>application +fips</td><td>2026-08-21</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/airbyte-worker/versions"><code>airbyte-worker</code></a></td><td>application +fips</td><td>2026-08-21</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/airbyte-workload-api-server/versions"><code>airbyte-workload-api-server</code></a></td><td>application +fips</td><td>2026-08-21</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/airbyte-workload-launcher/versions"><code>airbyte-workload-launcher</code></a></td><td>application +fips</td><td>2026-08-21</td></tr>
</tbody>
</table>
</details>
</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/percona-server-mongodb-fips/versions"><code>percona-server-mongodb-fips</code></a></td><td>fips</td><td>2026-08-17</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/application-gateway-kubernetes-ingress/versions"><code>application-gateway-kubernetes-ingress</code></a></td><td>application +fips</td><td>2026-08-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/falcosidekick-ui/versions"><code>falcosidekick-ui</code></a></td><td>application +fips</td><td>2026-08-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubernetes-csi-external-health-monitor-fips/versions"><code>kubernetes-csi-external-health-monitor-fips</code></a></td><td>fips</td><td>2026-08-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/mlrun/versions"><code>mlrun</code></a></td><td>application</td><td>2026-08-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/mlrun-api/versions"><code>mlrun-api</code></a></td><td>application</td><td>2026-08-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/spiffe-csi-driver/versions"><code>spiffe-csi-driver</code></a></td><td>application +fips</td><td>2026-08-18</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/apache-activemq-artemis-fips/versions"><code>apache-activemq-artemis-fips</code></a></td><td>fips</td><td>2026-08-19</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/aws-iam-controller/versions"><code>aws-iam-controller</code></a></td><td>application +fips</td><td>2026-08-21</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-nginx-plus-fips/versions"><code>commercial-nginx-plus-fips</code></a></td><td>commercial</td><td>2026-08-21</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kserve-lgbserver/versions"><code>kserve-lgbserver</code></a></td><td>ai +fips</td><td>2026-08-21</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/ranger/versions"><code>ranger</code></a></td><td>application</td><td>2026-08-21</td></tr>
</tbody>
</table>

## Week of 2026-08-17

{{< changelog-label "Product Announcements" >}}

### Clearer npm errors for blocked packages

_Launched August 13, 2026._

When Chainguard Libraries withholds an npm package or version — because of detected malware or greyware, a pending malware scan, or a policy block such as a cooldown — npm now returns a `403` naming the specific reason, for example `MALWARE_DETECTED`, instead of the unexplained `404` it returned before. The other supported package managers (pnpm, yarn, uv, poetry, Maven, and Gradle) still report a blocked version as a generic not-found error, and a `409` when an entire package is blocked for malware.

For more information, refer to [Error messages](/chainguard/libraries/troubleshooting/errors/#package-manager-behavior).

### Guardener GitHub App (beta)

_Launched August 12, 2026._

Guardener, the automated migration tool, now covers GitHub Actions as well as container images. The GitHub App inventories the Actions in use across your organization's repositories, maps them to hardened Chainguard equivalents, and opens pull requests to swap them in, pinned to a specific SHA rather than a mutable tag. It runs in two modes: an upfront pass that surfaces existing Actions usage and opens migration pull requests, and ongoing standardization that watches workflow files and suggests Chainguard equivalents as new upstream Actions appear.

For more information, refer to [Getting started with Guardener](/chainguard/guardener/github/getting-started/).

{{< changelog-label "Breaking Changes" >}}

### Chainguard Libraries build pinning

_Effective August 24, 2026._

Chainguard Repository can serve two copies of the same package version: the upstream copy mirrored from the public registry, and Chainguard's copy rebuilt from source. The two have different checksums, and each request resolves independently, so when Chainguard publishes a rebuild of a version your organization already pulled, the next resolution moves you to the rebuild and its checksum no longer matches your lockfile — surfacing client-side as errors such as `EINTEGRITY` in npm. As of August 24, 2026, build pinning records which copy your organization received the first time it downloads a package version and keeps resolving that version to the same copy until you choose to move forward. Malware and policy blocks apply independently: a version that is later blocked stops being served rather than being replaced with a different copy.

- **Affected:** organizations using Chainguard Libraries with upstream fallback, across JavaScript, Python, and Java. Organizations without upstream fallback see no change.
- **Action:** none required. To keep the current behavior, run `chainctl libraries cache opt-out`. Both `opt-out` and `chainctl libraries cache opt-in` accept `--ecosystem`, and pinning state is tracked per organization and ecosystem. To see which copy each held version came from, run `chainctl libraries cache list`.

For more information, refer to [`chainctl libraries cache`](/platform/chainctl/chainctl-docs/chainctl_libraries_cache/).

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `fluent-bit:4.1` | 2026-02-11 | 2026-08-11 |
| `go:1.24` | 2026-02-11 | 2026-08-11 |
| `go-fips:1.24` | 2026-02-11 | 2026-08-11 |
| `go-msft:1.24` | 2026-02-11 | 2026-08-11 |
| `go-openssl:1.24` | 2026-02-11 | 2026-08-11 |
| `go-slim:1.24` | 2026-02-11 | 2026-08-11 |
| `kubernetes-csi-node-driver-registrar:2.15` | 2026-02-12 | 2026-08-12 |
| `mariadb:12.1` | 2026-02-13 | 2026-08-13 |
| `prometheus:3.9` | 2026-02-17 | 2026-08-17 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `mattermost:10.11` | 2026-08-15 | 2027-02-15 |

{{< changelog-label "New Images" >}}

Chainguard built 17 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/azurite/versions"><code>azurite</code></a></td><td>application</td><td>2026-08-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/k0s-cni-node/versions"><code>k0s-cni-node</code></a></td><td>application +fips</td><td>2026-08-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/peerdb-ui/versions"><code>peerdb-ui</code></a></td><td>application +fips</td><td>2026-08-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/scc/versions"><code>scc</code></a></td><td>application +fips</td><td>2026-08-10</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/zitadel-login/versions"><code>zitadel-login</code></a></td><td>application</td><td>2026-08-11</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/aws-lambda-nodejs/versions"><code>aws-lambda-nodejs</code></a></td><td>application +fips</td><td>2026-08-12</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/localstack/versions"><code>localstack</code></a></td><td>application</td><td>2026-08-12</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kserve-router-fips/versions"><code>kserve-router-fips</code></a></td><td>fips</td><td>2026-08-13</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/jdk-openssl-fips/versions"><code>jdk-openssl-fips</code></a></td><td>fips</td><td>2026-08-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/jre-openssl-fips/versions"><code>jre-openssl-fips</code></a></td><td>fips</td><td>2026-08-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kube-router/versions"><code>kube-router</code></a></td><td>application +fips</td><td>2026-08-14</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/commercial-nginx-ingress-plus/versions"><code>commercial-nginx-ingress-plus</code></a></td><td>commercial</td><td>2026-08-17</td></tr>
</tbody>
</table>

## Week of 2026-08-10

{{< changelog-label "Product Announcements" >}}

### Chainguard Libraries available through AWS Security Hub Extended

_Launched August 4, 2026._

AWS added a Supply Chain category to Security Hub Extended and named Chainguard one of its inaugural partners. You can now subscribe to Chainguard Libraries from the Security Hub console and pay through your existing AWS account. Libraries findings arrive normalized to the Open Cybersecurity Schema Framework (OCSF), so they appear alongside your AWS and other partner findings, and AWS Enterprise Support customers receive Level 1 support from AWS.

For more information about the catalog, refer to the [Chainguard Libraries overview](/chainguard/libraries/introduction/overview/).

### Malware avoidance in the Console (beta)

_Launched August 4, 2026._

The Console now shows which malicious and suspicious packages Chainguard Libraries blocked before they reached your environment. A weekly chart tracks the malware and greyware stopped across the Python and JavaScript ecosystems, and a search tool reports why any given package was flagged unsafe. Find it under the **Malware** tab in the Libraries section of the Console sidebar; it is enabled by default for every organization entitled to Libraries.

For more information, refer to [View malware information](/chainguard/libraries/introduction/browse/#view-malware-information).

### PKCE support for custom identity providers

_Launched August 3, 2026._

Chainguard now supports Proof Key for Code Exchange (PKCE) on the OAuth token exchange with custom OIDC identity providers, in line with OAuth 2.1. Administrators can enable it with `chainctl` or the Chainguard API, either alongside an existing client secret or as a secret-free public client.

For more information, including setup steps, refer to [Enable PKCE for OAuth Token Exchange](/platform/administration/custom-idps/enabling-pkce/).

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `grafana:12.0` | 2026-02-05 | 2026-08-05 |
| `external-secrets-operator:1.3` | 2026-02-06 | 2026-08-06 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `net-kourier:1.21` | 2026-08-04 | 2027-02-04 |
| `tekton-pipelines:1.3` | 2026-08-04 | 2027-02-04 |
| `ruby3.2-rails:7.2` | 2026-08-09 | 2027-02-09 |
| `ruby3.3-rails:7.2` | 2026-08-09 | 2027-02-09 |
| `ruby3.4-rails:7.2` | 2026-08-09 | 2027-02-09 |
| `ruby4.0-rails:7.2` | 2026-08-09 | 2027-02-09 |

{{< changelog-label "New Images" >}}

Chainguard built 23 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/prometheus-stackdriver-exporter/versions"><code>prometheus-stackdriver-exporter</code></a></td><td>application +fips</td><td>2026-08-03</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-keyvault/versions"><code>crossplane-azure-keyvault</code></a></td><td>application</td><td>2026-08-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-kusto/versions"><code>crossplane-azure-kusto</code></a></td><td>application</td><td>2026-08-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/influxdb-fips/versions"><code>influxdb-fips</code></a></td><td>fips</td><td>2026-08-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/moodle-iamguarded/versions"><code>moodle-iamguarded</code></a></td><td>application</td><td>2026-08-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/pypiserver-fips/versions"><code>pypiserver-fips</code></a></td><td>fips</td><td>2026-08-04</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kubevirt-cdi-cloner/versions"><code>kubevirt-cdi-cloner</code></a></td><td>application +fips</td><td>2026-08-05</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/yopass/versions"><code>yopass</code></a></td><td>application</td><td>2026-08-05</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/acm-controller/versions"><code>acm-controller</code></a></td><td>application +fips</td><td>2026-08-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/gremlin-server/versions"><code>gremlin-server</code></a></td><td>application</td><td>2026-08-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/rollouts-plugin-trafficrouter-gatewayapi/versions"><code>rollouts-plugin-trafficrouter-gatewayapi</code></a></td><td>application +fips</td><td>2026-08-06</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/claude/versions"><code>claude</code></a></td><td>application</td><td>2026-08-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/codex/versions"><code>codex</code></a></td><td>application</td><td>2026-08-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/cruise-control/versions"><code>cruise-control</code></a></td><td>application +fips</td><td>2026-08-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/dotstatsuite-supercore/versions"><code>dotstatsuite-supercore</code></a></td><td>application</td><td>2026-08-07</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/opencode/versions"><code>opencode</code></a></td><td>application</td><td>2026-08-08</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/zalando-pgbouncer/versions"><code>zalando-pgbouncer</code></a></td><td>application +fips</td><td>2026-08-10</td></tr>
</tbody>
</table>

## Week of 2026-08-03

{{< changelog-label "Breaking Changes" >}}

### ingress-nginx-controller entrypoint, command, and default user changes

_Effective July 15, 2026._

Chainguard aligned the entrypoint and command behavior of all supported `ingress-nginx-controller` images with the upstream image, correcting a startup configuration defect present since the image was first published in 2024. Non-`iamguarded` variants also changed their default runtime user from `root` (UID 0) to `www-data` (UID 101).

- **Affected:** all supported `ingress-nginx-controller` images, including FIPS and `-iamguarded` variants.
- **Action:** review any configuration that overrides `command`, `args`, `entrypoint`, or `runAsUser`, or that depends on admission policies or file ownership assumptions. Deployments using the upstream Helm chart defaults need no changes.

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `rabbitmq:4.1` | 2026-01-30 | 2026-07-30 |
| `tekton-pipelines:0.68` | 2026-01-30 | 2026-07-30 |
| `keda:2.17` | 2026-02-02 | 2026-08-02 |
| `kyverno:1.14` | 2026-02-02 | 2026-08-02 |
| `cilium:1.16` | 2026-02-03 | 2026-08-03 |
| `neo4j:2025.12` | 2026-02-03 | 2026-08-03 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `eks-distro:1.33` | 2026-07-29 | 2027-07-29 |
| `mongo:8.2` | 2026-07-31 | 2027-01-31 |
| `prometheus:3.5` | 2026-07-31 | 2027-01-31 |
| `cockroach:26.1` | 2026-08-02 | 2027-02-02 |
| `cockroach-openssl:26.1` | 2026-08-02 | 2027-02-02 |

{{< changelog-label "New Images" >}}

Chainguard built 18 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/atlas/versions"><code>atlas</code></a></td><td>application +fips</td><td>2026-07-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/azure-metrics-exporter/versions"><code>azure-metrics-exporter</code></a></td><td>application +fips</td><td>2026-07-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-solutions/versions"><code>crossplane-azure-solutions</code></a></td><td>application</td><td>2026-07-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-streamanalytics/versions"><code>crossplane-azure-streamanalytics</code></a></td><td>application</td><td>2026-07-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-web/versions"><code>crossplane-azure-web</code></a></td><td>application</td><td>2026-07-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/dns-controller-manager/versions"><code>dns-controller-manager</code></a></td><td>application +fips</td><td>2026-07-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/instrumentisto-haraka/versions"><code>instrumentisto-haraka</code></a></td><td>application +fips</td><td>2026-07-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/openstack-kolla-toolbox/versions"><code>openstack-kolla-toolbox</code></a></td><td>application +fips</td><td>2026-07-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/sftpgo/versions"><code>sftpgo</code></a></td><td>application</td><td>2026-07-29</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/flink-kubernetes-operator-fips/versions"><code>flink-kubernetes-operator-fips</code></a></td><td>fips</td><td>2026-07-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/traccar/versions"><code>traccar</code></a></td><td>application +fips</td><td>2026-07-30</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/metacontroller-fips/versions"><code>metacontroller-fips</code></a></td><td>fips</td><td>2026-07-31</td></tr>
</tbody>
</table>

## Week of 2026-07-28

{{< changelog-label "Product Announcements" >}}

### SUSE NeuVector now natively supports Chainguard Containers

_Launched July 24, 2026._

SUSE's NeuVector vulnerability scanner now natively supports Chainguard Containers and ingests Chainguard's OSV advisory feed, which includes recent data-quality improvements. Scans of Chainguard images suppress false positives and report more accurate results.

### Group-based role mapping is now generally available

_Launched July 22, 2026._

Administrators can map identity provider groups — Okta or Microsoft Entra ID, for example — directly to Chainguard roles, instead of assigning roles one user at a time. Anyone who authenticates with a mapped group in their token receives that role for the session.

For more information, including setup steps, refer to [Grant Chainguard roles from identity provider groups](/platform/administration/custom-idps/grant-roles-from-groups/).

{{< changelog-label "EOL" >}}

Chainguard offers [a grace period](/chainguard/containers/concepts/lifecycle-and-eol/eol-grace-period/) for eligible end-of-life images: up to six months of continued rebuilds and security updates while you complete your upgrade.

### Images whose grace period has ended

The following container images reached the end of their grace period and no longer receive updates or CVE remediations. Your organization keeps access to each image's last successful build:

| Image | End-of-life | Grace period ended |
| --- | --- | --- |
| `knative-eventing:1.19` | 2026-01-28 | 2026-07-28 |
| `knative-serving:1.19` | 2026-01-28 | 2026-07-28 |
| `net-kourier:1.19` | 2026-01-28 | 2026-07-28 |

### Images that have reached end-of-life

The following container images reached end-of-life and entered their grace period:

| Image | End-of-life | Grace period ends |
| --- | --- | --- |
| `dnsdist:1.9` | 2026-07-21 | 2027-01-21 |
| `longhorn-backing-image-manager:1.8` | 2026-07-22 | 2027-01-22 |
| `longhorn-instance-manager:1.8` | 2026-07-22 | 2027-01-22 |
| `envoy:1.35` | 2026-07-23 | 2027-01-23 |

{{< changelog-label "New Images" >}}

Chainguard built 15 new container images this week, including both standard and FIPS variants.

<table class="cl-images">
<thead><tr><th>Image</th><th>Tier</th><th>Added</th></tr></thead>
<tbody>
<tr><td><a href="https://images.chainguard.dev/directory/image/coder/versions"><code>coder</code></a></td><td>application +fips</td><td>2026-07-22</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/flink-kubernetes-operator/versions"><code>flink-kubernetes-operator</code></a></td><td>application</td><td>2026-07-22</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/pghero/versions"><code>pghero</code></a></td><td>application +fips</td><td>2026-07-22</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/kargo/versions"><code>kargo</code></a></td><td>application</td><td>2026-07-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/nuclio-controller/versions"><code>nuclio-controller</code></a></td><td>application +fips</td><td>2026-07-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/phpmyadmin/versions"><code>phpmyadmin</code></a></td><td>application +fips</td><td>2026-07-23</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/apache-exporter-iamguarded/versions"><code>apache-exporter-iamguarded</code></a></td><td>application</td><td>2026-07-24</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/glab/versions"><code>glab</code></a></td><td>application +fips</td><td>2026-07-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/metabase/versions"><code>metabase</code></a></td><td>application</td><td>2026-07-27</td></tr>
<tr><td><a href="https://images.chainguard.dev/directory/image/crossplane-azure-relay/versions"><code>crossplane-azure-relay</code></a></td><td>application</td><td>2026-07-28</td></tr>
</tbody>
</table>
