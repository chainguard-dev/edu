---
title: "Chainguard Libraries overview"
linktitle: "Libraries overview"
description: "Learn about Chainguard Libraries, providing enhanced security for
    Java, JavaScript, Python, Go, and .NET dependencies through automated
    patching and comprehensive supply chain protection."
type: "article"
date: 2025-03-25T08:04:00+00:00
lastmod: 2026-12-15T19:45:12+00:00
draft: false
tags: ["Chainguard Libraries", "Overview"]
menu:
  docs:
    parent: "introduction"
weight: 10
toc: true
aliases:
  - /chainguard/libraries/overview/
---

[Chainguard Libraries](https://www.chainguard.dev/libraries) is a secure catalog
of language dependencies that replaces your team’s reliance on
[npm](https://www.npmjs.com/), [PyPI](https://pypi.org/), [Maven
Central](https://central.sonatype.com/), the [Go module
proxy](https://proxy.golang.org/), and the [NuGet
Gallery](https://www.nuget.org/). Every package pulled by your team or AI agents
passes through multiple layers of defense, such as malicious behavior scanning
and cooldowns, that help prevent malware from entering your environment. For
Java, JavaScript, and Python, Chainguard also builds libraries from verified
upstream source.

As frontier coding models advance, attackers are creating more sophisticated
social engineering campaigns and malware injections to exfiltrate enterprise
secrets. Chainguard Libraries prevents malware instead of making developers
pause work, triage incidents, and respond after compromise.

## Background

Open source libraries distributed through public repositories face several
security challenges: maintainers may not promptly address vulnerabilities,
binary artifacts can be compromised, and the sheer volume of transitive
dependencies makes manual security management impractical. While these
repositories enable rapid development, they also introduce supply chain risks
that traditional security approaches struggle to address.

While convenient, these services remove the direct link from your application to
the source code of a specific project, and create a potential risk for quality
issues with the artifacts, man-in-the-middle attacks, removal or override of
libraries with vulnerable or malicious versions, and other issues. The
[Supply-chain Levels for Software Artifacts (SLSA)](https://slsa.dev/)
specification describes these risks and how to protect your software against
them.

Although this is a common way of accessing open source binaries, it requires you
to put tremendous trust into the following aspects for the dozen or even
hundreds of open source libraries you typically use for each application:

* Maintainers and especially release managers of the projects
* Local workstation or CI setup used for the release build
* Release process mechanisms to create the binaries
* Transport of the binaries from the build system to the public repositories
* Management of access to the repositories
* Monitoring of repositories for attacks as well as harmful or malicious
  binaries
* Traffic to public repositories and attacks on the transport to your
  infrastructure

There are no real guarantees as to the actual provenance of the software code.
Repositories also vary greatly in quality and there is no guarantee that the
upstream source of a project is available in a repository. In addition, these
repositories also hold non-open source binaries of libraries.

All these factors create uncertainty. Using these public repositories can feel
as opaque as picking up a USB drive off of the sidewalk and plugging it into
your laptop.

## Introduction

Chainguard Libraries rebuilds supported language dependencies from verified
upstream source in the Chainguard Factory and distributes the resulting
artifacts through Chainguard’s secure repositories. The Chainguard Factory is
Chainguard’s dedicated build infrastructure for producing software from source
in a hardened, SLSA-certified environment, with verifiable provenance and other
metadata for customers.

Chainguard Libraries can also serve eligible upstream packages through the
[Chainguard Repository](/chainguard/chainguard-repository/overview/), where
security controls such as malicious behavior scanning and cooldowns help prevent
unsafe packages from reaching your environment.

Chainguard Libraries and the use of the Chainguard Factory reduce software
supply chain risk by combining trusted source rebuilds with security controls
for upstream packages:

* Chainguard-built libraries are rebuilt from verified upstream source in the
  Chainguard Factory and distributed with verifiable provenance and SBOMs. For
  CVE-remediated libraries, the fix is applied to the artifact itself and
  accompanied by this metadata, giving auditors evidence they can verify
  directly rather than requiring them to correlate a separate patch file with a
  dashboard. See the [vulnerability scanning
  documentation](/chainguard/libraries/policies-and-security/scanners/) for scanner support details.
* When a requested package is not yet available as a Chainguard build, the
  Chainguard Repository can serve eligible upstream packages through configured
  fallback policies, subject to malicious behavior scanning and cooldowns before
  they are served.
* If there is no open source code available, no binaries are made available by
  Chainguard. This eliminates any license-related risks from commercial
  libraries. The policy and process to have no binaries without source also
  removes the danger from malicious artifacts, since these artifacts do not
  provide source code in public code repositories.

Chainguard Libraries is available for the following library ecosystems:

* Java and the larger Java Virtual Machine (JVM) ecosystem with
  [Chainguard Libraries for Java](/chainguard/libraries/java/overview/)
* JavaScript and the larger ecosystem around JavaScript, TypeScript, npm, React,
  and others with
  [Chainguard Libraries for JavaScript](/chainguard/libraries/javascript/overview/)
* Python and the larger ecosystem with
  [Chainguard Libraries for Python](/chainguard/libraries/python/overview/)
* Go modules with
  [Chainguard Libraries for Go](/chainguard/libraries/go/overview/) (beta)
* .NET and NuGet packages with
  [Chainguard Libraries for .NET](/chainguard/libraries/dotnet/overview/) (beta)

To move an existing project over, follow the migration guide for
[Java](/chainguard/libraries/java/migration/),
[JavaScript](/chainguard/libraries/javascript/migration/),
[Python](/chainguard/libraries/python/migration/),
[Go](/chainguard/libraries/go/migration/), or
[.NET](/chainguard/libraries/dotnet/migration/).

## CVE remediation

{{% blurb/athena %}}

## Chainguard criteria for building a library

Chainguard Libraries includes thousands of Java, JavaScript, and Python libraries, and coverage is continuously growing as we add more packages and versions over time. Chainguard aims to build libraries that are relevant to our customers and that support broader software supply chain security goals. However, it is not always feasible or safe to rebuild and redistribute every package from public registries such as Maven Central, npm, or PyPI.

### Licensing and source availability

Chainguard Libraries provides a trusted source for Java, JavaScript, Python, Go, and .NET dependencies. Our goal is to prevent malware exposure and reduce the security work developers must do after packages enter their environments.

For a library to be built and distributed by Chainguard:

* Source code must be available and verifiable
    * The project’s source must be available in a source code manager (such as GitHub or GitLab). Packages that do not provide a valid or verifiable source URL cannot be rebuilt in the Chainguard Factory and are out of scope.
* Licensing must allow rebuild and redistribution
    * The project must be licensed in a way that allows Chainguard to rebuild and redistribute it to customers.

### Library version support

Chainguard builds libraries using supported language toolchains in our hardened build environment. We do not aim to replicate all historical runtime environments exactly, but we do attempt to preserve runtime compatibility where it is safe to do so. For older or EOL projects, our ability to build and remediate issues is constrained by runtime compatibility and by upstream maintenance practices.

Our current minimum supported toolchains are:

* **Python**: Python 3.10 and higher.
* **Java**: Java 8 and higher.
* **JavaScript**: Any supported, non-EOL version of Node.js.
* **Go**: Same as the upstream module.
* **.NET**: Same as the upstream package.

We will attempt to rebuild any libraries that meet the [licensing and source availability criteria](#licensing-and-source-availability) using the supported toolchains.

## Upstream fallback and controls

Chainguard Libraries include a protected upstream fallback, managed through the [Chainguard
Repository](/chainguard/chainguard-repository/overview/).

New entitlements have upstream fallback on by default for every ecosystem that has
an upstream registry. The endpoint serves Chainguard-built packages first and serves
eligible upstream packages only when Chainguard hasn't built the requested version.
Upstream packages are subject to additional security controls before being served.

To see the policy on each of your entitlements, run
`chainctl libraries entitlements list`. To change it, follow the steps in the next
section.

> Note: When using `chainctl` to configure upstream fallback or cooldown duration, it can take up to 30 minutes for the repository changes to take effect.

### Enable the upstream repository

Two settings control how the repository serves packages:

* Your **entitlement** controls whether the repository serves upstream packages. Use the [`chainctl
  libraries entitlements`
  command](/platform/chainctl/chainctl-docs/chainctl_libraries_entitlements_create/) to change it.
* A **library policy** controls the cooldown period. On the Team plan, use the `chainctl policy` command to change it. On the Enterprise plan, use `chainctl libraries policy`.

The cooldown only applies when upstream fallback is on for the ecosystem. When it applies, it applies to Chainguard-built packages and upstream packages alike. When upstream fallback is off, the repository serves only Chainguard-built packages and no cooldown applies to them.

When upstream fallback is on, the default 7-day cooldown applies until you enable a library policy that sets a different cooldown.

New entitlements already have upstream fallback on. Java, JavaScript, and
Python entitlements created before fallback became the default might have it
off. If yours is off, or you want to switch an entitlement to Chainguard-only,
change the entitlement policy. For
example, the following command turns on upstream fallback for your JavaScript
entitlement:

```bash
chainctl libraries entitlements create --ecosystems=JAVASCRIPT --policy=CHAINGUARD_AND_UPSTREAM
```

To serve only Chainguard-built packages, set the policy to `CHAINGUARD` instead:

```bash
chainctl libraries entitlements create --ecosystems=JAVASCRIPT --policy=CHAINGUARD
```

You can change the cooldown for each ecosystem. Your plan sets the range you can choose, as described in [Cooldown limits by plan](/chainguard/chainguard-repository/library-policies/#cooldown-limits-by-plan). For example, the following command sets a 5-day cooldown for JavaScript on the Team plan:

```bash
chainctl policy enable --policy=cooldown --resource-type=Javascript --mode=ENFORCE --param=days=5
```

On the Enterprise plan, create a library policy and enable it for the ecosystem instead. For example, the following commands disable the cooldown for JavaScript:

```bash
chainctl libraries policy create --name=no-cooldown --cooldown-days=0
chainctl libraries policy enable no-cooldown --ecosystem=JAVASCRIPT --mode=ENFORCE
```

Malware and greyware scanning still applies when the cooldown is disabled. For more options, see [Cooldown policies](/chainguard/chainguard-repository/library-policies/#cooldown-policies).

For JavaScript, you can also enable upstream fallback in the Chainguard Console. For Java and Python, you cannot currently enable fallback or view upstream vs. Chainguard-built packages via the Chainguard Console; you must use `chainctl` to enable fallback for Java and Python. Go and .NET entitlements have upstream fallback on by default, so you don't need to enable it.

### Fallback options

The following options are available:

* **Upstream fallback on (default for new entitlements)**: Chainguard-built packages are served first. Upstream packages are available after they pass malware scanning and the cooldown period. The cooldown defaults to 7 days, and you can change or disable it with a [library policy](/chainguard/chainguard-repository/library-policies/#cooldown-policies). The same cooldown period is enforced across Chainguard-built packages and upstream packages, so that dependency trees resolve consistently across both sources.
* **No upstream fallback**: Only Chainguard-built packages are served, and the cooldown does not apply. Set the entitlement policy to `CHAINGUARD` to choose this option.

Your entitlement sets the upstream fallback for your organization's default
repository, the URLs such as `https://libraries.cgr.dev/javascript/`. Named
repositories, in beta for JavaScript, each have their own upstream fallback
setting. Refer to [Repositories](/chainguard/libraries/repositories/overview/).

When the upstream fallback is enabled, [build pinning](/chainguard/libraries/policies-and-security/build-pinning/) keeps a package version you pulled from upstream stable even after Chainguard publishes its own build of that version. This prevents unexpected checksum changes across rebuilds.

### Malware and greyware detection

Chainguard's [source code and maintainer behavior
scanning](https://www.chainguard.dev/unchained/the-expanding-threat-landscape-chainguard-now-scans-source-code-for-traditional-malware-and-greyware/)
identifies and blocks malware and greyware packages in Chainguard Libraries
via the Chainguard Repository. This includes packages that are publicly reported
as malicious (including packages associated with OSV malware IDs) and packages
that Chainguard determines are unsafe through its own malware source code
scanning, even when no public malware advisory exists yet.

Malware harms the person who installs or uses it. Chainguard bases its
definition on the [OpenSSF malicious packages
definition](https://github.com/ossf/malicious-packages/blob/main/README.md): a
package is malware if installing or using it would require incident response,
or if it sends out information an attacker can use directly, such as
credentials, tokens, keys, cookies, or cloud metadata.

Greyware isn't malware and doesn't require incident response, but your security
team may want to approve it before use. Examples include packages that:

* Send telemetry that the package itself or its registry page doesn't disclose, or keep sending it after you opt out.
* Send your own content, such as records, emails, or visited URLs, to the publisher when that isn't what you use the package for, without disclosing it or giving you a way to turn it off.
* Download and run unverified code from the publisher's server at run time without being asked, other than updating themselves through your package manager.
* Are documented remote administration tools.
* Republish security testing or red-team tools under a publisher that isn't the real project.
* Impersonate another package but contain no harmful code.
* Hide their code with obfuscation that has nothing harmful behind it.

Telemetry that a package documents and license checks against the publisher's
own server are not greyware on their own.

Malware detection is continuous. If a version that was previously cached is
later identified as malicious, it is added to the block list and will be blocked
on subsequent requests.

Chainguard's scanning evaluates multiple signal types, including:

* **Credential and data theft**: The package harvests secrets (for example, GitHub tokens or SSH keys) and sends sensitive data out of the environment.
* **Backdoors and malicious behavior**: The package obfuscates malicious behavior, including backdoor setup, remote access, staged payloads, and more. The code may contact known malicious infrastructure to fetch or run additional payloads.
* **Install-time script execution**: The package automatically executes malicious behavior through pre-install and post-install lifecycle scripts.
* **Typosquatting and impersonation**: The package is named or brand-engineered to deceive users into downloading the wrong package.
* **Compromised or untrusted releases**: The package exhibits signs that a release cannot be trusted.

#### View blocked packages

You can view blocked packages [in the Chainguard Console](/chainguard/libraries/introduction/browse/#view-malware-information), [using `chainctl` commands](/platform/chainctl/chainctl-docs/chainctl_libraries_packages_malware_list/), or [via the API](#malware-api).

For more details on the errors a blocked package surfaces across ecosystems, see the [Error messages documentation](/chainguard/libraries/troubleshooting/errors/).

If your security team reviews a blocked version and decides it's acceptable, a user with the Owner role can allow it with a library policy override and a written justification. Refer to [Override malware or greyware blocking](/chainguard/chainguard-repository/library-policies#override-malware-or-greyware-blocking).

#### Malware API

Chainguard's malware API endpoint provides access to Chainguard's malware blocklist. You can use it to retrieve a list of packages that have been identified as malicious and blocked by Chainguard. Learn more about it in the [API documentation](/platform/api/spec-api-v1/#tag/malware).

Expand the following section to see examples:

{{< details "Malware API examples" >}}

First, get an access token:

```bash
TOKEN=$(chainctl auth token --audience=https://console-api.enforce.dev)
```

Then, use the API to query malware details.

List blocked packages for an ecosystem. For example, to see the 10 most recent JavaScript packages blocked:

```bash
curl -s \
  -H "Authorization: Bearer $TOKEN" \
  "https://console-api.enforce.dev/libraries/v1/malware/blocklist?ecosystem=NPM&page_size=10" \
  | jq .
```

List packages blocked since a specified date. For example, to see PyPI packages blocked since July 1, 2026:

```bash
curl -s \
  -H "Authorization: Bearer $TOKEN" \
  "https://console-api.enforce.dev/libraries/v1/malware/blocklist?ecosystem=PYPI&since=2026-07-01T00:00:00Z&page_size=10" \
  | jq .
```

Check whether a specific package is blocked. For example, to check for blocked `axios` packages:

```bash
curl -s \
  -H "Authorization: Bearer $TOKEN" \
  "https://console-api.enforce.dev/libraries/v1/malware/blocklist?ecosystem=NPM&packageName=axios" \
  | jq .
```

{{< /details >}}

### Cooldown period

When upstream fallback is enabled, package versions are subject to a cooldown period from their upstream publication date before the Chainguard Repository will serve them. The cooldown is an additional layer of security that provides a window for the security community to identify and report malicious packages before your builds can pull them.

A library policy sets the cooldown. The cooldown defaults to 7 days. Your plan sets the range you can choose, as described in [Cooldown limits by plan](/chainguard/chainguard-repository/library-policies/#cooldown-limits-by-plan).

The cooldown only applies when upstream fallback is on for the ecosystem. When it applies, it applies to both Chainguard-built packages and upstream packages served through the fallback. This prevents installs from failing when a Chainguard-built package depends on an upstream dependency that is still under the cooldown window. When upstream fallback is off, no cooldown applies to the Chainguard-built packages the repository serves.

If a requested package version falls within the cooldown period, the package manager reports it as blocked: npm returns a `403` with the reason, and other package managers return a not-found error. The version is also withheld from the package's metadata, so it does not appear in version listings until the cooldown passes. The package becomes available once it has passed the cooldown period and cleared malware scanning. For how blocks surface in each package manager, see [Error messages](/chainguard/libraries/troubleshooting/errors/).

Learn how to create, enforce, disable, and list policies in the [Libraries policies documentation](/chainguard/chainguard-repository/library-policies/) page.

### How package resolution works

When you request a package from the Chainguard Repository, the following logic applies:

* **Chainguard-built package available**: The package is served directly from Chainguard's rebuilt artifact store, complete with SBOM, provenance, and signatures, subject to the configured cooldown.
* **Package not yet built by Chainguard**: If upstream fallback is enabled, the repository checks whether the package has passed the cooldown period and malware scan.
    * **Within the cooldown period**: The request returns an error. This prevents newly published packages — which carry higher malware risk — from being served immediately.
    * **After the cooldown period**: If upstream fallback is enabled and the version is outside the cooldown window and passes malware scanning, the repository pulls the version through from the upstream registry, serves it to the client, and caches it in the upstream mirror for future requests.
* **Malware or greyware detected**: Any package version that is detected for malware or greyware is blocked, whether it originates from Chainguard's builds or the upstream fallback.
    * Malware scanning checks all packages against the Open Source Vulnerabilities (OSV) database, which includes the OpenSSF Malicious Packages feed among other sources. Any package version flagged with a malware identifier is blocked. This covers reported malicious packages across the npm ecosystem.

> **Note**: Chainguard Repository is not a full mirror of upstream repositories. Packages are screened for malware before being made available. Some packages may be delayed by the cooldown period or permanently blocked if flagged as malicious.

## Other resources

* [Chainguard Libraries product page](https://www.chainguard.dev/libraries)
* [{{< icon "play-circle-fill" >}} Learning Lab for October 2025 on Chainguard Libraries for JavaScript and CVE remediation for Python libraries](/software-security/learning-labs/ll202510/)
* [{{< icon "play-circle-fill" >}} Learning Lab for June 2025 on Chainguard Libraries for Python](/software-security/learning-labs/ll202506/)
* [{{< icon "play-circle-fill" >}} Learning Lab for May 2025 about Chainguard Libraries for Java](/software-security/learning-labs/ll202505/)

Blog posts

* [Mitigating Malware in the npm Ecosystem with Chainguard Libraries](https://www.chainguard.dev/unchained/mitigating-malware-in-the-npm-ecosystem-with-chainguard-libraries
)
* [Announcing Chainguard Libraries for JavaScript: Malware-Resistant Dependencies Built Securely from Source](https://www.chainguard.dev/unchained/announcing-chainguard-libraries-for-javascript-malware-resistant-dependencies-built-securely-from-source)
* [Registries and the npm Breach: Securing the Weakest Link in the Software Supply Chain](https://www.chainguard.dev/unchained/registries-and-the-npm-breach-securing-the-weakest-link-in-the-software-supply-chain)
* [Malware-Resistant Python without the Guesswork](https://www.chainguard.dev/unchained/malware-resistant-python-without-the-guesswork)
* [This Shit is Hard: Java Archeology at a Massive Scale](https://www.chainguard.dev/unchained/this-shit-is-hard-java-archeology-at-a-massive-scale)
* [Mitigating Malware in the Python Ecosystem with Chainguard Libraries](https://www.chainguard.dev/unchained/mitigating-malware-in-the-python-ecosystem-with-chainguard-libraries)
* [Announcing Chainguard Libraries for Python: Malware-Resistant Dependencies Built Securely from Source](https://www.chainguard.dev/unchained/announcing-chainguard-libraries-for-python-malware-resistant-dependencies-built-securely-from-source)
* [Announcing Chainguard Libraries: Guarded Java Language Dependencies Built from Source](https://www.chainguard.dev/unchained/announcing-chainguard-libraries-guarded-java-language-dependencies-built-from-source)
