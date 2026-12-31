---
title: "Use stored secrets in Chainguard Checks"
linktitle: "Stored secrets"
description: "Learn how a Chainguard Checks check can call a service with a bearer token from Google Secret Manager, AWS Secrets Manager, or Azure Key Vault, without the token entering the check's VM."
type: "article"
date: 2026-12-22T00:00:00+00:00
lastmod: 2026-12-31T00:00:00+00:00
draft: false
tags: ["Chainguard Checks", "Configuration", "Security"]
images: []
menu:
  docs:
    parent: "checks"
toc: true
weight: 37
---

Use a stored secret when a check calls a service that needs a long-lived bearer token, such as an API key. You keep the token in your own Google Secret Manager, AWS Secrets Manager, or Azure Key Vault. Chainguard Checks adds it to the check's HTTPS requests to one host, on the path or path prefix that you choose, and never puts it in the check's VM. Only use it with a service that doesn't repeat the token in its responses, because the check can read those.

To call Google Cloud, AWS, Azure, or Chainguard itself, use a [workload identity](/chainguard/checks/identity-and-trust/) instead, so that there's no long-lived token to store.

## Limit who can use a secret {#limit-who-can-use-a-secret}

{{< alert context="warning" >}}
**By default, a pull request from a fork can use the secret.** Any open pull request that matches the identity's `allow` rules can use it, even before review. The pull request's code can't read the secret, but it can send any request that the secret's host and path settings cover.
{{< /alert >}}

Give the token only the permissions the check needs. Before merging the definition, choose at least one way to limit access.

- **Require approval.** Set `approval: required`. For a pull request into the default branch, someone with write access must approve the latest commit before the check starts. Each push needs fresh approval. Neither the author nor the account that pushed the latest commit can approve. If `ring` names a subring whose groups contain people, the reviewer must belong to one of those groups. Pull requests into other branches can't get this approval, so they can't use the secret.
- **Limit access by author.** Define `trust` in the default branch's `identities.yaml` and set the identity's `ring` to a subring. Only authors in that subring can use the secret without approval. Refer to [Limit which pull requests get an identity](/chainguard/checks/identity-and-trust/#limit-which-pull-requests-get-an-identity).
- **Exclude pull requests.** List only `postsubmit` or `cron` in `allow` to limit use to code on the default branch.

## Set up a secret {#set-up-a-secret}

The steps for Google Secret Manager show the whole setup. For AWS or Azure, follow that section for storing the token, merging the definition, and configuring the check.

### Google Secret Manager {#google-secret-manager}

1. Store the reporting service's token in Google Secret Manager. Save just the token, without JSON, a `Bearer` prefix, or a trailing newline. Use `printf '%s' "$TOKEN"` to write the value.

1. [Set up an OIDC provider](/chainguard/checks/identity-and-trust/#set-up-the-provider) for Chainguard Checks in a workload identity pool. If the identity also uses `gcp` settings, use a separate pool for the secret.

1. Grant the identity the Secret Manager Secret Accessor role on this secret. Use your [repository ID](/chainguard/checks/identity-and-trust/#set-up-the-provider) and the identity name (`reporting-api` in this example).

    ```sh
    gcloud secrets add-iam-policy-binding [[SECRET]] \
      --project=[[PROJECT]] \
      --role=roles/secretmanager.secretAccessor \
      --member="principal://iam.googleapis.com/projects/[[PROJECT_NUMBER]]/locations/global/workloadIdentityPools/[[POOL]]/subject/chainguard:[[REPOSITORY_ID]]:[[IDENTITY]]"
    ```

1. In `.chainguard/ci/identities.yaml`, name the provider, its audience, and the secret version under `gsm`. Set `audience` to `https://iam.googleapis.com/` followed by the `provider` value. Use `latest` for the newest version or a version number to pin it. The identity below lets the `verify` check use the token at `https://api.example.com/v1/reports`.

```yaml {title=".chainguard/ci/identities.yaml"}
version: 1
secrets:
  reporting-api-token:
    gsm:
      provider: projects/123456789012/locations/global/workloadIdentityPools/checks/providers/checks
      audience: https://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/checks/providers/checks
      secret: projects/example-project/secrets/reporting-api-token/versions/latest
    inject:
      http:
        host: api.example.com
        path: /v1/reports
identities:
  reporting-api:
    description: Read reports from the reporting API.
    checks:
      - reports.checks.verify
    audiences:
      - https://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/checks/providers/checks
    secrets: [reporting-api-token]
    approval: required
    allow:
      - run: presubmit
        target_ref: refs/heads/main
```

With the definition in place, finish the setup.

1. Run `chainctl checks validate .`.
1. Merge the definition into the base branch. A check can use the secret only after the definition merges.
1. Configure the check as shown below. Name the identity and list the service's host in `network.egress`. You can leave out the cloud provider's hosts. Send the request without an `Authorization` header.

```yaml {title=".chainguard/ci/reports.yaml"}
version: 1
environment:
  packages: [curl, jq]
checks:
  verify:
    identity: reporting-api
    script: |
      set -eu
      curl -sS --fail-with-body --output reports.json https://api.example.com/v1/reports
      jq -e 'length > 0' reports.json
    network:
      egress: [api.example.com]
```

### AWS Secrets Manager {#aws-secrets-manager}

1. [Set up an IAM OIDC provider](/chainguard/checks/identity-and-trust/#use-aws). Its client IDs must include the audience you choose for this secret. Choose an audience that no other settings in `identities.yaml` use.
1. Create a separate role that trusts the identity's exact subject and the secret's audience. No identity in the file can use this role in its `aws` settings.
1. Grant the role `secretsmanager:GetSecretValue` on the secret. If a customer managed KMS key encrypts the secret, also grant `kms:Decrypt` on the key.
1. If the identity also has `aws` settings, make sure the role in those settings can't read the secret or assume the secret's role. Otherwise, the check's code could read the secret itself.
1. Define the secret under `asm` with the following keys, and merge the definition. Then configure the check as in the [Google example](#google-secret-manager).

| Key | Required | Description |
| --- | -------- | ----------- |
| `role_arn` | Yes | The IAM role that reads the secret. |
| `region` | Yes | The secret's region, in the same partition as the role. |
| `audience` | Yes | An audience that your IAM OIDC provider lists as a client ID. |
| `secret` | Yes | The secret's name or ARN. To read a secret in another account, use the full ARN. |
| `version_id` | No | The ID of the version to read. |
| `version_stage` | No | The staging label of the version to read. Without `version_id` or `version_stage`, Chainguard Checks reads `AWSCURRENT`. |

```yaml {title=".chainguard/ci/identities.yaml"}
version: 1
secrets:
  reporting-api-token:
    asm:
      role_arn: arn:aws:iam::123456789012:role/chainguard-checks-secrets
      region: us-east-1
      audience: https://checks.example.com/secrets
      secret: arn:aws:secretsmanager:us-east-1:123456789012:secret:reporting-api-token-AbCdEf
    inject:
      http:
        host: api.example.com
        path: /v1/reports
identities:
  reporting-api:
    description: Read reports from the reporting API.
    checks:
      - reports.checks.verify
    audiences: ["https://checks.example.com/secrets"]
    secrets: [reporting-api-token]
    approval: required
    allow:
      - run: presubmit
        target_ref: refs/heads/main
```

### Azure Key Vault {#azure-key-vault}

1. Choose a vault in the Azure public cloud.
1. Add a federated identity credential to a separate application for the secret. Use issuer `https://issuer.enforce.dev`, subject `chainguard:[[REPOSITORY_ID]]:[[IDENTITY]]`, and an audience that no other settings in `identities.yaml` use.
1. Grant the application access to read the secret, for example with the Key Vault Secrets User role. No identity in the file can use this application in its `azure` settings.
1. If the identity also has `azure` settings, make sure the application in those settings can't manage access to the vault. Otherwise, the check's code could let someone else read the secret.
1. Define the secret under `akv` with the following keys, and merge the definition. Then configure the check as in the [Google example](#google-secret-manager).

| Key | Required | Description |
| --- | -------- | ----------- |
| `tenant_id` | Yes | The Microsoft Entra tenant ID, a lowercase GUID. |
| `client_id` | Yes | The client ID of the application or user-assigned managed identity that reads the secret, a lowercase GUID. |
| `audience` | Yes | The audience of its federated identity credential. |
| `vault` | Yes | The vault's name in lowercase, without `.vault.azure.net`. |
| `secret` | Yes | The secret's name. |
| `version` | No | The version to read, 32 lowercase hexadecimal characters. Without it, Chainguard Checks reads the latest version. |

```yaml {title=".chainguard/ci/identities.yaml"}
version: 1
secrets:
  reporting-api-token:
    akv:
      tenant_id: 00000000-0000-0000-0000-000000000000
      client_id: 11111111-1111-1111-1111-111111111111
      audience: api://checks-key-vault
      vault: example-vault
      secret: reporting-api-token
    inject:
      http:
        host: api.example.com
        path: /v1/reports
identities:
  reporting-api:
    description: Read reports from the reporting API.
    checks:
      - reports.checks.verify
    audiences: ["api://checks-key-vault"]
    secrets: [reporting-api-token]
    approval: required
    allow:
      - run: presubmit
        target_ref: refs/heads/main
```

## How stored secrets work {#how-stored-secrets-work}

Outside the check's VM, Chainguard Checks exchanges the workload identity token for short-lived cloud credentials. It uses them to read the secret and adds it to the request as an `Authorization: Bearer` header. It keeps the value briefly in memory.

### Secret keys {#secret-keys}

Name each secret with 1 to 48 lowercase letters, digits, or hyphens, starting with a letter. Specify one store (`gsm`, `asm`, or `akv`) and the following fields under `inject.http`. Set `host` and exactly one of `path` and `path_prefix`.

- `host` is the lowercase hostname without a scheme or port.
- `path` matches exactly, including case, and ignores the query string. It accepts letters, digits, `.`, `_`, `~`, `-`, and `/`. Only the root path can end in `/`. For example, `/v1/reports` matches `/v1/reports?limit=10`, but not `/v1/reports/42`.
- `path_prefix` matches a path and every path under it. Refer to [Use a secret on every path under a prefix](#path-prefixes).

List the secret in the identity's `secrets` and its audience in `audiences`. Each identity needs access to every secret it lists. Within one identity, two secrets can't cover the same path on a host, so a prefix can't include another secret's path or prefix.

### Use a secret on every path under a prefix {#path-prefixes}

If a service puts an ID or a key in the path, set `path_prefix` instead of `path`:

```yaml
inject:
  http:
    host: api.example.com
    path_prefix: /v1/reports
```

This prefix matches `/v1/reports` and every path under it, such as `/v1/reports/42`, but not `/v1/reports-archive`. The check can use the token on all of those paths, so choose the narrowest prefix that works.

A prefix accepts the same characters as `path`, but can't be `/` or end in `/`. Matching is case-sensitive and ignores the query string. Chainguard Checks sends a request without the token if its path contains a percent escape such as `%2F`, a `.` or `..` segment, a repeated slash, `;`, or `\`.

To validate a file that uses `path_prefix`, you need `chainctl` 0.2.435 or later.

## Rotate a secret {#rotate-a-secret}

Add a new version to your store for later runs. If you pinned the version, update `identities.yaml` and merge it. Keep the old token valid while running checks can reuse it.

| Store | How long a running check can reuse the old value |
| --- | --- |
| Google Secret Manager | Until the Google Cloud access token expires (up to an hour by default). |
| AWS Secrets Manager | Up to 15 minutes. |
| Azure Key Vault | Up to 15 minutes or until the secret expires, whichever comes first. |

## Revoke access {#revoke-access}

Remove the identity's cloud access, or remove the secret or identity from the base branch's `identities.yaml`. This blocks new runs. Running checks lose access at the next secret read, within the [rotation times](#rotate-a-secret). For immediate revocation, revoke the token at the issuing service.

## Limits {#limits}

Bearer tokens can contain letters, digits, `-`, `.`, `_`, `~`, `+`, and `/`, with optional `=` characters at the end. Each secret works for one host, on one path or path prefix, over HTTPS on port 443. You can't use it as an environment variable, a file, a username and password, or in a different header.

The check's `network.egress` must allow port 443 for at least one hostname and can't restrict a hostname to another port. The same rules apply to [Chainguard hosts](/chainguard/checks/identity-and-trust/#chainguard-hosts).

Checks with an identity never write to a [cache](/chainguard/checks/variations-services-caches/#caches). They can read one only if every run that can write to it can get the identity.

## Troubleshoot stored secrets {#troubleshoot-stored-secrets}

| Symptom | What to check |
| --- | --- |
| The service responds as if no token was sent (for example, `401`). | Check the host, path, and port. With `path_prefix`, also check the [rules for request paths](#path-prefixes). Remove any `Authorization` header your tool sends. |
| `503` with `could not resolve a credential for this request` | Check cloud permissions, subject, audience, secret name, version, and token format. |
| `503` with `too many concurrent secret-authenticated requests` | Limit concurrent requests that use secrets to eight per check. |
| Connection refused | Add the service's host to `network.egress`. |
| **Waiting for approval of** a commit | [Get approval](#limit-who-can-use-a-secret) for the latest commit. |
| **Could not be executed** on the pull request adding the secret | Merge the definition before using it. |
