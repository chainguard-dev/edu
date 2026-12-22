---
title: "Use stored secrets in Chainguard Checks"
linktitle: "Stored secrets"
description: "Learn how a Chainguard Checks check can call a service with a bearer token from Google Secret Manager, AWS Secrets Manager, or Azure Key Vault, without the token entering the check's VM."
type: "article"
date: 2026-12-22T00:00:00+00:00
lastmod: 2026-12-22T00:00:00+00:00
draft: false
tags: ["Chainguard Checks", "Configuration", "Security"]
images: []
menu:
  docs:
    parent: "checks"
toc: true
weight: 37
---

Some services accept only a long-lived token, such as an API key for a reporting service. A check can use such a token without holding it. You keep the token in your own Google Secret Manager, AWS Secrets Manager, or Azure Key Vault, and Chainguard Checks adds it to the check's requests to one URL that you choose. This page explains how to set up a stored secret, how to limit which pull requests can use it, and how to rotate or revoke it.

If the service is Google Cloud, AWS, Azure, or Chainguard, use a [workload identity](/chainguard/checks/identity-and-trust/) instead, so that there's no long-lived token to store.

## How stored secrets work {#how-stored-secrets-work}

When a check sends an HTTPS request to the secret's host and path, Chainguard Checks does the following, outside the check's VM:

1. It exchanges the check's workload identity token for short-lived credentials from your cloud provider.
1. It reads the secret from your store with those credentials.
1. It adds the secret to the request in an `Authorization: Bearer` header, and sends the request to the service.

The check's code never receives the secret, the workload identity token, or the cloud credentials. Chainguard Checks doesn't store the secret either. It keeps the value in memory for a short time, as described in [Rotate a secret](#rotate-a-secret).

The check does receive the service's response, so if the service repeats the token in a response, the check can read it. Use a stored secret only with a service that you trust not to do that.

## Limit who can use a secret {#limit-who-can-use-a-secret}

{{< alert context="warning" >}}
**By default, a pull request from a fork can use the secret.** Any open pull request that matches the identity's `allow` rules can use it, including one that nobody has reviewed. The pull request's code can't read the secret, but it can send any request it likes to the secret's host and path.
{{< /alert >}}

Before you merge a secret that pull requests can use, limit it in at least one of the following ways:

- **Require an approval.** Set `approval: required` on the identity, as the examples on this page do. Then a check on a pull request into your default branch doesn't start until someone approves the pull request's latest commit, and each new push needs another approval. The reviewer needs write access to the repository, and can't be the pull request's author or the account that pushed the latest commit. If the identity's `ring` names a subring, the reviewer must also be in one of the subring's groups, unless those groups contain no people. A pull request into any other branch can't get the approval, so it can't use the secret.
- **Name the people you trust.** Add a `trust` section to `identities.yaml` on your default branch, and give the identity a `ring` that names a subring. Then only pull requests that those people open can use the secret without an approval. Refer to [Limit which pull requests get an identity](/chainguard/checks/identity-and-trust/#limit-which-pull-requests-get-an-identity).
- **Keep it away from pull requests.** List only `postsubmit` or `cron` runs in the identity's `allow`, so that only code on your default branch can use the secret.

Whichever you choose, store a token that can do only what the check needs.

## Set up a secret {#set-up-a-secret}

You declare secrets in `.chainguard/ci/identities.yaml`, next to your workload identities. The following file lets the `verify` check in `.chainguard/ci/reports.yaml` send a token from Google Secret Manager to `https://api.example.com/v1/reports`:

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

The check names the identity, lists the service's host in `network.egress`, and sends the request without an `Authorization` header:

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

To set up your own secret, do the following:

1. Create the token in your store. Store only the token, with no trailing newline, JSON, or `Bearer` prefix. For example, use `printf '%s' "$TOKEN"` instead of `echo "$TOKEN"` to write the value.
1. Let the identity read the secret, as described for [Google Secret Manager](#google-secret-manager), [AWS Secrets Manager](#aws-secrets-manager), or [Azure Key Vault](#azure-key-vault).
1. Add the secret and the identity to `identities.yaml`, run `chainctl checks validate .`, and merge the change. Chainguard Checks reads definitions from the pull request's base branch, so a secret works only after its definition merges.
1. Add `identity` and the service's host to the check. The check doesn't need to list your cloud provider's hosts, because it never connects to them.

### Secret keys {#secret-keys}

Each entry under the top-level `secrets` key has a name of 1 to 48 lowercase letters, digits, and `-`, starting with a letter. It needs `inject` and exactly one of `gsm`, `asm`, and `akv`:

| Key | Description |
| --- | ----------- |
| `gsm` | Where to read the secret in [Google Secret Manager](#google-secret-manager). |
| `asm` | Where to read the secret in [AWS Secrets Manager](#aws-secrets-manager). |
| `akv` | Where to read the secret in [Azure Key Vault](#azure-key-vault). |
| `inject.http.host` | The service's hostname, in lowercase, such as `api.example.com`. Leave out `https://` and the port. |
| `inject.http.path` | The one path that gets the secret, such as `/v1/reports`. It must match exactly, including case. It can use letters, digits, `.`, `_`, `~`, `-`, and `/`, and can't end with `/` unless it's only `/`. |

The path doesn't include the query string, so `/v1/reports` also matches a request to `/v1/reports?limit=10`. It doesn't match `/v1/reports/` or `/v1/reports/42`.

An identity uses a secret by naming it in `secrets`, and must list the store's `audience` in `audiences`. An identity can use several secrets, but no two of them can have the same host and path. More than one identity can use the same secret, and each needs its own access to it.

### Google Secret Manager {#google-secret-manager}

All of the following keys are required under `gsm`:

| Key | Description |
| --- | ----------- |
| `provider` | The workload identity pool provider's resource name, in the form `projects/[[PROJECT_NUMBER]]/locations/global/workloadIdentityPools/[[POOL]]/providers/[[PROVIDER]]`. |
| `audience` | `https://iam.googleapis.com/` followed by `provider`. |
| `secret` | The secret version, in the form `projects/[[PROJECT]]/secrets/[[SECRET]]/versions/[[VERSION]]`. Use `latest` for the newest version, or a number to pin one. |

To give the identity access, do the following:

1. Add an OIDC provider for Chainguard Checks to a workload identity pool, as described in [Set up the provider](/chainguard/checks/identity-and-trust/#set-up-the-provider). If the same identity also has `gcp` settings, use a different pool for the secret.
1. Grant the identity the Secret Manager Secret Accessor role on the secret. Replace `[[REPOSITORY_ID]]` with your [repository's ID](/chainguard/checks/identity-and-trust/#set-up-the-provider), and `[[IDENTITY]]` with the identity's name:

    ```sh
    gcloud secrets add-iam-policy-binding [[SECRET]] \
      --project=[[PROJECT]] \
      --role=roles/secretmanager.secretAccessor \
      --member="principal://iam.googleapis.com/projects/[[PROJECT_NUMBER]]/locations/global/workloadIdentityPools/[[POOL]]/subject/chainguard:[[REPOSITORY_ID]]:[[IDENTITY]]"
    ```

### AWS Secrets Manager {#aws-secrets-manager}

Use the following keys under `asm`:

| Key | Required | Description |
| --- | -------- | ----------- |
| `role_arn` | Yes | The IAM role that reads the secret. |
| `region` | Yes | The secret's region, in the same partition as the role. |
| `audience` | Yes | An audience that your IAM OIDC provider lists as a client ID. Use one that no other settings in `identities.yaml` use. |
| `secret` | Yes | The secret's name or ARN. To read a secret in another account, use the full ARN. |
| `version_id` | No | The ID of the version to read. |
| `version_stage` | No | The staging label of the version to read. Without `version_id` or `version_stage`, Chainguard Checks reads `AWSCURRENT`. |

To give the identity access, do the following:

1. Add an IAM OIDC provider and create a role that trusts the identity's exact subject and the secret's `audience`, as described in [Use AWS](/chainguard/checks/identity-and-trust/#use-aws). Use a separate role for the secret. A role in any identity's `aws` settings in the same file is refused.
1. Allow the role to call `secretsmanager:GetSecretValue` on the secret. If a customer managed KMS key encrypts the secret, also allow `kms:Decrypt` on the key.

If the identity also has `aws` settings, make sure the role in those settings can't read the secret or assume the secret's role. Otherwise, the check's code could read the secret itself.

The following file reads the token from AWS Secrets Manager:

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

Use the following keys under `akv`:

| Key | Required | Description |
| --- | -------- | ----------- |
| `tenant_id` | Yes | The Microsoft Entra tenant ID, a lowercase GUID. |
| `client_id` | Yes | The client ID of the application or user-assigned managed identity that reads the secret, a lowercase GUID. |
| `audience` | Yes | The audience of its federated identity credential. Use one that no other settings in `identities.yaml` use. |
| `vault` | Yes | The vault's name in lowercase, without `.vault.azure.net`. |
| `secret` | Yes | The secret's name. |
| `version` | No | The version to read, 32 lowercase hexadecimal characters. Without it, Chainguard Checks reads the latest version. |

To give the identity access, do the following:

1. Add a federated identity credential with the issuer `https://issuer.enforce.dev`, the subject `chainguard:[[REPOSITORY_ID]]:[[IDENTITY]]`, and the secret's `audience`. Use a separate application for the secret. An application in any identity's `azure` settings in the same file is refused.
1. Allow it to read the secret, such as with the Key Vault Secrets User role.

Only vaults in the Azure public cloud work. The following file reads the token from Azure Key Vault:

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

## Rotate a secret {#rotate-a-secret}

If the definition doesn't pin a version, add the new version to your store, and later runs use it. If it does pin one, update `identities.yaml` and merge the change.

A running check can keep using the value it already read until Chainguard Checks reads the secret again:

| Store | How long a running check can reuse a value |
| ----- | ----------------------------------------- |
| Google Secret Manager | Until the Google Cloud access token expires, up to an hour by default. |
| AWS Secrets Manager | Up to 15 minutes. |
| Azure Key Vault | Up to 15 minutes, or until the secret expires, if that's sooner. |

Keep the old token valid for at least that long after you add the new one.

## Revoke access {#revoke-access}

To stop checks from using a secret, remove the identity's access to it in your cloud provider, or remove the secret or the identity from `identities.yaml` on the base branch. New runs can't use the secret. A running check loses it the next time Chainguard Checks reads the secret, within the times in [Rotate a secret](#rotate-a-secret).

To cut off access at once, revoke the token in the service that issued it.

## Limits {#limits}

Stored secrets have the following limits:

- Chainguard Checks sends the secret only as a bearer token in the `Authorization` header. You can't use it as an environment variable, a file, a username and password, or a different header.
- Each secret works for one exact host and path, over HTTPS on port 443.
- The value can use only letters, digits, `-`, `.`, `_`, `~`, `+`, and `/`, with optional `=` characters at the end.
- A check can have up to eight requests that use secrets in progress at a time. Further requests get a `503` response.
- `network.egress` must list at least one hostname that allows port 443, and can't limit a hostname to a different port. The same rules apply to [Chainguard hosts](/chainguard/checks/identity-and-trust/#chainguard-hosts).
- A check that uses an identity never writes to a [cache](/chainguard/checks/variations-services-caches/#caches), and reads one only if every run that can write to it can also get the identity.

## Troubleshoot stored secrets {#troubleshoot-stored-secrets}

| Symptom | Cause and fix |
| ------- | ------------- |
| The service answers as if the request had no token, such as with `401`. | The request didn't match, so Chainguard Checks sent it without the secret. Check that the host and path match exactly, that the request uses HTTPS on port 443, and that it doesn't set its own `Authorization` header. A tool that adds a placeholder token also stops Chainguard Checks from adding the secret. |
| The request gets a `503` with `could not resolve a credential for this request`. | Chainguard Checks couldn't read the secret, or its value isn't a valid bearer token. Check the identity's access in your cloud provider, the exact subject and audience, the secret's name and version, and that the value has no trailing newline and isn't JSON. |
| The request gets a `503` with `too many concurrent secret-authenticated requests`. | More than eight requests used secrets at the same time. Send fewer at once. |
| The connection is refused. | The check's `network.egress` doesn't list the service's host. |
| The check's result shows **Waiting for approval of** and a commit. | The identity needs an approval of the pull request's latest commit. Refer to [Limit who can use a secret](#limit-who-can-use-a-secret). |
| The check's result shows **Could not be executed** on the pull request that adds the secret. | The definition isn't on the base branch yet. Merge it first, and then use the identity in a check. |
