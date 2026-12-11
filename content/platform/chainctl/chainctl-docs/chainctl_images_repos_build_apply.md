---
date: 2026-12-10T11:40:57Z
title: "chainctl images repos build apply"
slug: chainctl_images_repos_build_apply
url: /platform/chainctl/chainctl-docs/chainctl_images_repos_build_apply/
draft: false
tags: ["chainctl", "Reference", "Product"]
images: []
type: "article"
toc: true
---
## chainctl images repos build apply

Apply a build config

### Synopsis


Apply a pre-written YAML configuration file, custom certificates, and/or runtime repositories to customize one or more Chainguard images.

You can use Custom Assembly to customize any image you are entitled to by
adding packages from Chainguard's repository, setting environment variables,
adding OCI annotations, customizing user accounts and groups, or including
custom certificates. The customized image is built automatically without
requiring you to fork images or maintain custom build pipelines.

This command applies Custom Assembly configurations without opening an interactive
editor. Use this for automated workflows, CI/CD pipelines, or when you have
configuration files managed in version control.

You can create variants by choosing to save the customized configuration as a
new repository instead of modifying the existing one (single-repo only).

How it works:

You can customize the image by providing configuration through a YAML file,
certificates, runtime repositories, or any combination.

At least one of --file, --with-certificates, --with-runtime-repositories, or
--with-runtime-keys must be provided. When --file is used alone, the YAML
configuration from the file is applied as-is. When only flags are used, only
those values will be applied to the image. When multiple inputs are provided,
they are merged together.

The command validates the resulting configuration and displays a diff comparing
it to the current repository configuration (or an empty baseline for new
repositories). After reviewing the diff, you confirm the changes. The command
then updates the repository configuration and starts a custom build automatically.

Batch mode:

Apply the same config to multiple repos by passing --repo multiple times, or by using a wildcard pattern. Supported syntax: * matches any string, ? matches a single character, [abc] matches a character class:

  - --repo=nginx --repo=redis   Target explicit repos
  - --repo="nginx*"             Match repos whose name starts with "nginx"
  - --repo="*"                  Match all repos under the group
  - --repo="*fips*"             Match repos containing "fips" in the name

In batch mode the command shows per-repo diffs, then asks for a single confirmation before applying all matched repos in parallel (up to 10 concurrent). Results are printed as a summary at the end. --save-as is not available in batch mode.

Dry-run mode:

Pass --dry-run to preview changes without applying them. No confirmation is requested and no changes are made. Exits with a non-zero code if changes would be applied, suitable for CI drift detection.

Customizable sections:

  contents.packages
    Add additional packages to install in the image (e.g., development tools,
    utilities). Packages must be available in Chainguard's package repository.
    Package names may include the {{major}} and {{minor}} template tokens,
    which expand to the corresponding components of the base image's main
    package version at build time. For example, "py{{major}}.{{minor}}-cryptography"
    becomes "py3.13-cryptography" on an image whose main package is
    python-3.13, and tracks the base image as its version moves.

  contents.exclude
    Remove packages from the image by exact package name. Exclusions apply
    before contents.packages, so excluding a package and adding another in
    contents.packages replaces one with the other. Entries are package names
    only: no wildcards or version constraints.
    NOTE: This is an experimental feature that must be enabled for your
    organization. Contact your Customer Success Team.

  contents.runtime_repositories
    Add APK repositories to /etc/apk/repositories in the image for runtime
    package installation. When set, these replace the default virtualapk.cgr.dev
    repositories. Must be HTTPS URLs.

  contents.runtime_keyring
    Trust additional APK signing public keys for the runtime repositories
    (e.g., a re-signing mirror). Each entry has a name and a PEM PUBLIC KEY
    content; the key is written to /etc/apk/keys under its name, which must
    match the filename referenced by the repository's APKINDEX signature
    (.SIGN.RSA256.\<name>). Keys can also be loaded from files using the
    --with-runtime-keys flag.

  environment
    Set environment variables that will be available in the image. Variables
    with the 'CHAINGUARD_' or 'GUARDED_' prefix are reserved and cannot be
    used.

  annotations
    Add custom OCI annotations to the image for tracking build information,
    compliance, or metadata. Keys with the 'dev.chainguard' prefix are reserved
    and cannot be used.

  accounts
    Customize image users and groups. You can define custom users with specific
    UIDs/GIDs, home directories, and group memberships. You can also specify
    which user the image should run as.

  certificates
    Provide custom certificates that will be merged with the default certificate
    bundle in the image. This is useful for adding internal CA certificates.
    Certificates can be defined in the YAML manifest or loaded from files using
    the --with-certificates flag (can be specified multiple times). Both methods
    can be combined and all certificates are merged together.
    NOTE: This is a Beta feature that requires enrollment. Contact your Customer
    Success Team to enable this feature.

  guarded_entrypoint
    Set to true to wrap the image entrypoint with /usr/bin/guarded-entrypoint
    when the image is rebuilt. At container start the wrapper replaces each
    environment value written as a secret reference (cg+BACKEND://REF, for
    example cg+gsm://projects/acme/secrets/db/versions/latest) with the
    secret, runs any preflight checks, and then starts the app.
    preflight, fail_mode, command_override, and truststore require
    guarded_entrypoint: true in the same manifest.
    NOTE: Guarded Entrypoint, including preflight, fail_mode,
    command_override, and truststore, is a Beta feature. Contact Chainguard
    customer support to get access.

  preflight
    Readiness checks the wrapper runs before starting the app, up to 32. Each
    entry sets exactly one of tcp (a host:port to dial) or path (a file that
    must exist), and optionally timeout (default 30s), interval (default
    500ms), and on_failure: fail (the default; the container does not start)
    or continue (the failure is logged). tcp and path expand ${VAR} from the
    resolved environment and cannot contain ',' or '='.

  fail_mode
    What the wrapper does when a secret reference cannot be resolved: closed
    (the default) stops the container; open logs the failure and starts the
    app anyway.

  command_override
    What the wrapper starts after preparing the environment. In default mode
    it runs command only when it receives no arguments at all (the image has
    no ENTRYPOINT or CMD and none are passed at run time), and otherwise runs
    the arguments it received; prepend runs command followed by those
    arguments; override runs command and drops them. prepend and override
    require a command. Each command entry expands ${VAR} from the resolved
    environment; an unset ${VAR} stops the container instead of expanding
    to empty. Write $$ for a literal $, for example $${PORT:-8080} to leave
    ${PORT:-8080} for a shell. The command is stored in the image config,
    which anyone who can pull the image can read, so never write a secret
    into it; set it in environment as a cg+BACKEND://REF reference. An
    expanded ${VAR} is visible in the process's command line, so prefer an
    app that reads the secret from its environment.

  truststore
    Java truststores the wrapper writes before the app starts, so a JVM can
    trust a private CA. Each entry has sources (absolute paths of PEM files,
    or directories of PEM files), an output file (absolute, with no
    whitespace or quotes), and optional system (default true: start from the
    image's own certificates), password_env (the name of a variable holding
    the store's password, which can be a cg+ reference), and format (jks, the
    default). Requires guarded_entrypoint. At most one entry may use jks.

  guarded_components
    Turn the sync of the image's memory-safe sibling on or off with
    enabled: true or enabled: false. If your organization is enrolled in
    tag-based Custom Assembly, you can also set the switch in an overlay
    that you attach to repos. See "chainctl images overlays --help".
    NOTE: This is an experimental feature that must be enabled for your
    organization. Contact your Customer Success Team.

Notice: Customer shall not provide Chainguard any personal data (or similarly regulated data)
as part of the Custom Assembly tool, other than the personal data that Chainguard collects in
the ordinary course of business, as further detailed in its
[Privacy Notice](https://www.chainguard.dev/legal/privacy-notice).

```
chainctl images repos build apply [flags]
```

### Examples

```

# Apply configuration from a file (interactive repo selection)
chainctl images repos build apply --file=config.yaml

# Apply to a specific repository
chainctl images repos build apply --repo=my-custom-python --file=config.yaml

# Apply and save as a new repository
chainctl images repos build apply --repo=my-custom-python --file=config.yaml --save-as=my-new-python

# Apply with automatic confirmation (for CI/CD)
chainctl images repos build apply --repo=my-custom-python --file=config.yaml --yes

# Add only custom certificates (no config file needed)
chainctl images repos build apply --repo=my-custom-python --with-certificates=ca1.pem --with-certificates=ca2.pem

# Set custom runtime APK repositories (replaces default virtualapk.cgr.dev)
chainctl images repos build apply --repo=my-custom-python --with-runtime-repositories=https://apk-mirror.example.com/chainguard

# Set multiple runtime repositories
chainctl images repos build apply --repo=my-custom-python --with-runtime-repositories=https://apk-mirror.example.com/chainguard,https://apk-mirror.example.com/extras

# Add custom certificates alongside a config file
chainctl images repos build apply --repo=my-custom-python --file=config.yaml --with-certificates=ca1.pem --with-certificates=ca2.pem

# Replace a package: remove it by exact name and add another in its place
# (exclude applies before packages):
#
#   contents:
#     exclude:
#       - openssl
#     packages:
#       - libressl
chainctl images repos build apply --repo=my-custom-python --file=config.yaml

# Apply to all repos under a group (batch mode)
chainctl images repos build apply --parent=my-org --repo="*" --file=config.yaml

# Apply to repos matching a wildcard pattern (batch mode)
chainctl images repos build apply --parent=my-org --repo="nginx*" --file=config.yaml

# Apply to multiple explicit repos (batch mode)
chainctl images repos build apply --repo=nginx --repo=nginx-fips --file=config.yaml

# Batch apply with automatic confirmation (for CI/CD)
chainctl images repos build apply --parent=my-org --repo="*" --file=config.yaml --yes

# Dry-run: preview changes without applying (exits 1 if diff detected)
chainctl images repos build apply --repo=my-custom-python --file=config.yaml --dry-run

# Dry-run across all repos (useful for CI drift detection)
chainctl images repos build apply --parent=my-org --repo="*" --file=config.yaml --dry-run

```

### Options

```
      --dry-run[=true|false]                Print the diff without applying changes. Exits with a non-zero code if changes would be made.
  -f, --file string                         The name of the file containing the build config.
      --parent string                       The name or id of the parent location to apply build config. Defaults to the default.group config value (env: CHAINGUARD_DEFAULT_GROUP).
      --repo stringArray                    The name or id of the repo to apply build config. Supports wildcards (*, ?, [abc]). Can be specified multiple times.
      --save-as string                      Create a new repo with the edited configuration instead of updating the existing one.
      --with-certificates strings           Comma separated list of files to read the custom certificates from.
      --with-runtime-keys strings           Comma separated list of files to read customer APK signing public keys from. Each file becomes a key in /etc/apk/keys named after the file's basename, which must match the filename referenced by the repository's APKINDEX signature (.SIGN.RSA256.<name>).
      --with-runtime-repositories strings   Comma separated list of runtime APK repository URLs to write to /etc/apk/repositories in the image.
  -y, --yes[=true|false]                    Automatic yes to prompts; assume "yes" as answer to all prompts and run non-interactively.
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

* [chainctl images repos build](/platform/chainctl/chainctl-docs/chainctl_images_repos_build/)	 - Manage custom image builds

