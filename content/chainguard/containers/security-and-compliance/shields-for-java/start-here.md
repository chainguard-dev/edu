---
title: "Start here: Java exploit shields in five minutes"
linktitle: "Start here"
type: "article"
description: "A plain-language introduction to Java exploit shields: what a shield is, whether you need one, and the three steps to load your first one."
date: 2026-12-09T15:00:00+00:00
lastmod: 2026-12-16T19:00:00+00:00
draft: false
tags: ["Chainguard Containers", "Overview", "Java", "CVE"]
images: []
weight: 1
toc: true
---

New to shields? Read this page first. It takes about five minutes and assumes you know nothing about them.

## The problem a shield solves

A serious vulnerability is announced in Java. The fix is a new image, and you want it. But you can't deploy it this afternoon: you have to test it, wait for a release window, and roll it out. That can take days or weeks. Until then, your application runs the vulnerable code.

A shield protects the application during that wait.

## What a shield is

A shield is one small file. You tell Java to load it when your application starts. From then on it stands in front of the one piece of vulnerable code and turns away the input that would trigger the vulnerability. Everything else passes through untouched.

Think of it as a bandage, not a cure:

* You don't rebuild your image.
* You don't change your application's code.
* You add one option and restart.
* When the fixed image is running, the shield notices and steps aside by itself.

Each shield guards against exactly one vulnerability, in Java itself or in a library such as Log4j, and its name says which: `shield-CVE-2026-114938.jar` guards against CVE-2026-114938.

## Do I need one?

You need a shield when all three of these are true:

1. Your application runs on Java.
2. A vulnerability has been announced that affects the Java version or a library you run, and Chainguard has published a shield for it. [Available shields](/chainguard/containers/security-and-compliance/shields-for-java/available-shields/) lists them.
3. You can't deploy the fixed image right away.

If you can deploy the fixed image today, do that instead. It is the real fix.

If you're not sure which Java version you run, don't worry. A shield checks for itself when it loads. On a Java version that doesn't need it, it does nothing and says so.

## Your first shield in three steps

This is the short version, so you can see the shape of it. [Load a shield](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/) has every command.

Exploit shields are in beta and opt-in. Before step 1, an owner of your organization turns them on once:

```shell
chainctl images shields init --parent ORGANIZATION
```

Within about 30 minutes the registry copies every shield into your organization, under `cgr.dev/ORGANIZATION/shields/java/`. It then keeps them current and adds each new one.

**Step 1. Get the shield and check it's genuine.** You download the file from the Chainguard Registry and verify its signature. The signature proves Chainguard made the file and nobody changed it.

**Step 2. Load it in watch-only mode and restart.** You make the file available to your application and add one option:

```
-javaagent:/shields/shield-CVE-2026-114938.jar
```

In this first mode the shield blocks nothing. It only writes a log line each time it sees input it would have blocked. That lets you confirm it won't get in the way of your real traffic.

**Step 3. Turn on blocking and restart.** When the logs stay quiet under normal traffic, you add `=mode=block` to the option. Now the shield turns the dangerous input away.

That's all. Later, deploy the fixed image on your normal schedule. You can remove the option whenever it's convenient.

## How do I know it's working?

Look in your application's log right after it starts. A shield that loaded writes one line that begins with `chainguard-shield`:

```
chainguard-shield id=CVE-2026-114938 event=loaded mode=log status=installed ...
```

| You see | It means |
| --- | --- |
| `event=loaded` and `status=installed` | The shield is in place and guarding. |
| `event=not-installed` and `not needed` | Your Java already has the fix. Nothing to do. |
| No `chainguard-shield` line at all | The option didn't reach Java. [Troubleshoot a shield](/chainguard/containers/security-and-compliance/shields-for-java/troubleshooting/) shows where to look. |

## Is it safe to add?

Three things keep a shield from making matters worse:

* **It starts by watching, not blocking.** Nothing is refused until you say so.
* **It can't stop your application from starting**, when you load it with the `shield-fetch` tool. If the shield can't be downloaded or verified, your application starts without it and the log says why.
* **It's one option to remove.** Take the option away and restart, and the shield is gone. It leaves nothing behind in your image.

A shield never sends anything over the network. It writes to your application's log and nothing else.

## Words you'll meet

| Word | What it means here |
| --- | --- |
| CVE | The public ID of a vulnerability, such as CVE-2026-114938. |
| JVM | The Java Virtual Machine: the program that runs your Java application. |
| Java agent | A file the JVM loads at startup, before your application. A shield is one. |
| `-javaagent` | The JVM option that names an agent file to load. |
| Log-only mode | The shield reports what it would block and blocks nothing. The default. |
| Blocking mode | The shield refuses the dangerous input. |
| `shield-fetch` | A small tool that downloads and verifies shields each time your application starts. |
| Catalog | The signed list of shields that Chainguard has published. |
| Patched image | The new image that contains the real fix. |

## Where to go next

| If you want to | Read |
| --- | --- |
| Load a shield now, with every command | [Load a shield](/chainguard/containers/security-and-compliance/shields-for-java/load-a-shield/) |
| Try it end to end in a local Kubernetes cluster, on any CPU | [Log4Shell on Kubernetes demo](https://github.com/chainguard-demo/exploit-shields/tree/main/log4shell-kubernetes) |
| Watch a shield for the JDK block Java4Shell, on Linux x86-64 | [Java4Shell demo](https://github.com/chainguard-demo/exploit-shields/tree/main/java4shell/DEMO.md) |
| Read the source of both demos | [chainguard-demo/exploit-shields](https://github.com/chainguard-demo/exploit-shields) |
| Get quick answers | [Frequently asked questions](/chainguard/containers/security-and-compliance/shields-for-java/faq/) |
| See which vulnerabilities have a shield | [Available shields](/chainguard/containers/security-and-compliance/shields-for-java/available-shields/) |
| Plan for the day a CVE is announced | [When a CVE lands](/chainguard/containers/security-and-compliance/shields-for-java/when-a-cve-lands/) |
| Understand how shields are built and published | [Overview](/chainguard/containers/security-and-compliance/shields-for-java/overview/) |
| Fix a problem | [Troubleshoot a shield](/chainguard/containers/security-and-compliance/shields-for-java/troubleshooting/) |
