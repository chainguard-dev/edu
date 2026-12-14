---
date: 2026-12-11T22:23:17Z
title: "chainctl iam identity-providers"
slug: chainctl_iam_identity-providers
url: /platform/chainctl/chainctl-docs/chainctl_iam_identity-providers/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl iam identity-providers

customer managed identity provider management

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

* [chainctl iam](/platform/chainctl/chainctl-docs/chainctl_iam/)	 - IAM related commands for the Chainguard platform.
* [chainctl iam identity-providers create](/platform/chainctl/chainctl-docs/chainctl_iam_identity-providers_create/)	 - Create an identity provider
* [chainctl iam identity-providers delete](/platform/chainctl/chainctl-docs/chainctl_iam_identity-providers_delete/)	 - Delete an identity provider.
* [chainctl iam identity-providers describe](/platform/chainctl/chainctl-docs/chainctl_iam_identity-providers_describe/)	 - Describe an identity provider.
* [chainctl iam identity-providers group-mappings](/platform/chainctl/chainctl-docs/chainctl_iam_identity-providers_group-mappings/)	 - Manage IdP group-to-role mappings for an identity provider.
* [chainctl iam identity-providers list](/platform/chainctl/chainctl-docs/chainctl_iam_identity-providers_list/)	 - List identity providers.
* [chainctl iam identity-providers reset-correlation-rule](/platform/chainctl/chainctl-docs/chainctl_iam_identity-providers_reset-correlation-rule/)	 - Change an identity provider's correlation rule, unlinking its SCIM-provisioned users.
* [chainctl iam identity-providers scim](/platform/chainctl/chainctl-docs/chainctl_iam_identity-providers_scim/)	 - Manage SCIM provisioning for an identity provider.
* [chainctl iam identity-providers update](/platform/chainctl/chainctl-docs/chainctl_iam_identity-providers_update/)	 - Update an identity provider

