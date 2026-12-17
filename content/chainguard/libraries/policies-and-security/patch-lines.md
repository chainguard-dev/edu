---
title: "Patch lines for Chainguard Libraries"
linktitle: "Patch lines"
description: "Learn which library versions receive Chainguard CVE remediations, how Chainguard selects them, and how to move to one."
type: "article"
date: 2026-12-17T00:00:00+00:00
lastmod: 2026-12-17T00:00:00+00:00
draft: false
tags: ["Chainguard Libraries", "CVE"]
menu:
  docs:
    parent: "policies-and-security"
weight: 35
toc: true
---

A *patch line version*, or *patch line*, is a specific version of a library
that Chainguard has selected to receive current and future
[CVE remediations](/chainguard/libraries/policies-and-security/cve-remediation/).
Chainguard backports fixes for critical and high vulnerabilities to a library's
patch lines, rather than to whichever versions customers request.

Because Chainguard lands each fix for a library on the same versions, fixes
accumulate on each patch line. You can plan an upgrade to one version instead
of stitching fixes together across several.

A patch line isn't guaranteed to be fully remediated. It can have open
vulnerabilities that Chainguard hasn't fixed yet, and some fixes might not be
possible on a given version. To check which CVEs are remediated in a version,
use the [public VEX feed](/chainguard/libraries/policies-and-security/cve-remediation/#vex)
or the Chainguard Console.

Patch lines apply to Chainguard Libraries for Java, Python, and JavaScript.

## How Chainguard selects patch lines

Chainguard selects about two to three patch lines for each library it
remediates. Patch lines are typically the latest version of a library, major
upgrade points where moving to a newer version would introduce breaking
changes, and versions with high usage based on pull counts. For libraries that
follow [semantic versioning](https://semver.org/), Chainguard selects one
specific version in each of the last two major release lines.

Chainguard prioritizes which libraries to remediate based on the libraries
customers use, including what they pull from
[Chainguard Repository](/chainguard/chainguard-repository/). Chainguard no
longer selects versions based on individual requests.

Not every library has patch lines yet. Chainguard adds patch lines to more
libraries over time. A library without patch lines can still have remediated
versions from earlier fixes, but those versions don't receive new fixes. If a
library you use doesn't have patch lines, contact your account team.

A patch line identifies where fixes land, not when. Chainguard doesn't commit
to a timeline for remediating a vulnerability on a patch line.

## When a patch line changes

When a new version of a library is released, Chainguard can add it as a patch
line and stop adding fixes to an existing one. A new patch line doesn't receive
fixes immediately, and Chainguard doesn't commit to a timeline for remediating
it.

When a version stops being a patch line:

* The version stops receiving new fixes.
* The fixes already published for the version remain available.

Only current patch lines receive ongoing fixes. If you use a version that was
previously a patch line, or a remediated version that Chainguard published
before it adopted patch lines, you keep the fixes already published for that
version, but new vulnerabilities in it won't be fixed.

## Patch lines and remediated versions

Chainguard publishes fixes for a patch line as remediated versions, using the
ecosystem-specific suffixes described in
[Remediated version naming](/chainguard/libraries/policies-and-security/cve-remediation/#remediated-version-naming).

Your package manager, and `chainctl libraries remediate` for JavaScript, select
a remediated build only when one exists for the exact version you use. They
don't move you to a different version. For example, if a Python library's patch
line is `2.9.7`:

* A project that uses `2.9.7` can resolve to a remediated build such as
  `2.9.7+cgr.1`.
* A project that uses `2.4.0` doesn't receive the fixes published for `2.9.7`.
  To receive them, update the project's dependency to `2.9.7`.

## Athena members and other Chainguard Libraries customers

Patch lines apply to all Chainguard Libraries customers. What each customer
receives on them depends on whether their organization is a member of the
[Athena](https://www.chainguard.dev/athena) coalition:

* **Athena members** receive fixes for vulnerabilities before public
  disclosure, in addition to CVE remediations, on each patch line.
* **Other Chainguard Libraries customers** receive CVE remediations on each
  patch line. After Chainguard publicly discloses a vulnerability that it fixed
  for Athena members, other customers receive that fix on the patch lines too.

## Move to a patch line

If you use a version that isn't a patch line, update your dependency to the
closest patch line that's newer than the version you use.

Moving to a patch line can still introduce breaking changes. Chainguard weighs
how hard a version is to upgrade from when it selects patch lines, so moving to
a patch line is usually less work than upgrading to the latest version, but
Chainguard can't guarantee that it avoids breaking changes. Test the new
version before you deploy it.

After you update the dependency, select the remediated version for your
ecosystem as described in
[CVE remediation for Chainguard Libraries](/chainguard/libraries/policies-and-security/cve-remediation/#remediation-and-transitive-dependencies).

If you can't move from a version to any of a library's patch lines, contact
your account team.
