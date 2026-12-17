---
title: "Chainguard Libraries FAQ"
linktitle: "FAQ"
description: "Frequently asked questions about Chainguard Libraries, including security benefits, supported ecosystems, and how automated patching protects against supply chain attacks"
type: "article"
date: 2025-03-25T08:04:00+00:00
lastmod: 2026-12-17T16:19:00+00:00
draft: false
tags: ["Chainguard Libraries", "Overview"]
aliases:
  - /chainguard/libraries/how-libraries-help-developers/
  - /chainguard/libraries/faq/
  - /chainguard/libraries/how-libraries-plug-into-workflow/
menu:
  docs:
    parent: "troubleshooting"
    identifier: "Libraries FAQ"
weight: 10
toc: true
---

## How does Chainguard Libraries help developers?

{{< details "Watch: How Chainguard Libraries helps developers" >}}

The following video focuses on Chainguard's built-from-source model: when a
rebuilt package is available, Chainguard serves it with verifiable provenance
and SBOMs. Not every package or version can be built immediately, so the
[Chainguard Repository](/chainguard/chainguard-repository/) also includes a
policy-governed upstream fallback, on by default for new entitlements. When
enabled, Chainguard-built
packages are preferred, while eligible upstream packages are subject to
configurable controls such as a cooldown period and malware and greyware
scanning. Packages identified as malicious are blocked.

{{< youtube yvo2SyUeaJM >}}

### Transcript

**Interviewer**: So how does Chainguard Libraries help developers?

**Dustin Kirkland**: Yeah, so building off of that Chainguard Factory, we've actually repurposed all of that automation to not just build packages and containers, but actually fetch libraries directly from their upstream source and recompile those Java binaries—JARs—and those Python binaries—wheels—in a new format, or in the same format rather, but totally bootstrapped from source. The fact that we can rebuild those libraries means that we can actually patch them if necessary.

Now, in doing so, we've created an entire repository of Python wheels and Java JARs that we can publish and hydrate into a customer's environment, so that their developers can retrieve their libraries from a secure source, from a trusted source, and avoid malicious packages—deliberately modified or intentionally compromised packages—which, you know, we find in PyPI.org or in Maven Central from time to time. But Chainguard building those from source ensures that that entire open source ecosystem is secured in the same way that we're securing the packages and the container ecosystems.

{{< /details >}}

## How does Chainguard Libraries plug into a developer's workflow?

{{< details "Watch: How Chainguard Libraries plugs into a developer's workflow" >}}

{{< youtube SBisxaL855k >}}

### Transcript

**Interviewer**: So Dustin, how does Libraries actually plug into a developer workflow?

**Dustin Kirkland**: Yeah, so I used the word "hydrate" earlier. We hydrate typically a JFrog Artifactory or a Cloudsmith—we hydrate that registry of artifacts with Chainguard securely built artifacts. And we produce this constant flow of tens of thousands of those library version tuples into that environment. And our customers can come to us and get a license for our entire Java ecosystem or our entire Python ecosystem.

So from that sense, we're certainly not an artifact registry. You use the artifact registry that's typically used inside of your organization. We help populate that with secure artifacts. This is fairly similar to our approach with containers, where we're not a scanner, but what we're trying to do is complement the scanners that you have with better containers that have fewer CVEs, and you end up with cleaner scan results. So in this artifact sense, we're not an artifact registry, but we're putting better binaries into that artifact destination.

**Interviewer**: So once the artifact registry is set up, is there any changes to actual developers' workflow, or will it just work?

**Dustin Kirkland**: Typically not. I mean, if inside of your organization you already have an artifact registry and your developers are pip installing or maybe even importing those classes and libraries from that artifact repository, we're just replacing the artifacts that may have additional vulnerabilities or potentially malicious code with artifacts that have fewer vulnerabilities and are immune to that malicious code.

{{< /details >}}

## What security issues can Chainguard Libraries prevent?

As detailed on the [background](/chainguard/libraries/introduction/overview/#background) and
[introduction](/chainguard/libraries/introduction/overview/#introduction) pages, Chainguard
Libraries are built directly from source in the Chainguard Factory and the
resulting binaries are directly provided to you by Chainguard. Chainguard
operates the whole supply chain for the package lifecycle as one reliable,
secure partner. You can therefore avoid issues from the following software
supply chain attack surface points:

* Build pipeline
* Build system
* Dependency injection
* Bypass of CI/CD systems
* Library distribution
* Library consumption

More information about these stages in the software supply chain is available on the [Supply chain
Levels for Software Artifacts (SLSA) website](https://slsa.dev/).

The following examples are issues, attacks, and compromises that affect stages
of the software supply chain for libraries across different language ecosystems:

{{< details "Malicious GlueStack packages" >}}

* This May 2025 attack uploaded compromised packages to PyPI and npm that enable remote shell access and uploading files to compromised machines
* Chainguard Libraries would have protected against this attack. First, the packages have invalid upstream source URLs so there was no source repository. In the case of the lone exception (a package with a valid source repository link), no code was present for Chainguard to build a valid package.
* [The Hacker News](https://thehackernews.com/2025/06/new-supply-chain-malware-operation-hits.html) blog post on the attack

{{< /details >}}

{{< details "Ultralytics Python project" >}}

* Attackers compromised the GitHub Actions workflows for the Ultralytics repository, injecting malware
  into PyPI package releases.
* Attackers pushed out four malicious versions of the Ultralytics YOLO project over the course of a week (8.3.41, 8.3.42, 8.3.45, 8.3.46).
* Ultralytics YOLO is a widely-used fast object detection neural network library downloaded about five million times per month. Users affected during this period were infected with cryptomining malware.
* Chainguard Libraries would have prevented this attack by building the project from clean source. No source code was modified by attackers during this incident.
* Refer also to [PyPI attack analysis](https://blog.pypi.org/posts/2024-12-11-ultralytics-attack-analysis/) and
  [bleepingcomputer blog post](https://www.bleepingcomputer.com/news/security/ultralytics-ai-model-hijacked-to-infect-thousands-with-cryptominer/).

{{< /details >}}

{{< details "Lottie Player" >}}

* Hackers gained access to the NPM registry by compromising a developer authentication token.
* Token used to upload a compromised version of Lottie Player.
* The malicious package drained crypto wallet funds.
* Chainguard Libraries would have prevented this attack by building the project from clean source. No source code was modified by attackers during this incident.
* Refer also to [npm package Lottie-Player compromised in supply chain attack, Nov 2024](https://www.infosecurity-magazine.com/news/npm-package-lottieplayer-supply/).

{{< /details >}}

{{< details "MavenGate" >}}

* MavenGate is a proof of concept for exploiting abandoned Java library domains.
* Vulnerabilities in Maven dependency management allow unauthorized package replacements.
* All Java build tools using Maven repositories, including Maven, Gradle, and
  Ant, could be affected.
* MavenGate relied on the use of multiple repositories and any attack with the
  proposed mechanism would not publish source code. Chainguard Libraries replace other repositories and the use of Chainguard Libraries, based on
  building from the original source, would have prevented an attack using this approach
* Refer also to [_The Hacker News_ article](https://thehackernews.com/2024/01/hackers-hijack-popular-java-and-android.html),
  [_Oversecured_ blog post](https://oversecured.com/blog/introducing-mavengate-a-supply-chain-attack-method-for-java-and-android-applications),
  and [Sonatype's take as Maven Central
  operator](https://www.sonatype.com/sonatypes-ongoing-commitment-to-maven-central).

{{< /details >}}

{{< details "XZ Utils backdoor" >}}

* Example of a supply chain attack leveraging social engineering by a patient actor
* Sophisticated backdoor that had remote code execution capability and the potential to affect many systems
* Vulnerability was patched within hours of disclosure by reverting to a
  previous version known to be safe.
* Malicious source tarball and binaries were distributed successfully, but
  source code repository was not compromised.
* Since no source code was compromised, a similar attack on a protected library ecosystem
  would be prevented by Chainguard Libraries
* XZ Utils is written in C and therefore not available as an ecosystem protected by Chainguard Libraries. However, Chainguard's container images include XZ Utils packages. These are also built
  from source and are not affected.
* Refer also to [Wikipedia article](https://en.wikipedia.org/wiki/XZ_Utils_backdoor)
  and [official page from the XZ data compression](https://tukaani.org/xz-backdoor/).

{{< /details >}}

{{< details "Other examples and resources" >}}

The following links provide details for other software supply chain attacks.
Depending on the exact details some of these attacks and approaches are
prevented by use of Chainguard Libraries.

* [Successful supply chain attack on Solana JS library](https://socket.dev/blog/supply-chain-attack-solana-web3-js-library)
* [PyPI packages without source](https://thehackernews.com/2024/12/researchers-uncover-pypi-packages.html)
* [Compromised PyTorch nightly](https://pytorch.org/blog/compromised-nightly-dependency/)
* [Thwarted attempts to flood npm registry](https://www.sonatype.com/blog/crypto-enthusiasts-flood-npm-with-281000-bogus-packages-overnight)
* [PyPI Python library "aiocpa" found exfiltrating crypto keys via Telegram bot, Nov 2024](https://thehackernews.com/2024/11/pypi-python-library-aiocpa-found.html)
* [Supply chain attack detected in Solana's web3.js library. Dec 2024](https://socket.dev/blog/supply-chain-attack-solana-web3-js-library)
* [PyTorch namespace (dependency) confusion attack](https://www.sonatype.com/blog/pytorch-namespace-dependency-confusion-attack)
* [Typo squatting attempt to gain credentials](https://socket.dev/blog/malicious-maven-package-exfiltrates-oauth-credentials)
* [Typo squatting attempts on Maven Central](https://www.sonatype.com/blog/malware-removed-from-maven-central)
* [tj-actions GitHub action issue as example of build infrastructure supply chain compromise](https://www.cisa.gov/news-events/alerts/2025/03/18/supply-chain-compromise-third-party-tj-actionschanged-files-cve-2025-30066-and-reviewdogaction)

Find pointers to further resources in the [Software supply chain reading
list](https://github.com/chainguard-dev/ssc-reading-list).

{{< /details >}}

## Why do the Chainguard library checksums differ from those published by upstream repositories?

Chainguard rebuilds libraries from source in a controlled environment to improve supply-chain security. As a result, while functionality remains the same, build metadata and generated content, such as SBOMs, differs from upstream distributions. Whether Chainguard library checksums match upstream depends on the ecosystem and build process.

During initial migration to Chainguard Libraries, some common causes of checksum errors include:

* Artifacts were previously cached from upstream repositories
    * Example: Maven's `.m2` or Gradle's cache.
* Dependencies are pinned to upstream checksums or hashes
    * Example: JavaScript's `package-lock.json` or `yarn.lock`.
* Repository managers or build tools enforce strict verification
    * Example: Artifactory validating against Maven Central.

After you migrate, [build pinning](/chainguard/libraries/policies-and-security/build-pinning/) keeps a version you pulled from the upstream fallback stable when Chainguard later publishes its own build, so checksums don't change unexpectedly across rebuilds.

## What’s the difference between malware‑hardened libraries and CVE remediation?

Malware‑hardened libraries are the baseline Chainguard Libraries experience:
Chainguard rebuilds open source Java, JavaScript, and Python dependencies from
upstream source in the [Chainguard Factory](/platform/factory/), a controlled,
SLSA‑aligned build environment, and publishes them to hardened registries for
customers to consume. This closes off most supply chain malware vectors compared
to pulling directly from public registries like Maven Central, npm, and PyPI.

[CVE remediation](/chainguard/libraries/policies-and-security/cve-remediation/) is an additional
feature where Chainguard backports High and Critical vulnerability fixes from
newer upstream releases to selected versions of each library, called [patch
lines](/chainguard/libraries/policies-and-security/patch-lines/). Each ecosystem uses a version suffix so you can distinguish remediated
builds from non‑remediated upstream versions, but how you select them differs:

* **Python**: A `+cgr.N` local version suffix (for example, `2.0.0+cgr.1`),
  published in a separate index at
  `https://libraries.cgr.dev/python-remediated/simple/`. Python package managers
  treat it as a higher‑precedence version and can select it automatically during
  resolution.
* **Java**: A `-0.cgr.N` suffix (for example, `3.18.0-0.cgr.1`), published in a
  separate repository at `https://libraries.cgr.dev/java-remediated/`. Maven and
  Gradle sort it higher than the base version, so dependency management rules can
  resolve to it when the overlay repository is available.
* **JavaScript**: A `-cgr.N` prerelease suffix (for example, `4.17.21-cgr.1`),
  served through the standard endpoint at `https://libraries.cgr.dev/javascript/`.
  Because npm treats `-cgr.N` as a prerelease rather than a newer release, you
  select remediated versions by running `chainctl libraries remediate --apply`.
  Rather than relying on version precedence, the command sets the exact `-cgr.N`
  version for direct dependencies and adds override or resolution rules for
  transitive ones, then updates the lockfile.

## Which library versions does Chainguard remediate?

Chainguard remediates about two to three selected versions of each library,
called [patch lines](/chainguard/libraries/policies-and-security/patch-lines/).
Chainguard lands new CVE fixes for a library on its patch lines, and no longer
selects versions based on individual requests. To receive new fixes, update
your dependency to a patch line version. Not every library has patch lines yet;
if a library you use doesn't, contact your account team.

## Why might I still see errors with the upstream fallback enabled through the Chainguard Repository?

Chainguard offers an upstream fallback through the [Chainguard
Repository](/chainguard/chainguard-repository/) as a single, managed endpoint for each ecosystem. This endpoint:

* Serves Chainguard‑built packages first, rebuilt from source.
* Serves upstream packages for versions that are not
  yet available from Chainguard. Chainguard scans these packages for malware and greyware before serving them, and subjects them to configurable policies such as a cooldown period.

Because of those controls, you may still see failed pulls when
the upstream fallback is enabled, for example when:

* A package or version is blocked by malware detection and therefore
  intentionally not served from upstream.
* A recently published version is still in the cooldown period, so the
  repository will not yet serve it. Cooldowns end at 00:00 UTC, so a version
  can stay blocked for up to a day after the configured number of days. See
  [When a version becomes available](/chainguard/chainguard-repository/library-policies/#when-a-version-becomes-available).
* The requested package/version truly does not exist in either Chainguard’s
  catalog or upstream.

For customers, this can surface as an error from the Chainguard endpoint even
though a version appears in the public registry.

For more details on the errors you may see when a package is blocked for these reasons,
see the [Error messages documentation](/chainguard/libraries/troubleshooting/errors/).

## Why might `chainctl libraries verify` report 0% coverage?

There are a few reasons why `chainctl libraries verify` might report no packages built by Chainguard, shown as `Packages built by Chainguard: 0 of N` (or 0% coverage in JSON output and older releases):

* Missing .package-lock.json: If `.package-lock.json` is not present in the directory, the directory is not recognized as an npm tree and verification will not run.
* The packages you are verifying come from Chainguard's upstream fallback. Packages that Chainguard did not build show as not verified. These packages can be found via the Console or `chainctl libraries packages`.
* Fat or shaded JAR: For Java, a zero result is [expected when verifying a fat JAR, uber JAR, or shaded JAR](/chainguard/libraries/policies-and-security/verification#why-might-i-see-0-coverage-when-verifying-java-artifacts).
* Insufficient role or missing credentials: With a regular `chainctl auth login`, the command requires the pull token creator role (for example, for JavaScript: `libraries.javascript.pull_token_creator`), or the owner role, because it creates a pull token internally. If you only have the pull role for an ecosystem, you must pass a libraries-scoped token explicitly. For example:

```bash
chainctl auth login --audience=libraries.cgr.dev
export CHAINCTL_AUTH_TOKEN="$(chainctl auth token --audience=libraries.cgr.dev)"
chainctl libraries verify ./node_modules
```

Without this, a pull-only role will report no packages built by Chainguard even after login.

* You're a member of multiple organizations: If you're a member of multiple Chainguard organizations, you must use the `--parent` flag to specify which one to use. For example, replacing `[[ORGANIZATION]]` with your organization's name:

```bash
chainctl libraries verify --parent [[ORGANIZATION]] ./node_modules
```

Or set a default organization first:

```bash
chainctl config set default.group [[ORGANIZATION]]
```

## What are Chibbies?

Chibbies is the internal codename for the Chainguard Libraries. It evolved from
Chainguard Libraries being shortened to Chainguard Libbies, and then [finally to
Chibbies](https://www.youtube.com/watch?v=adfU9LJg3I0&t=2843s).

## JFrog Artifactory troubleshooting

The following questions apply to repo manager configurations for Chainguard Libraries, using JFrog Artifactory. Learn more about using a repo manager in the global configuration pages for each ecosystem: [Java](/chainguard/libraries/java/global-configuration/), [JavaScript](/chainguard/libraries/javascript/global-configuration/), [Python](/chainguard/libraries/python/global-configuration/).

### What are the most common setup mistakes when using Artifactory with Chainguard Libraries?

Follow these steps for general troubleshooting:

* Verify the token and repository settings.
    * Confirm that the token is scoped correctly, not expired, and copied correctly. Also confirm that the repository URL is the correct language-specific endpoint and that the expected remote repository settings are in place.
* Validate pulling packages with direct access.
    * Attempt to pull a package directly from the Chainguard endpoint from a controlled environment. This helps you confirm that the token works and that the package is available independently of Artifactory.
    * Attempt to pull the same package through the Artifactory remote or virtual repository and compare the result.
    * If direct access works but the Artifactory path fails, check the network path between Artifactory and the Chainguard endpoint. This is where firewall restrictions, proxy behavior, TLS inspection, or object-storage allowlisting issues may have an impact.
* Test with a real package fetch.
    * The **Test** button in Artifactory is not a reliable way to confirm that your integration is working as expected. Instead, use a real package fetch, install, or checksum comparison.
* If results aren't as expected, [clear one cache layer at a time and rerun the same test](#inconsistent-fallback).

### Why might I see TLS or SSL handshake errors and authentication failures after configuring Artifactory with Chainguard Libraries?

In some cases, authentication failures or malformed token behavior are caused by traffic inspection or proxy-layer handling. When troubleshooting, check the following:

* Whether a proxy, TLS inspection layer, or MITM device is in path
* Whether the full certificate chain is installed correctly
* Whether the environment uses an internal CA
* Whether the runtime, package manager, and repository manager trust the same CA bundle
* Whether the proxy is modifying or normalizing headers, tokens, or request format

### Why might I experience timeouts or "connection refused" errors after configuring Artifactory with Chainguard Libraries?

Firewall rules can prevent dependency resolution or break integration behavior. This is often observed when the repository manager can reach one destination but not another required upstream host or storage host. When troubleshooting, check the following:

* Allowed outbound destinations
* DNS resolution
* Port restrictions
* Whether the repository manager can reach all required upstream hosts
* Whether object-storage or redirect targets also need to be allowlisted

### Why might I experience authentication loops, 4xx or 5xx responses, incorrect endpoint routing, stale artifacts, or behavior that differs between direct and proxied paths after configuring Artifactory with Chainguard Libraries?

Proxy layers can change headers, certificate handling, path routing, protocol support, and cache behavior. When troubleshooting, check the following:

* Whether a forward proxy, reverse proxy, or both are present
* Header rewriting
* Path rewriting
* Auth forwarding
* TLS termination point
* HTTP/2 support where required
* Cache behavior at each layer

<a id="inconsistent-fallback"></a>

### Why might I experience inconsistent fallback behavior, outdated package metadata, or inconsistent experience between users after configuring Artifactory with Chainguard Libraries?

Caching is a common cause of unexpected behavior during onboarding and testing.
Builds can continue using previously cached public-registry artifacts or stale
metadata even after you switch a repository over to Chainguard. When
troubleshooting, check the following:

* Local package manager cache
* Artifact repository cache
* Proxy cache
* CI/CD runner cache

Clear one cache layer at a time and rerun the same test after each change. Avoid
clearing multiple cache layers simultaneously unless the steps are documented.
If you are switching an existing Artifactory repository to Chainguard,
invalidate or zap the remote cache before concluding that the configuration is
broken.
