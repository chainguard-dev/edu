---
title: "Error messages"
linktitle: "Error messages"
description: "Understand the errors Chainguard Libraries returns when a package or version is blocked or an identity can't authenticate, and how they appear across language ecosystems and package managers."
type: "article"
date: 2026-08-11T00:00:00+00:00
lastmod: 2026-12-07T21:36:13+00:00
draft: false
images: []
weight: 20
tags: ["Libraries", "Product"]
aliases:
  - /chainguard/libraries/errors/
---

Chainguard Libraries applies security controls to every package it serves through the
Chainguard Repository: malware and greyware scanning, and configurable policies such as a
cooldown period. When one of these controls blocks a package or version, Chainguard
withholds it and the install fails.

Chainguard also surfaces errors for other reasons, such as a missing entitlement or
invalid authentication.

**Note**: If your build tool or repository manager pulls from a public registry as a
fallback, it may fetch a blocked package and bypass Chainguard's controls. Chainguard
recommends pulling all open source packages through the
[Chainguard Repository](/chainguard/libraries/introduction/overview/#upstream-fallback-and-controls) only.

## Why a package or version is blocked

Chainguard blocks a package or version for one of the following reasons:

* **Malware or greyware detected**: The package or version is on Chainguard's malware and greyware block list, either from a public advisory (MAL ID) or from Chainguard's own source code scanning.
* **Malware scan pending**: A newly published version has not completed malware scanning yet.
* **Policy block**: The version is blocked by a policy configured by your organization, such as a cooldown policy.

To resolve a blocked package, choose a version that is not blocked, wait for a pending scan
or cooldown period to pass, or configure an
[override](/chainguard/chainguard-repository/library-policies/) to allow an exception for a
specific package or version.

## Package manager behavior

How a blocked package appears during development will depend on the package manager and language ecosystem:

* **`npm`** surfaces the block reason directly, reporting a blocked version as a `403` whose message names the reason. A cooldown policy returns `POLICY_COOLDOWN` (for example, `Chainguard Libraries withholds [[COUNT]] version(s) of [[PACKAGE]] ... (POLICY_COOLDOWN)`), and detected malware returns `MALWARE_DETECTED`. These messages are readable by both developers and automated tooling.
* **Other package managers** (such as `pnpm`, `yarn`, `pip`, `uv`, `poetry`, `Maven`, and `Gradle`) typically report a blocked version as a `not found` or `no matching version found` error. When an entire package (all of its versions) is blocked for malware, a `409` error surfaces across most package managers.

## Withheld versions in package metadata

A withheld version is absent from the package's aggregated metadata, not only from a direct install. It does not appear in version listings, and its publish time is absent. You see the block reason only when you request the exact version.

For example, when a cooldown policy holds back an npm version, `npm view [[PACKAGE]] versions` omits that version, and the version's publish time is reported as `null`. Requesting the exact version with `npm view [[PACKAGE]]@[[VERSION]]` returns a `403` with the reason (`POLICY_COOLDOWN`).

Automated tooling that reads version metadata — for example, an agent checking whether an advisory's "fixed in" version is available — can misread a withheld version as nonexistent and conclude that no fix exists. When an expected fix version appears to be missing, request that exact version to confirm whether it is withheld rather than absent upstream.

## Other errors

The following errors indicate problems with authentication, entitlements, or a nonexistent package.

| Error | Meaning | Next steps |
| -- | -- | -- |
| Not authenticated (`401`) | Your pull token is missing or expired. | Reconfigure access. See [Access Chainguard Libraries](/chainguard/libraries/introduction/access/). |
| Missing entitlement (`403`) | Your organization is not entitled to the specific ecosystem. | Confirm your [entitlements](/chainguard/libraries/introduction/access/#manage-library-entitlements), or contact your Chainguard account team to add the ecosystem. |
| Package does not exist (`404`) | The requested package or version does not exist. | Confirm that the package name and version exist on the public upstream registry. |

## Identity and token errors

`chainctl` returns the following errors when it can't exchange a CI/CD
platform's OIDC token for a Chainguard token, or when the identity lacks a role.
In a GitHub Actions workflow, they appear in the output of the step that runs
`setup-chainctl` or `chainctl`. The exact text varies with the identity, the
subject, and the organization involved.

| Error contains | Meaning | Next steps |
| -- | -- | -- |
| `unable to exchange tokens: ... token has invalid subject: [[SUBJECT]]` | The subject of the workflow's OIDC token doesn't match the subject or subject pattern of the [assumable identity](/platform/administration/assumable-ids/assumable-ids/). For example, a `pull_request` workflow presents a subject ending in `:pull_request`, which doesn't match an identity created for `:ref:refs/heads/main`. | Compare the subject in the error with the identity's subject. Update the identity's subject pattern to match every repository, branch, and event that needs access. See [Create an assumable identity for a GitHub Actions workflow](/platform/administration/assumable-ids/identity-examples/github-identity/). |
| `unable to exchange tokens: ... verifying token: oidc: token is expired` | The OIDC token expired before `chainctl` exchanged it. | Request a new OIDC token by rerunning the authentication step in the same job, shortly before the step that downloads packages. |
| `caller does not have the required capabilities at "[[SCOPE]]", missing: [[CAPABILITY]]` | The identity has no role that grants the capability, at the organization or folder that the error names. | Bind the role for the ecosystem at that organization. For example, `missing: libraries.go.list` means the identity needs the `libraries.go.pull` role. See [Roles for Chainguard Libraries](/chainguard/libraries/introduction/access/#roles). |
| `no role found for "[[ROLE]]"` | The role name in the command doesn't exist. | Check the role name against [Roles for Chainguard Libraries](/chainguard/libraries/introduction/access/#roles). |

## Learn more

* [View blocked malware in the Console](/chainguard/libraries/introduction/browse/#view-malware-information)
* [Library policies, overrides, and cooldown](/chainguard/chainguard-repository/library-policies/)
* [Access Chainguard Libraries](/chainguard/libraries/introduction/access/)
* [Manage build pinning](/chainguard/libraries/policies-and-security/build-pinning/)
