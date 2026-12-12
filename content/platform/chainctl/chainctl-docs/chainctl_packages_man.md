---
date: 2026-12-11T22:23:17Z
title: "chainctl packages man"
slug: chainctl_packages_man
url: /platform/chainctl/chainctl-docs/chainctl_packages_man/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl packages man

Show manual pages from Chainguard OS packages.

### Synopsis

Show manual pages from Chainguard OS packages.

Pages come from https://man.cgr.dev, which publishes the manual pages of
every Chainguard OS package at each package version. No login is needed.
On a terminal, the page is shown as man.cgr.dev formats it with mandoc, as
man does, at 80 or 120 columns, whichever fits; no roff runs on this host.
--render=markdown shows the site's Markdown instead, which is also what is
printed when output is not a terminal. --render=man, or -M, shows the
page's roff source with your man command, as man shows an installed page,
and only on a terminal. A page shown that way can make man show files you
can read, so use it only for pages you trust.

When several packages provide the page, such as clang from clang-14 through
clang-23, you are asked to choose one. Use --package to choose it yourself,
or, on Chainguard OS or Wolfi, --installed to prefer the package installed
on this host.

When there is no manual page, the executable's --help output is shown
instead, as captured from that package version. When several packages
provide the executable, such as kubectl, the site's default is shown.

Downloads are cached in the user cache directory. A page at an exact
version is downloaded again after 30 days, in case the site withdrew it;
searches and version lists are refreshed daily.

```
chainctl packages man [SECTION] NAME [-s SECTION] [-p PACKAGE] [--version VERSION] [-r REPO] [-I] [-H] [-w | --raw]
```

### Examples

```
  # Show the tar manual page
  chainctl packages man tar

  # Show a page from a specific section
  chainctl packages man 5 crontab

  # Show clang's page from the installed clang-N package, at its version
  chainctl packages man --installed clang

  # Show a page from a chosen package and version
  chainctl packages man -p clang-16 --version 16.0.6-r37 clang

  # Show kubectl's captured --help output
  chainctl packages man kubectl

  # Show tar's page with your man command
  chainctl packages man -M tar
```

### Options

```
  -H, --help-output[=true|false]   Show captured --help output even when there is a manual page. NAME may be a path, such as /usr/bin/kubectl.
  -I, --installed[=true|false]     On Chainguard OS or Wolfi, prefer pages from installed packages, at their installed version.
  -M, --man[=true|false]           Same as --render=man.
      --offline[=true|false]       Use only previously downloaded pages.
  -p, --package string             Package that provides the page, such as clang-16.
      --raw[=true|false]           Print the page's roff source.
      --refresh[=true|false]       Refresh cached search results and version lists.
      --render string              How to show the page on a terminal: "man-fixed", formatted as man does by man.cgr.dev at 80 or 120 columns; "markdown", the site's Markdown; or "man", the page's roff source shown with your man command, on a terminal only. A page shown with man can make it show files you can read, so use man only for pages you trust. (default "man-fixed")
  -r, --repo string                Package repository: os, enterprise-packages or extra-packages.
  -s, --section string             Manual section, such as 1 or 3ossl.
  -w, --url[=true|false]           Print the page's URL instead of showing it.
      --version string             Exact package version, such as 16.0.6-r38. Defaults to the latest.
      --width int                  Width to render the page at.
```

### Options inherited from parent commands

```
      --api string                 The url of the Chainguard platform API. (default "https://console-api.enforce.dev")
      --audience string            The Chainguard token audience to request. (default "https://console-api.enforce.dev")
      --config string              A specific chainctl config file. Uses CHAINCTL_CONFIG environment variable if a file is not passed explicitly.
      --console string             The url of the Chainguard platform Console. (default "https://console.chainguard.dev")
      --force-color[=true|false]   Force color output even when stdout is not a TTY.
  -h, --help[=true|false]          Help for chainctl
      --issuer string              The url of the Chainguard STS endpoint. (default "https://issuer.enforce.dev")
      --log-level string           Set the log level (debug, info) (default "ERROR")
  -o, --output string              Output format. One of: [csv, env, go-template, id, json, markdown, none, table, terse, tree, wide]
  -v, --v int                      Set the log verbosity level.
```

### SEE ALSO

* [chainctl packages](/platform/chainctl/chainctl-docs/chainctl_packages/)	 - Interact with Chainguard packages

