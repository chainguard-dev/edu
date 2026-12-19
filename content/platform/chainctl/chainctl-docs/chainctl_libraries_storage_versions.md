---
date: 2026-12-18T12:03:24Z
title: "chainctl libraries storage versions"
slug: chainctl_libraries_storage_versions
url: /platform/chainctl/chainctl-docs/chainctl_libraries_storage_versions/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl libraries storage versions

List the versions of a package your organization uploaded.

### Synopsis

List the live versions of one package your organization uploaded to
Chainguard Libraries, with the identity that pushed each version and when.
Deleted versions are not listed, and a package your organization did not
upload lists none.

ECOSYSTEM is one of go, java, python, javascript or dotnet. NAME is the
package name as the ecosystem spells it, as for "libraries storage delete".
Each row prints the name and version in the form "libraries storage delete"
takes them: the server's normal form, so a Python or NuGet name, or a
version, can differ from how it was pushed. Versions are in the order the
server stores them, character by character, so 1.10 comes before 1.9.

Quote a name or version that holds characters your shell treats specially.
In this command and in "libraries storage delete", put the arguments after
"--" if one starts with "-":

  chainctl libraries storage delete --parent=example.com -- java com.example:app -rc1

Listing needs the ecosystem's list capability, for example
libraries.python.list, bound at the organization itself. The built-in pull
and owner roles hold it.

```
chainctl libraries storage versions ECOSYSTEM NAME [--parent ORG] [--output=json|table] [flags]
```

### Examples

```
  # List the versions of the Python package requests that example.com uploaded
  chainctl libraries storage versions python requests --parent=example.com
  
  # List the versions of an npm package as JSON
  chainctl libraries storage versions javascript @acme/widget --parent=example.com -o json
```

### Options

```
      --parent string   Name or UIDP of the organization that uploaded the package.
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

* [chainctl libraries storage](/platform/chainctl/chainctl-docs/chainctl_libraries_storage/)	 - List, show and delete your organization's uploads in Libraries.

