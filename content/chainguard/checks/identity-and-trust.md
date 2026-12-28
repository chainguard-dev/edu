---
title: "Workload identities and trust in Chainguard Checks"
linktitle: "Identities and trust"
description: "Learn how a Chainguard Checks check gets short-lived Google Cloud, AWS, Azure, Chainguard, or GitHub credentials through a workload identity, how to limit which pull requests get one, and how to revoke access."
type: "article"
date: 2026-10-12T00:00:00+00:00
lastmod: 2026-12-23T00:00:00+00:00
draft: false
tags: ["Chainguard Checks", "Configuration", "Security"]
images: []
menu:
  docs:
    parent: "checks"
toc: true
weight: 35
---

A check that must authenticate to Google Cloud, AWS, Azure, Chainguard, or GitHub, such as to read a Cloud Storage bucket or to pull private images from `cgr.dev`, can use a *workload identity*: short-lived credentials that Chainguard Checks gives the check while it runs. This page explains how workload identities work, how to declare and set one up, how to limit which pull requests get one, and how to revoke access.

## How workload identities work {#how-workload-identities-work}

A check's VM holds no long-lived credentials. When a check uses a workload identity, Chainguard Checks issues the check an OpenID Connect (OIDC) token that lasts five minutes, renews the token while the check runs, and keeps the real credentials outside the VM:

| Provider | What the check's VM holds |
| --- | --- |
| Google Cloud | `GOOGLE_APPLICATION_CREDENTIALS`, set to `/run/chainguard/identities/[[IDENTITY]]/adc.json`, a credential configuration that Google Cloud client libraries use without further setup. The tokens that code in the VM can read are sealed stand-ins. Chainguard Checks swaps in the real tokens only on requests to `sts.googleapis.com` and other `googleapis.com` subdomains, such as `storage.googleapis.com`. |
| AWS | `AWS_WEB_IDENTITY_TOKEN_FILE`, `AWS_ROLE_ARN`, `AWS_ROLE_SESSION_NAME`, `AWS_REGION`, and `AWS_STS_REGIONAL_ENDPOINTS`, which AWS SDKs and the AWS CLI use without further setup. The token file holds a sealed stand-in. After the check exchanges it with AWS STS, the VM holds a placeholder secret key and a sealed session token, and Chainguard Checks signs each request to `amazonaws.com` and `api.aws` subdomains with the real credentials. It doesn't sign requests to endpoints that you run under those domains, such as API Gateway APIs, load balancers, and EC2 instances. Refer to [Use AWS](#use-aws). |
| Azure | `AZURE_FEDERATED_TOKEN_FILE`, `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_AUTHORITY_HOST`, which the workload identity credential in Azure SDKs uses. The token file holds a sealed stand-in, and Chainguard Checks swaps in the real token only when the check signs in at `login.microsoftonline.com`. The check can get access tokens for Azure Resource Manager, Azure Container Registry, and Azure Kubernetes Service (AKS) clusters that use Microsoft Entra authentication. Refer to [Use Azure](#use-azure). |
| Chainguard | Nothing. Chainguard Checks adds a credential to the check's requests to each Chainguard host the identity lists, so the check doesn't sign in or need a credential file. |

Code in the check can't read the real tokens, but it can use them: each request it sends to those hosts carries the identity's access. If that access lets the code create a credential, such as a Google Cloud service account key, that credential works outside the check until you delete it. Grant each identity only the access its checks need.

What code can use depends on where it runs:

| Where code runs | Credentials it can use |
| --- | --- |
| A check on a pull request | The identity the check names, if `identities.yaml` on the pull request's base branch allows it for that check and branch. If your default branch has a [`trust` section](#limit-which-pull-requests-get-an-identity), the pull request must also reach the identity's ring, or [get an approval](#when-a-pull-request-doesnt-get-an-identity). |
| A check after a change merges | The identity the check names, if `identities.yaml` on your default branch allows it for that check and branch. |
| A Chainguard Workspaces session, including the checks that `run-ci` runs in it | The session's own credentials, as described in [Manage Chainguard Workspaces session credentials](/chainguard/workspaces/credentials/). Sessions don't get workload identities, so [`run-ci`](/chainguard/checks/run-checks/) skips checks that use one. |

## Declare an identity

You declare workload identities in `.chainguard/ci/identities.yaml`, which works with either [file layout](/chainguard/checks/configuration/#file-layouts). The file has the following top-level keys:

| Key | Required | Description |
| --- | --- | --- |
| `version` | Yes | The format version. Must be `1`. |
| `identities` | Yes | A map from each identity's name to its definition. Refer to [Identity keys](#identity-keys). |
| `secrets` | No | Bearer tokens that Chainguard Checks reads from your own secret store and adds to a check's requests. Refer to [Use stored secrets](/chainguard/checks/stored-secrets/). |
| `trust` | No | Which pull requests get identities, decided by who opened them. Refer to [Limit which pull requests get an identity](#limit-which-pull-requests-get-an-identity). |

Chainguard Checks refuses keys it doesn't recognize. To check the file before you merge it, run `chainctl checks validate .`, as described in [Validate your configuration offline](/chainguard/checks/run-checks/#validate-your-configuration-offline).

The following file declares an identity named `gcs-read` that the `integration` check in `.chainguard/ci.yaml` can use on pull requests into `main`:

```yaml {title=".chainguard/ci/identities.yaml"}
version: 1
identities:
  gcs-read:
    description: Read test fixtures from Cloud Storage.
    checks:
      - ci.checks.integration
    audiences:
      - https://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/checks/providers/checks
    gcp:
      provider: projects/123456789012/locations/global/workloadIdentityPools/checks/providers/checks
      audience: https://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/checks/providers/checks
    allow:
      - run: presubmit
        target_ref: refs/heads/main
```

A check uses an identity by naming it with `identity`. For a Google Cloud identity, the check's `network.egress` must list `sts.googleapis.com`, where client libraries exchange the identity's token, and each Google API host the check calls:

```yaml {title=".chainguard/ci.yaml"}
version: 1
environment:
  packages: [go]
checks:
  integration:
    cmd: go test -tags=integration ./...
    identity: gcs-read
    network:
      egress:
        - proxy.golang.org
        - sum.golang.org
        - sts.googleapis.com
        - storage.googleapis.com
```

Merge an identity's definition before you use it. Chainguard Checks reads definitions from the base branch, so on the pull request that adds `gcs-read`, the `integration` check can't get the identity and fails.

A check that uses an identity can't set `GOOGLE_APPLICATION_CREDENTIALS` in its `vars` or in its environment's `vars`. If it does, the whole run fails.

### Identity keys {#identity-keys}

Each identity has the following keys:

| Key | Required | Description |
| --- | --- | --- |
| `description` | No | A description of the identity. |
| `checks` | Yes | A list of selectors for the checks that can use the identity. |
| `audiences` | Unless the identity has only `github` | A list of the audiences that the identity's tokens can carry. It must include `gcp.audience`, `aws.audience`, `azure.audience`, and each Chainguard host's `exchange_audience`. |
| `allow` | Yes | A list of the runs that can get the identity. |
| `gcp` | No | Google Cloud settings, both required: `provider`, the workload identity pool provider's resource name, in the form `projects/[[PROJECT_NUMBER]]/locations/global/workloadIdentityPools/[[POOL]]/providers/[[PROVIDER]]`, and `audience`, an audience that the provider accepts. |
| `aws` | No | AWS settings, all required: `role_arn`, the IAM role that the check assumes, in the form `arn:aws:iam::[[ACCOUNT]]:role/[[NAME]]` or `arn:aws-us-gov:iam::[[ACCOUNT]]:role/[[NAME]]`; `region`, the region that the check's AWS clients use, in the role's partition; and `audience`, an audience that the role's IAM OIDC provider lists as a client ID. Refer to [Use AWS](#use-aws). |
| `azure` | No | Azure settings, all required: `tenant_id` and `client_id`, the Microsoft Entra tenant ID and application (client) ID, each a lowercase GUID, and `audience`, the audience of the application's federated identity credential. Refer to [Use Azure](#use-azure). |
| `chainguard` | No | A map from each Chainguard host to its settings. Refer to [Chainguard hosts](#chainguard-hosts). |
| `github` | No | GitHub settings, under `sts`: `url`, which is `https://octo-sts.dev`, `policy`, the name of an Octo STS trust policy, and optionally `repository`, another repository to reach, in the form `[[OWNER]]/[[NAME]]`. Refer to [Use GitHub](#use-github). |
| `secrets` | No | A list of the names of the [stored secrets](/chainguard/checks/stored-secrets/) that the identity can use. |
| `approval` | No | Set it to `required` so that a pull request gets the identity only after someone approves its latest commit. The default is `untrusted`. Refer to [Limit who can use a secret](/chainguard/checks/stored-secrets/#limit-who-can-use-a-secret), which describes who can approve. |
| `ring` | With a `trust` section | Which pull requests get the identity. Refer to [Limit which pull requests get an identity](#limit-which-pull-requests-get-an-identity). |

An identity needs at least one of `gcp`, `aws`, `azure`, `chainguard`, and `github` to give a check any credentials. An identity with several of `gcp`, `aws`, `azure`, and `chainguard` gives the check each set of credentials, and each needs its own audience. Identity names are 1 to 48 lowercase letters, digits, and `-`, and start with a letter.

Each `checks` entry has the form `[[FILE]].checks.[[CHECK]]`. `[[FILE]]` is a check file's name without `.yaml`, such as `go` for `.chainguard/ci/go.yaml` or `ci` for `.chainguard/ci.yaml`. `[[CHECK]]` is a check's name in that file. Either part can be `*` to match any file or any check, but only as the whole part, so `go.checks.test-*` is an error. Quote a selector that starts with `*`, such as `"*.checks.lint"`, because YAML reads a leading `*` as an alias.

Each `allow` entry names a kind of run and its branch:

| `run` | Ref key | Runs it allows |
| --- | --- | --- |
| `presubmit` | `target_ref`, such as `refs/heads/main` | Pull requests whose base branch is that branch. For your default branch, this includes [merge queue runs](/chainguard/checks/github/#run-checks-on-a-merge-queue). |
| `postsubmit` | `ref`, such as `refs/heads/main` | Runs after a change merges to that branch. Chainguard Checks runs these only on your default branch. |
| `cron` | `ref`, such as `refs/heads/main` | [Scheduled runs](/chainguard/checks/configuration/#run-on-a-schedule) on that branch, which must be your default branch. A `postsubmit` entry doesn't allow these runs. |

Each ref must be a full ref that starts with `refs/`.

### Chainguard hosts {#chainguard-hosts}

Each key under `chainguard` is a Chainguard host, such as `cgr.dev`, `apk.cgr.dev`, `libraries.cgr.dev`, or `console-api.enforce.dev`. Its value has the following keys:

| Key | Required | Description |
| --- | -------- | ----------- |
| `identity` | Yes | The ID of an assumable identity in your Chainguard organization that trusts this workload identity's tokens. Refer to [Set up the provider](#set-up-the-provider). |
| `exchange_audience` | Yes | The audience that the assumable identity accepts. It must also be in the identity's `audiences`. |
| `scopes` | Yes | A list of group IDs, such as your organization's ID. Only the assumable identity's role bindings on these groups, or on the groups that contain them, apply. |
| `role` | No | Has no effect. Chainguard Checks accepts the key so that existing files stay valid. |

The assumable identity's role bindings on the groups in `scopes` decide what the check can do on the host, and Chainguard Checks doesn't narrow that access. Bind the assumable identity only to roles that grant what the check needs. The following [built-in roles](/platform/administration/iam-organizations/roles-role-bindings/capabilities-reference/) cover common checks:

| Host | Built-in role | What the check can do |
| ---- | ------------- | --------------------- |
| `cgr.dev` | `registry.pull` | Pull container images. |
| `cgr.dev` | `registry.push` | Pull and push container images, and create, update, and delete repositories and tags. |
| `apk.cgr.dev` | `apk.pull` | Download packages. |
| `libraries.cgr.dev` | `libraries.javascript.pull` | Download JavaScript libraries from Chainguard Libraries. |
| `libraries.cgr.dev` | `libraries.python.pull` | Download Python libraries from Chainguard Libraries. |
| `libraries.cgr.dev` | `libraries.java.pull` | Download Java libraries from Chainguard Libraries. |
| `console-api.enforce.dev` | `console_viewer` | Read resources in the Chainguard API, such as groups, identities, roles, and role bindings. |

To grant less than a built-in role, such as `registry.push` without deletes, bind the assumable identity to a [custom role](/platform/administration/iam-organizations/roles-role-bindings/roles-role-bindings/#managing-custom-roles) instead.

Write access to the Chainguard API lets code in the check create credentials that outlive the run. For example, a check that can create identities and role bindings can create an identity that trusts a key the check generated, and grant that identity access. Ending the run or changing the identity's ring doesn't remove what the check created, so delete it in Chainguard IAM. Bind write access only on a group set aside for the check's tests. Give the identity ring `2`, or a subring whose authors you trust, and never ring `0`. Refer to [Rings](#rings).

A check that uses a Chainguard host must list it in `network.egress`, along with any host that the service redirects downloads to. Chainguard Checks delivers the credentials only on port 443, so the following rules apply to the check's `network.egress`:

- At least one hostname must allow port 443, either with no port, such as `cgr.dev`, or with `:443`, such as `cgr.dev:443`. Addresses alone aren't enough.
- A hostname can't be limited to a port other than 443, so `github.com:22` is refused. To reach a host on another port, list it with no port, which allows every port, or list its IP address with the port, such as `203.0.113.10:22`.

## Set up the provider

A definition in `identities.yaml` grants no access by itself. The provider must also trust the identity's tokens and grant them access. Chainguard Checks issues each token with the following claims:

| Claim | Value |
| ----- | ----- |
| `iss` | `https://issuer.enforce.dev` |
| `sub` | `chainguard:[[REPOSITORY_ID]]:[[IDENTITY]]`, where `[[REPOSITORY_ID]]` is a 32-character hexadecimal ID that Chainguard assigns to your GitHub repository, and `[[IDENTITY]]` is the identity's name. |
| `aud` | The identity's `gcp.audience`, `aws.audience`, or `azure.audience`, or a Chainguard host's `exchange_audience`. |
| `ref` | For a run after merging or a scheduled run, the ref it runs on, such as `refs/heads/main`. No claim tells these two kinds of run apart, so to give them different access, use separate identities. Tokens for pull requests have no `ref` claim. |

Every Chainguard Checks customer's tokens come from the same issuer, and any repository can ask for any audience, so the subject is what sets your identities apart from everyone else's. Match the exact subject on the provider:

- For Google Cloud, add an OIDC provider to a workload identity pool, with the issuer `https://issuer.enforce.dev` and the attribute mapping `google.subject=assertion.sub`. Grant IAM roles to the principal `principal://iam.googleapis.com/projects/[[PROJECT_NUMBER]]/locations/global/workloadIdentityPools/[[POOL]]/subject/chainguard:[[REPOSITORY_ID]]:[[IDENTITY]]`, never to the whole pool. To refuse other repositories' tokens outright, also give the provider an attribute condition such as `assertion.sub.startsWith('chainguard:[[REPOSITORY_ID]]:')`.
- For AWS, create an IAM OIDC provider and a role that trusts it, as described in [Use AWS](#use-aws).
- For Azure, add a federated identity credential to a Microsoft Entra application, as described in [Use Azure](#use-azure).
- For GitHub, add an Octo STS trust policy to the repository, as described in [Use GitHub](#use-github).
- For Chainguard, create an [assumable identity](/platform/administration/assumable-ids/assumable-ids/) in your organization that matches the issuer, the exact subject, and the `exchange_audience`, and bind it to a role that grants the access the check needs.

To find your repository's ID, run `chainctl checks status` with one of its pull requests, such as `acme/app#123`, or with the full SHA of a commit that ran checks after merging. The ID is on the `Repo ID:` line, and in the `repository_id` field of the JSON output. Replace `[[ORGANIZATION]]` with the name of your Chainguard organization:

```sh
chainctl checks status acme/app#123 -o json --parent [[ORGANIZATION]] | jq -r .repository_id
```

Chainguard Checks assigns the ID when it first runs checks on the repository, so open a pull request or push to your default branch before you set up the provider. The ID doesn't change when you rename or transfer the repository. A repository you delete and create again gets a new ID.

### Use AWS {#use-aws}

To let a check assume an IAM role, set up AWS as follows:

1. In IAM, add an OpenID Connect identity provider with the provider URL `https://issuer.enforce.dev` and an audience, such as `sts.amazonaws.com`. Use the same audience for the identity's `aws.audience`. An AWS account can have only one IAM OIDC provider for each URL, so if the account already has one for `https://issuer.enforce.dev`, add the audience to that provider instead.
1. Create a role for the check, with a trust policy that allows `sts:AssumeRoleWithWebIdentity` from that provider only when the token's audience and exact subject match, and grant the role only the permissions the check needs. Replace `[[ACCOUNT]]` with your AWS account ID, and `[[REPOSITORY_ID]]` and `[[IDENTITY]]` with your repository's ID and the identity's name, as described earlier. In AWS GovCloud (US), the provider's ARN starts with `arn:aws-us-gov:` instead of `arn:aws:`.

    ```json
    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Effect": "Allow",
          "Principal": {
            "Federated": "arn:aws:iam::[[ACCOUNT]]:oidc-provider/issuer.enforce.dev"
          },
          "Action": "sts:AssumeRoleWithWebIdentity",
          "Condition": {
            "StringEquals": {
              "issuer.enforce.dev:aud": "sts.amazonaws.com",
              "issuer.enforce.dev:sub": "chainguard:[[REPOSITORY_ID]]:[[IDENTITY]]"
            }
          }
        }
      ]
    }
    ```

1. Declare the identity with the role's ARN, the region that the check's AWS clients use, and the audience:

    ```yaml {title=".chainguard/ci/identities.yaml"}
    version: 1
    identities:
      staging-plan:
        description: Read the staging account's resources for Terraform plans.
        checks:
          - deploy.checks.plan
        audiences: [sts.amazonaws.com]
        aws:
          role_arn: arn:aws:iam::123456789012:role/chainguard-checks-plan
          region: us-east-1
          audience: sts.amazonaws.com
        allow:
          - run: presubmit
            target_ref: refs/heads/main
    ```

AWS can't match the token's `ref` claim, so a trust policy can't tell pull request runs from runs after merging. To keep a role away from pull requests, such as a role that deploys, give it its own identity with only `postsubmit` entries in [`allow`](#identity-keys).

A check that uses the identity needs the following:

- `network.egress` must list the region's STS host, such as `sts.us-east-1.amazonaws.com`, and each AWS endpoint the check calls.
- Set `AWS_CA_BUNDLE` to `/etc/ssl/certs/ca-certificates.crt` in the check's `vars` to make sure the AWS CLI trusts the VM's certificate authority.
- The check can't set the variables that Chainguard Checks sets, or `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`, `AWS_PROFILE`, `AWS_DEFAULT_PROFILE`, `AWS_CONFIG_FILE`, or `AWS_SHARED_CREDENTIALS_FILE`, which AWS SDKs read first.
- AWS calls that return a credential that Chainguard Checks can't seal fail, such as CodeArtifact `GetAuthorizationToken`. Credentials from role chaining and from ECR `GetAuthorizationToken` work.

For example, the following check prints the role it assumed:

```yaml {title=".chainguard/ci/deploy.yaml"}
version: 1
environment:
  packages: [aws-cli-2]
checks:
  plan:
    cmd: aws sts get-caller-identity
    identity: staging-plan
    vars:
      AWS_CA_BUNDLE: /etc/ssl/certs/ca-certificates.crt
    network:
      egress: [sts.us-east-1.amazonaws.com]
```

### Use Azure {#use-azure}

To let a check sign in as a Microsoft Entra application, set up Azure as follows:

1. In the Microsoft Entra application that the check signs in as, add a federated identity credential with the issuer `https://issuer.enforce.dev`, the subject `chainguard:[[REPOSITORY_ID]]:[[IDENTITY]]`, and an audience, such as `api://AzureADTokenExchange`. Use the same audience for the identity's `azure.audience`.
1. Assign the application only the Azure roles the check needs.
1. Declare the identity with the tenant ID, the application's client ID, and the audience:

    ```yaml {title=".chainguard/ci/identities.yaml"}
    version: 1
    identities:
      staging-azure:
        description: Read the staging subscription's resource groups.
        checks:
          - azure.checks.inventory
        audiences: [api://AzureADTokenExchange]
        azure:
          tenant_id: 00000000-0000-0000-0000-000000000000
          client_id: 11111111-1111-1111-1111-111111111111
          audience: api://AzureADTokenExchange
        allow:
          - run: presubmit
            target_ref: refs/heads/main
    ```

A check that uses the identity needs the following:

- `network.egress` must list `login.microsoftonline.com` and each Azure endpoint the check calls. `az login` also calls `management.azure.com`, and Azure Container Registry redirects downloads to `*.blob.core.windows.net`, so list those hosts too when the check uses them.
- Azure SDKs sign in through their workload identity credential. To sign in with the Azure CLI, run `az login --service-principal -u "$AZURE_CLIENT_ID" -t "$AZURE_TENANT_ID" --federated-token "$(cat "$AZURE_FEDERATED_TOKEN_FILE")"`.
- The check can't set the variables that Chainguard Checks sets, or `AZURE_CLIENT_SECRET`, `AZURE_CLIENT_CERTIFICATE_PATH`, `AZURE_CLIENT_CERTIFICATE_PASSWORD`, `AZURE_USERNAME`, `AZURE_PASSWORD`, or `AZURE_TOKEN_CREDENTIALS`, which can select another credential first.
- The check can get access tokens only for Azure Resource Manager, Azure Container Registry, and AKS clusters. Requests for tokens for other resources, such as Microsoft Graph and Azure Key Vault, fail.
- The identity works only in the Azure public cloud. Sign-ins to Azure Government and to Azure operated by 21Vianet fail.

For example, the following check signs in with the Azure CLI and lists the resource groups that the application can read:

```yaml {title=".chainguard/ci/azure.yaml"}
version: 1
environment:
  packages: [az]
checks:
  inventory:
    identity: staging-azure
    script: |
      az login --service-principal -u "$AZURE_CLIENT_ID" -t "$AZURE_TENANT_ID" --federated-token "$(cat "$AZURE_FEDERATED_TOKEN_FILE")" --output none
      az group list --output table
    vars:
      AZURE_CORE_COLLECT_TELEMETRY: "no"
    network:
      egress: [login.microsoftonline.com, management.azure.com]
```

`AZURE_CORE_COLLECT_TELEMETRY` turns off the Azure CLI's usage reports, which it would otherwise send to a host the check can't reach.

#### Reach an AKS cluster {#reach-an-aks-cluster}

A check can use `kubectl` with an AKS cluster that uses Microsoft Entra authentication and has local accounts turned off. The check must get the cluster's kubeconfig from Azure itself, such as with `az aks get-credentials`, because Chainguard Checks trusts a cluster only after it sees the cluster in that response. A kubeconfig that the check reads from a file or a variable doesn't work.

Add the cluster's API server host to `network.egress`, such as `*.hcp.eastus.azmk8s.io`. After `az login`, the following commands write the kubeconfig, replace its `kubelogin` sign-in with an access token from the Azure CLI, and list the cluster's namespaces. Replace `[[RESOURCE_GROUP]]` and `[[CLUSTER]]` with the cluster's resource group and name:

```shell
az aks get-credentials --resource-group "[[RESOURCE_GROUP]]" --name "[[CLUSTER]]" --file kubeconfig
export KUBECONFIG="$PWD/kubeconfig"
user=$(kubectl config view -o jsonpath='{.contexts[0].context.user}')
kubectl config unset "users.$user.exec"
kubectl config set-credentials "$user" --token="$(az account get-access-token --resource 6dae42f8-4368-4678-94ff-3960e28e3630 --query accessToken --output tsv)"
kubectl get namespaces
```

`6dae42f8-4368-4678-94ff-3960e28e3630` is the Microsoft Entra application that every AKS cluster with Entra authentication accepts tokens for. The commands use a token from the Azure CLI because `kubelogin`, which the kubeconfig would otherwise run to sign in, isn't available as a package.

### Use GitHub {#use-github}

A check gets no GitHub credential by default. To let a check call the GitHub API, such as to comment on a pull request, or to use Git with a private repository, give it a GitHub identity. [Octo STS](/open-source/octo-sts/) exchanges the identity's token for a short-lived GitHub token, so you don't store a personal access token or a deploy key.

To set up a GitHub identity, do the following:

1. [Install Octo STS](/open-source/octo-sts/set-up-octo-sts/#install-octo-sts) on the repository that the check needs to reach.
1. In that repository, add a trust policy that matches the identity's exact subject and grants only the permissions the check needs. Replace `[[REPOSITORY_ID]]` with the ID of the repository that runs the check, as described in [Set up the provider](#set-up-the-provider). The following policy lets an identity named `pr-comment` comment on pull requests:

    ```yaml {title=".github/chainguard/pr-comment.sts.yaml"}
    issuer: https://issuer.enforce.dev
    subject: chainguard:[[REPOSITORY_ID]]:pr-comment
    permissions:
      pull_requests: write
    ```

1. Declare the identity. `policy` is the trust policy's file name without `.sts.yaml`:

    ```yaml {title=".chainguard/ci/identities.yaml"}
    version: 1
    identities:
      pr-comment:
        description: Comment on pull requests.
        checks:
          - coverage.checks.comment
        github:
          sts:
            url: https://octo-sts.dev
            policy: pr-comment
        allow:
          - run: presubmit
            target_ref: refs/heads/main
    ```

1. Merge the trust policy and the identity into your default branch before you use the identity in a check.

Don't use a `subject_pattern` in the trust policy that matches other repositories' IDs. Every Chainguard Checks customer's tokens come from the same issuer, so a broad pattern can give another customer access to your repository.

The check gets the token in `GITHUB_TOKEN`. Like the other credentials, the value in the VM is a sealed stand-in, and Chainguard Checks swaps in the real token on requests to GitHub. For example, the following check comments on the pull request with the repository's test coverage. Replace `acme/app` with your repository:

```yaml {title=".chainguard/ci/coverage.yaml"}
version: 1
environment:
  packages: [curl, go, jq]
checks:
  comment:
    identity: pr-comment
    vars:
      PR_NUMBER: "${{ context.github.pull_request.number }}"
    script: |
      set -eu
      : "${GITHUB_TOKEN:?The check did not get its GitHub identity}"
      go test -cover ./... > coverage.txt
      jq -Rs '{body: .}' coverage.txt |
        curl -sS --fail-with-body --output /dev/null \
          -H "Authorization: Bearer $GITHUB_TOKEN" \
          --data-binary @- \
          "https://api.github.com/repos/acme/app/issues/$PR_NUMBER/comments"
    network:
      egress: [api.github.com, proxy.golang.org, sum.golang.org]
```

The comment comes from Octo STS's bot account, not from the pull request's author or your own bot.

#### Approve a check that uses a GitHub identity {#approve-a-github-identity}

A check that uses a GitHub identity doesn't start until someone approves the pull request's latest commit, such as with an approving review on GitHub, whoever opened the pull request. Until then, the check's result shows **Waiting for approval of** and the commit. The approval starts the check, and each new push needs another approval.

The reviewer must have write access to the repository, and can't be the pull request's author or the account that pushed the latest commit. An approval from an app doesn't count. If the identity's `ring` names a [subring](#rings) that includes people, the reviewer must also be in one of the subring's `authors` groups.

#### Use Git with a private repository {#use-git-with-a-private-repository}

To clone, fetch from, or push to a repository, add `github.com` to the check's `network.egress`, and send the token in a header. The policy needs `contents: read` to clone or fetch, or `contents: write` to push. A token in the URL, such as `https://x-access-token:$GITHUB_TOKEN@github.com/`, doesn't work, and neither do SSH URLs.

By default, the token works only for the repository that runs the check. To reach another repository instead, name it in `repository`, and add the trust policy to that repository's default branch:

```yaml {title=".chainguard/ci/identities.yaml"}
version: 1
identities:
  fixtures-read:
    description: Clone the private test fixtures.
    checks:
      - fixtures.checks.test
    github:
      sts:
        url: https://octo-sts.dev
        policy: app-fixtures-read
        repository: acme/fixtures
    allow:
      - run: presubmit
        target_ref: refs/heads/main
```

```yaml {title=".chainguard/ci/fixtures.yaml"}
version: 1
environment:
  packages: [git]
checks:
  test:
    identity: fixtures-read
    script: |
      set -eu
      : "${GITHUB_TOKEN:?The check did not get its GitHub identity}"
      git -c "http.https://github.com/.extraHeader=Authorization: Bearer $GITHUB_TOKEN" \
        clone https://github.com/acme/fixtures.git /tmp/fixtures
      ls /tmp/fixtures
    network:
      egress: [api.github.com, github.com]
```

#### Limits of GitHub identities {#github-identity-limits}

GitHub identities have the following limits:

- They work only on pull requests into your default branch. Runs after merging and scheduled runs can't use one.
- Each identity reaches one repository. If the trust policy gives the token access to more than one, the check doesn't get the token.
- An identity with `github` settings can't also have `gcp`, `aws`, or `azure` settings. It can have `chainguard` settings.
- `network.egress` must list `api.github.com` or `*.github.com`, even if the check uses only Git. For Git, it must also list `github.com`, which `*.github.com` doesn't match.
- A check can make up to 100 write requests to GitHub. Every request other than a `GET`, a `HEAD`, or a Git fetch counts, including each GraphQL query.
- If Chainguard Checks can't get the token for a reason other than a missing approval, such as a trust policy that doesn't match, the check runs without `GITHUB_TOKEN`, and its log says why. Test for the variable, as the examples do, so that the check fails with a clear message.
- `GITHUB_TOKEN` is set when each step starts, and the token expires after an hour. In a step that runs longer, read the current value from `/run/chainguard/github/token`.

## Which runs get an identity {#which-runs-get-an-identity}

Chainguard Checks reads each part of an identity's use from a different place:

| Part | Where Chainguard Checks reads it |
| ---- | -------------------------------- |
| The identity's definition in `identities.yaml` | For a pull request, its base branch, at the commit GitHub merges the pull request into. For a run after merging, your default branch's latest commit. |
| The `trust` section and each identity's `ring` | Your default branch's latest commit, for every pull request. |
| The check's `identity` key, its commands, and its `network.egress` | The commit Chainguard Checks runs, which for a pull request includes the pull request's changes. |
| The check's `when` conditions and its `foreach` entries | The commit Chainguard Checks runs, within the limits in [Change checks in a pull request](/chainguard/checks/github/#change-checks-in-a-pull-request). If the base branch's version of the check uses an identity and has a [`when.expr` condition](/chainguard/checks/configuration/#run-when-an-expression-is-true), on the check or on one of its `foreach` entries, Chainguard Checks reads the check's conditions from the base branch until the pull request merges, and `foreach` entries that the pull request adds don't run. |

A pull request can't add an identity, or widen which checks, branches, or people get one, until it merges. It can change what a check that already gets an identity runs, and which hosts that check can reach. If `identities.yaml` is invalid on the base branch or on your default branch, no check gets an identity until you fix it.

A check that uses a [GitHub identity](#use-github) always waits for an approval. For other identities, without a `trust` section on your default branch, a check that requests an identity gets it on every open pull request whose base branch matches the identity's `allow` rule, including drafts and pull requests from forks, whoever opened them. Those pull requests' commands run with the identity's access. Grant a presubmit identity only what an untrusted pull request may do, such as read-only access, or use a `trust` section to limit which pull requests get it without an approval.

## Limit which pull requests get an identity {#limit-which-pull-requests-get-an-identity}

To require an approval before a pull request gets an identity, unless someone you trust opened it, add a `trust` section to `.chainguard/ci/identities.yaml` on your default branch, and give each identity a `ring`:

```yaml {title=".chainguard/ci/identities.yaml"}
version: 1
trust:
  groups:
    maintainers:
      github:
        user: {octocat: 583231}
    bots:
      github:
        app: {dependabot: 49699333}
  subrings:
    trusted:
      authors: [maintainers, bots]
  github_token: 1.trusted
identities:
  gcs-read:
    ring: 1.trusted
    # ...the rest of the identity's definition
```

With this file, pull requests opened by `octocat` or by Dependabot get the `gcs-read` identity without an approval, and so do runs after merging. On any other pull request, a check that uses the identity [waits for an approval](#when-a-pull-request-doesnt-get-an-identity).

The `trust` section has the following keys:

| Key | Required | Description |
| --- | -------- | ----------- |
| `groups` | Yes | A map from each group's name to the GitHub accounts in it. Refer to [Groups](#groups). |
| `subrings` | Yes | A map from each subring's name to its `authors`, a list of groups. A pull request meets a subring when the account that opened it is in one of those groups. |
| `github_token` | Yes | The ring for a read-only GitHub token, in the same form as `ring`. During the beta, checks don't get this token, but the key is still required. It doesn't affect [GitHub identities](#use-github). |
| `cache` | No | Which rings share build caches. Refer to [Set up cache pools](/chainguard/checks/variations-services-caches/#set-up-cache-pools). |

### Rings {#rings}

Chainguard Checks places each run in a *ring*, based on the `trust` section on your default branch:

| Ring | Runs in the ring |
| ---- | ---------------- |
| `2` | Runs after merging and scheduled runs, on your default branch. |
| `1.[[SUBRING]]` | Pull requests opened by an account in one of the subring's `authors` groups, such as `1.trusted` for pull requests that `octocat` or Dependabot opens in the earlier example. |
| `0` | Every other pull request. |

Ring `2` is above every subring, and every subring is above ring `0`. The `trust` section uses rings in the following ways:

- An identity's `ring` is the lowest ring that gets the identity without an approval. With `ring: 1.trusted`, pull requests in ring `1.trusted`, runs after merging, and scheduled runs get it, and other pull requests [wait for an approval](#when-a-pull-request-doesnt-get-an-identity). With `ring: 2`, only runs after merging and scheduled runs get it, even if someone approves a pull request, and with `ring: 0`, every run does, the same as without a `trust` section.
- `github_token` sets the lowest ring that gets a GitHub token, in the same way.
- A [cache pool](/chainguard/checks/variations-services-caches/#set-up-cache-pools) lists the exact rings whose runs share it. A run whose ring isn't in any pool gets no cache.

A ring only narrows an identity's `allow` rules, so a run still needs a matching `allow` rule to get the identity.

Only the account that opened the pull request counts. Who pushed its commits, who reviewed it, and whether its branch is in a fork don't change its ring. A [merge queue run](/chainguard/checks/github/#run-checks-on-a-merge-queue) is in a subring only if every pull request it merges is.

Because Chainguard Checks reads the `trust` section and every `ring` from your default branch, a pull request can't change its own trust, even a pull request into another branch. When your default branch has a `trust` section, an identity that its `identities.yaml` doesn't define gets ring `2`, so a pull request into another branch never gets an identity that only that branch defines. Without a `trust` section on your default branch, a pull request into another branch can get an identity that only that branch defines.

When the file has a `trust` section, every identity in it needs a `ring`, and every group must be in at least one subring's `authors`. Without a `trust` section, `ring` is an error. Group and subring names follow the same rules as identity names.

### Groups

Each group has exactly one source under `github`:

| Source | Example | Matches |
| ------ | ------- | ------- |
| `org` | `{github: {org: acme}}` | Members of the GitHub organization. |
| `team` | `{github: {team: acme/maintainers}}` | Members of the team, including members of its child teams. |
| `user` | `{github: {user: {octocat: 583231}}}` | The listed GitHub users. |
| `app` | `{github: {app: {dependabot: 49699333}}}` | Pull requests that the listed GitHub Apps open. |

To trust specific people, list them in a `user` group and pin each one's ID, as in the earlier example. Chainguard Checks reads organization and team members from GitHub through the Chainguard App, and can take up to three minutes to see a change to them.

For `user` and `app`, map each login to its numeric GitHub account ID. Chainguard Checks matches the ID, and the login is only a label. To find a user's ID, run the following command, replacing `[[LOGIN]]` with the user's GitHub login:

```shell
gh api "/users/[[LOGIN]]" --jq .id
```

An app opens pull requests as its bot account, `[[SLUG]][bot]`. To find that account's ID, replace `[[SLUG]]` with the app's slug, such as `dependabot`:

```shell
gh api "/users/[[SLUG]]%5Bbot%5D" --jq .id
```

You can also list logins without IDs, such as `user: [octocat]`. Chainguard Checks then trusts whoever holds each login when it decides, so pin IDs instead.

### When a pull request doesn't get an identity {#when-a-pull-request-doesnt-get-an-identity}

If an identity's `ring` names a subring, and the account that opened a pull request isn't in it, a check that requests the identity doesn't start until someone approves the pull request's latest commit. Until then, the check's result on GitHub shows **Waiting for approval of** and the commit, and a blocking check keeps the summary check from passing. The approval starts the check, and each new push needs another approval.

The approval must come from someone who's in one of the subring's `authors` groups and has write access to the repository. The pull request's author and the account that pushed the latest commit can't approve. If the subring's groups include no people, anyone else with write access can approve. An approval counts only on a pull request into your default branch, so on a pull request into another branch, the check can't get the identity.

If an identity's `ring` is `2`, an approval doesn't help. On a pull request, a check that requests the identity fails before its commands run, and Chainguard Checks doesn't retry it. The check's result shows **Could not be executed**, and its output includes the reason, such as the following:

```
trust policy places gcs-read at ring 2, which only a landing on the default branch reaches
```

If the check is blocking, the summary check fails too, with a title such as **1 check(s) could not be executed**.

To keep these checks from blocking pull requests opened by people outside your `trust` section, make the check [advisory](/chainguard/checks/configuration/#advisory-checks), or skip it on those pull requests with a [condition](/chainguard/checks/configuration/#run-when-an-expression-is-true). Once that condition is on the base branch, a pull request's edits to it apply only after the pull request merges, as described in [Which runs get an identity](#which-runs-get-an-identity). A condition still doesn't replace the `trust` section, because a pull request can add a check that an identity's `checks` selectors match, or set `identity` on a check whose base branch version doesn't use one, and give that check conditions of its own. A condition on `context.github.pull_request.head_repository` also skips pull requests that people you trust open from their own forks.

## Revoke access

To take access back, change the place that grants it:

| To stop | Change | When it takes effect |
| ------- | ------ | -------------------- |
| A check from getting an identity | Remove the identity, the check's selector, or the `allow` rule from `identities.yaml` on the base branch, or on your default branch for runs after merging. | New runs, once the change merges. A running check loses the identity within about 10 minutes. |
| Pull requests from some people from getting identities without an approval | In the `trust` section on your default branch, remove them from a group, or move identities to a higher ring. | New runs, once the change merges. A running check loses the identity within about 18 minutes. That includes up to three minutes for Chainguard Checks to see a change to an organization's or team's members on GitHub. |
| Every use of an identity, including runs after merging | On the provider, remove the roles granted to the identity's subject, or remove the provider's trust in it, such as by disabling the Google Cloud workload identity pool provider, removing the AWS role's trust in the IAM OIDC provider, deleting the Microsoft Entra application's federated identity credential, or deleting the Chainguard assumable identity. | The provider refuses new token exchanges. A running check keeps the credentials it already has until they expire or the run ends. A run ends within two hours, or within eight if Chainguard raised your organization's [time limit](/chainguard/checks/configuration/#timeouts). A Google Cloud access token lasts up to an hour, as does an AWS session by default, and deleting a federated identity credential doesn't end Microsoft Entra tokens already issued. To cut access off sooner, remove the role's permissions or revoke its active sessions in AWS IAM, or remove the application's Azure role assignments. |

When a change to `identities.yaml` or to the `trust` section takes an identity from a running check, and the identity has Google Cloud, AWS, or Azure settings, Chainguard Checks stops the check and doesn't retry it. The check's result on GitHub shows **Could not be executed**. The credentials that the check got through the identity work only inside the check, so they stop working when the check stops. If the identity has only `chainguard` settings, the check keeps running, but its requests to those Chainguard hosts fail.

Revoking an identity doesn't revoke credentials that a check created with the identity's permissions, such as an AWS access key or a Chainguard identity. Delete those on the provider.

Chainguard Workspaces sessions don't use workload identities. To revoke what a session can reach, refer to [Review and revoke a session's credentials](/chainguard/workspaces/credentials/#review-and-revoke-a-sessions-credentials) and [Your Chainguard identity in a session](/chainguard/workspaces/credentials/#your-chainguard-identity-in-a-session).
