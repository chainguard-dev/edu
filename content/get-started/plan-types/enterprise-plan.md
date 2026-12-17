---
title: "Chainguard Enterprise plan"
date: 2026-12-11T15:48:56+00:00
lastmod: 2026-12-11T19:21:42+00:00
linktitle: "Enterprise plan"
description: "Learn what the Chainguard Enterprise plan includes and how its two licensing options for Chainguard Containers, Catalog and Per-Image, differ"
type: "article"
draft: false
weight: 20
toc: true
tags: ["Reference"]
---

Chainguard Enterprise is the plan for organizations that need higher usage limits and more customization than the self-serve Starter and Team plans provide. Enterprise plans are set by contract and offer two licensing options for Chainguard Containers: Catalog and Per-Image. To discuss an Enterprise plan, [contact Chainguard](https://www.chainguard.dev/contact). For prices, refer to the [Chainguard pricing page](https://www.chainguard.dev/pricing).

Chainguard has three plans:

* **Chainguard Starter** is free.
* **Chainguard Team** is a paid plan you sign up for and pay for by card.
* **Chainguard Enterprise** is set by contract.

For what Starter and Team include, refer to [Chainguard self-serve plans](/get-started/plan-types/self-serve-plans/).

## What Enterprise includes

An Enterprise plan includes everything in Chainguard Team, with usage limits set by your contract, plus the following:

* **Chainguard Containers:** [FIPS images](/platform/fips/fips-images/), [Custom Assembly](/chainguard/containers/custom-assembly/overview/), and Chainguard Commercial Builds, which are hardened versions of licensed third-party images, such as those from GitLab, Elastic, and F5 NGINX.
* **Chainguard OS Packages:** every package, including FIPS-validated packages. Refer to [Chainguard OS Packages](/chainguard/chainguard-os/chainguard-os-packages/).
* **Chainguard Libraries:** unlimited CVE-remediated versions, and a cooldown period you can configure beyond Team's range of 0 to 7 days.
* **Chainguard Actions:** hardening of additional actions within one business day of your request.
* **Chainguard Harness:** analysis of first-party and third-party code, with recommended fixes, reproducible vulnerability reports, and managed upstream disclosure.
* **Repository mirroring:** you can mirror Chainguard artifacts into JFrog Artifactory, Sonatype Nexus Repository, and other repository managers. The self-serve plans don't allow this.
* **Identity and governance:** single sign-on through [a custom identity provider](/platform/administration/custom-idps/custom-idps/), user provisioning with [SCIM](/platform/administration/custom-idps/scim-provisioning/scim-overview/), and audit logs.
* **Support:** contractual SLAs, including the [CVE remediation SLA](https://www.chainguard.dev/legal/cve-policy), and enterprise support.

## Licensing options for Chainguard Containers

An Enterprise plan licenses Chainguard Containers in one of two ways. Catalog licensing covers the whole catalog, and Per-Image licensing covers a set of images you name.

| | Catalog | Per-Image |
| --- | --- | --- |
| What you can use | Every non-FIPS image in the catalog: base, application, and AI images. A subscription can include FIPS images, depending on its tier. | The images your contract names. |
| How pricing is set | By a band of the maximum number of developers who work on your containerized software | Per image, by image type: application, base, FIPS, or AI |
| How images reach your organization | You add any catalog image yourself, in the Chainguard Console or with `chainctl` | Your administrators request an image, and it's added to your organization once approved |

### Catalog licensing

With Catalog licensing, your subscription sets a maximum number of developers, not a number of images. Your order form defines who counts as a developer. Chainguard doesn't meter image pulls, clusters, or environments.

Because the subscription already covers the whole catalog, you add images to your organization without a new purchase. To add images and to learn the roles that adding them requires, refer to [Chainguard container catalog pricing](/chainguard/containers/reference/pricing/).

### Per-Image licensing

With Per-Image licensing, your organization's entitlement lists the images you've licensed. You can browse every image in the [Chainguard Containers Directory](https://images.chainguard.dev), but only your licensed images are permitted for builds, deployments, and production workloads. To add an image, ask your administrators to start a request. For the roles that manage the entitlement, refer to [Built-in roles and capabilities reference](/platform/administration/iam-organizations/roles-role-bindings/capabilities-reference/).

## Move to Enterprise from a self-serve plan

To move a Starter or Team organization to an Enterprise plan, [contact Chainguard](https://www.chainguard.dev/contact). Moving to Enterprise means leaving the self-serve plans, so the free Starter images aren't added on top of your Enterprise subscription. Chainguard works with you to map the images you chose on Starter or Team into your Enterprise plan. For more, refer to [What happens if I decide to upgrade to a paid plan?](/chainguard/containers/reference/starter/#what-happens-if-i-decide-to-upgrade-to-a-paid-plan)
