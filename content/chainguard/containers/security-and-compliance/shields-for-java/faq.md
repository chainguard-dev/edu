---
title: "Frequently asked questions about Java exploit shields"
linktitle: "FAQ"
type: "article"
description: "Short, plain answers to the questions people ask first about Java exploit shields."
date: 2026-12-09T15:00:00+00:00
lastmod: 2026-12-16T19:00:00+00:00
draft: false
tags: ["Chainguard Containers", "Reference", "Java", "CVE"]
images: []
weight: 30
toc: true
---

Short answers to the questions people ask first. Each one links to the page with the detail.

## The basics

### What is a shield, in one sentence?

A small signed file that Java loads at startup, which blocks the input that triggers one known vulnerability until you deploy the image that fixes it.

### Is a shield a patch?

No. The fix is the patched image. A shield buys you time to deploy that image on your normal schedule. Plan to deploy the fix either way.

### Does it change my image or my code?

No. Your image stays the same and your code stays the same. You add one JVM option and restart.

### Do I have to restart my application?

Yes. Java loads a shield only when it starts. A restart here means starting the same image again. It isn't a build, and you don't retest your dependencies.

### Does one shield cover every vulnerability?

No. Each shield covers one vulnerability, in the JDK or in a library such as Log4j, and is named for it. You can load several at once. [Available shields](/chainguard/containers/security-and-compliance/shields-for-java/available-shields/) lists them.

### What does it cost my application?

The shield adds a check in front of one method. Requests that don't touch that method never meet it.

## Safety

### Can a shield break my application?

It starts in log-only mode, where it blocks nothing and only reports what it would block. Switch to blocking after the logs stay quiet under your real traffic. If it ever blocks something legitimate, switch back to log-only mode and restart. Refer to [A shield blocks legitimate traffic](/chainguard/containers/security-and-compliance/shields-for-java/troubleshooting/#a-shield-blocks-legitimate-traffic).

### What if the shield can't be downloaded when my application starts?

With `shield-fetch`, your application starts anyway, without the shield, and the log says why. If you'd rather the application not start without a shield, `--require` does that. Refer to [When the registry or shield is unavailable](/chainguard/containers/security-and-compliance/shields-for-java/when-a-cve-lands/#when-the-registry-or-shield-is-unavailable).

One case to know: if you pass `-javaagent` yourself and the file is missing, the JVM doesn't start. Loading through `shield-fetch` avoids this.

### How do I know the file really came from Chainguard?

Every shield is signed. You verify the signature before you load the file, or `shield-fetch` does it for you at every start. Refer to [Get the shield and verify it](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/#get-the-shield-and-verify-it).

### Does a shield send data anywhere?

No. A shield makes no network calls. It writes lines to your application's standard error and nothing else.

### How was the shield tested?

Before Chainguard publishes a shield, it runs a working exploit for the vulnerability on every supported Java version, with the shield loaded and without it. The results are signed and attached to the shield.

### Can Chainguard take a shield back?

Yes. If a shield turns out to be wrong, Chainguard withdraws it with a signed statement. `shield-fetch` checks for a withdrawal each time your application starts and doesn't load a withdrawn shield.

## Day to day

### How do I know it loaded?

Look for a line that starts with `chainguard-shield` in the log right after startup. `status=installed` means it's guarding. Refer to [Read the startup log](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/#read-the-startup-log).

### What's the difference between log-only and blocking mode?

In log-only mode the shield writes `event=would-block` and lets the input through. In blocking mode it refuses the input and writes `event=blocked`. Log-only is the default.

### What happens when I deploy the patched image?

Nothing you have to do. On a Java version with the fix, the shield logs `not needed` and does nothing. Remove the option when it's convenient.

### How do I turn a shield off?

Remove the `-javaagent` option and restart. With `shield-fetch`, you can also set `CHAINGUARD_SHIELD_DISABLE=1`. Refer to [How to turn a shield off](/chainguard/containers/security-and-compliance/shields-for-java/when-a-cve-lands/#how-to-turn-a-shield-off).

### How does my organization get shields?

An owner turns them on once with `chainctl images shields init --parent ORGANIZATION`. Shields are in beta and opt-in, and free on every plan. After that the registry copies every published shield into your organization, and each new one when it is published. The command also adds the `shield-fetch` image, which takes one image slot. Pass `--no-shield-fetch` to leave it out.

### How do I stop receiving shields?

Run `chainctl images shields disable --parent ORGANIZATION`. New shields stop arriving: the command deletes your organization's copy of the catalog. The shields you have stay, so an application that names a shield by version keeps loading it. One that reads the catalog through `shield-fetch` no longer finds it, and starts without shields. Add `--purge` to delete the shields too. On a Starter plan, ask Chainguard to turn them off. This is different from turning a shield off in a workload, described above.

### Do I have to edit my deployment for every new shield?

One line. In Kubernetes the workload names the catalog of shields by digest, so a new shield arrives when you move that digest and roll out. Nothing else in the deployment changes. Refer to [In Kubernetes: move the catalog digest and roll out](/chainguard/containers/security-and-compliance/shields-for-java/when-a-cve-lands/#in-kubernetes-move-the-catalog-digest-and-roll-out).

## Compatibility

### Is there a demo I can run?

Yes, two, with their sources in [chainguard-demo/exploit-shields](https://github.com/chainguard-demo/exploit-shields). [Log4Shell on Kubernetes](https://github.com/chainguard-demo/exploit-shields/tree/main/log4shell-kubernetes) runs in a local cluster on any CPU, a Mac with Apple Silicon included. The [Java4Shell demo](https://github.com/chainguard-demo/exploit-shields/tree/main/java4shell/DEMO.md) needs Linux on an x86-64 CPU with AVX-512 VBMI, because the vulnerability only exists there.

### Which Java versions work?

Every shield needs Java 8 or later. Each shield then says which Java versions or library versions it's needed on. Refer to [Available shields](/chainguard/containers/security-and-compliance/shields-for-java/available-shields/).

### Does it work on images that aren't from Chainguard?

A shield works on any image that runs a supported JDK. The guides here are written for Chainguard Containers, where each image's way of passing options to the JVM is known.

### Does it work with FIPS images?

Yes, with one rule: add to the image's Java options and never replace them. Refer to [Load a shield on Java FIPS images](/chainguard/containers/security-and-compliance/shields-for-java/fips/).

### Does it work with Elasticsearch, Keycloak, and Kafka?

Yes. Each one reads JVM options from its own variable or file. Refer to [Load a shield on Elasticsearch, Keycloak, and Kafka](/chainguard/containers/security-and-compliance/shields-for-java/application-images/).

### Does it work in Kubernetes?

Yes. An init container runs `shield-fetch`, which pulls and verifies the shields before your application starts. Refer to [Load the shield in Kubernetes](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/#load-the-shield-in-kubernetes).
