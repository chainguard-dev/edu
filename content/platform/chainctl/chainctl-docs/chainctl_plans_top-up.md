---
date: 2026-12-17T23:35:15Z
title: "chainctl plans top-up"
slug: chainctl_plans_top-up
url: /platform/chainctl/chainctl-docs/chainctl_plans_top-up/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl plans top-up

Buy prepaid Workspaces and Checks compute.

### Synopsis

Buy prepaid Workspaces and Checks compute for your organization.

The first purchase opens a hosted checkout page where an owner enters a
card. It buys a balance of --amount dollars, $100 by default.

The card is charged once for that balance, and not again to refill it.

After the first purchase, each top-up states what the card on file will
be charged for --amount, and charges it once you confirm. The balance
grows once the payment succeeds. Usage that ran past a spent balance is
paid from it first.

If a charge's outcome is unclear, such as when the connection drops, the
command prints a --request-id. Rerun it with that --request-id so you are
charged at most once.

An organization whose compute usage is charged monthly has nothing to
top up.

```
chainctl plans top-up [--amount DOLLARS] [--stop-at-zero] [--request-id UUID] [--parent ORG] [--no-browser] [--yes] [--output=json|table] [flags]
```

### Options

```
      --amount int                  How much prepaid compute to buy, in whole US dollars: $25 to $5,000, and $100 by default. (default 100)
      --no-browser[=true|false]     Print the checkout URL instead of opening it in a browser.
      --parent string               The name or id of the organization to buy compute for.
      --request-id string           A UUID naming this purchase, so rerunning with the same value charges once. Defaults to a new purchase.
      --stop-at-zero[=true|false]   Accepted only with the first purchase, and changes nothing: every balance is bought without refilling it from the card.
  -y, --yes[=true|false]            Charge the card on file without asking.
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

* [chainctl plans](/platform/chainctl/chainctl-docs/chainctl_plans/)	 - Show your organization's plan, limits, and usage.

