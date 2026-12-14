---
date: 2026-12-11T22:23:17Z
title: "chainctl libraries policy create"
slug: chainctl_libraries_policy_create
url: /platform/chainctl/chainctl-docs/chainctl_libraries_policy_create/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries policy create

Create a custom Libraries policy.

### Synopsis

Create a CUSTOM Libraries policy for an organization, folder or repository.

A policy configures the gates applied when your organization pulls packages.
Use --cooldown-days to quarantine newly published versions for N days (0
disables the cooldown, 1-30 sets an explicit window, omit to inherit the
system default), --block to always deny a package, and --allow to let a
package override the cooldown and/or malware gates. The cooldown takes effect
only when upstream fallback is enabled for the ecosystem.

Packages are identified by their package URL (purl). The purl namespace
selects the ecosystem, so the same --block and --allow flags work for .NET, Go, Java, JavaScript, and Python:

```
.NET (NuGet)       pkg:nuget/<name>
Go (modules)       pkg:golang/<module-path>
Java (Maven)       pkg:maven/<group>/<artifact>
JavaScript (npm)   pkg:npm/<name>
                   pkg:npm/%40<scope>/<name>   (scoped packages)
Python (PyPI)      pkg:pypi/<name>
```

Append a version with @ to scope an entry to a single version (for example
pkg:npm/lodash@4.17.20); omit the version to match every version of the
package. --block and --allow are repeatable, so a single policy may list many
packages across ecosystems.

A newly created policy is inactive: activate it for an ecosystem with
"chainctl libraries policy enable".

Deprecated: it is being replaced by "chainctl policy enable --policy=cooldown --mode=MODE --resource-type=ECOSYSTEM --param=days=N" for --cooldown-days=N, "chainctl policy binding delete BINDING_ID" for --cooldown-days=0, "chainctl policy enable --policy=blocklist --mode=MODE --resource-type=ECOSYSTEM --param=blocked_purls=ALL_PURLS" for --block, "chainctl policy override create --policy=POLICY --resource-type=ECOSYSTEM --artifact-id=PURL --reason=REASON" for --allow. ECOSYSTEM is one of DotNet, Go, Java, Javascript, Python. MODE is ENFORCE or DRY_RUN, which replaces PREVIEW. Keep using it until Chainguard announces that your organization has moved to the policies API.

```
chainctl libraries policy create --name NAME [--parent ORGANIZATION_NAME | ORGANIZATION_ID | FOLDER_NAME | FOLDER_ID] [--cooldown-days N] [--block ...] [--allow ...] [flags]
```

### Examples

```
  # Block a specific package and apply a 14-day cooldown (Python / PyPI)
  chainctl libraries policy create --name=trusted --parent=example.com \
  --cooldown-days=14 --block=purl=pkg:pypi/evil
  
  # Block specific packages across ecosystems (repeat --block per package)
  chainctl libraries policy create --name=blocklist --parent=example.com \
  --block=purl=pkg:pypi/evil \
  --block=purl=pkg:npm/left-pad \
  --block=purl=pkg:maven/com.example/bad-lib
  
  # Block a single version, leaving other versions of the package allowed
  chainctl libraries policy create --name=pin --parent=example.com \
  --block=purl=pkg:npm/lodash@4.17.20
  
  # Allow a package to override the malware gate (justification required)
  chainctl libraries policy create --name=trusted --parent=example.com \
  --allow=purl=pkg:pypi/requests,override-malware=true,justification="vetted internally"
  
  # Allow a Java package to skip the cooldown window
  chainctl libraries policy create --name=trusted --parent=example.com \
  --allow=purl=pkg:maven/org.apache.commons/commons-lang3,override-cooldown=true
  
  # Create a policy for the repository prod in example.com
  chainctl libraries policy create --name=prod-cooldown --parent=example.com/prod \
  --cooldown-days=7
```

### Options

```
      --allow stringArray     A package permitted to override gates, as comma-separated key=value pairs: purl=<package-url>[,override-cooldown=true][,override-malware=true][,justification="..."]. justification is required with override-malware. Repeatable.
      --block stringArray     A package to always deny, as purl=<package-url>. The purl namespace selects the ecosystem (pkg:nuget/<name>, pkg:golang/<module-path>, pkg:maven/<group>/<artifact>, pkg:npm/<name>, pkg:pypi/<name>); append @<version> to block a single version. Repeatable.
      --cooldown-days int32   The cooldown window in days (0 disables, 1-30 explicit, omit to inherit the default). (default -1)
      --description string    The description of the policy.
      --name string           The name of the policy.
      --parent string         The name, path or id of the organization, folder or repository to scope the policy to. Name a repository with ORG/REPO.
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

* [chainctl libraries policy](/platform/chainctl/chainctl-docs/chainctl_libraries_policy/)	 - Manage Libraries policies.

