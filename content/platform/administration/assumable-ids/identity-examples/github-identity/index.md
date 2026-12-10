---
title : "Create an assumable identity for a GitHub Actions workflow"
linktitle: "GitHub Actions"
aliases:
- /chainguard/chainguard-enforce/iam-groups/enforce-github-identity/
- /chainguard/chainguard-enforce/authentication/identity-examples/enforce-github-identity/
- /chainguard/administration/iam-organizations/identity-examples/github-identity/
- /chainguard/administration/assumable-ids/identity-examples/github-identity/
- /chainguard/administration/iam-groups/identity-examples/enforce-github-identity/
lead: ""
description: "Tutorial outlining how to create a Chainguard identity that can be assumed by a GitHub Actions workflow."
type: "article"
date: 2023-05-04T08:48:45+00:00
lastmod: 2026-12-10T15:35:06+00:00
draft: false
tags: ["Chainguard Containers", "Chainguard Libraries"]
images: []
weight: 10
---

Chainguard's [*assumable identities*](/platform/administration/assumable-ids/assumable-ids/)
are identities that can be assumed by external applications or workflows in
order to perform certain tasks that would otherwise have to be done by a human.
For instance, an assumable identity can be used to allow a GitHub Actions
workflow to pull container images from `cgr.dev` or libraries from
`libraries.cgr.dev` without a static pull token.

This tutorial outlines how to create an identity, and then create a GitHub Actions workflow that will assume the identity to interact with Chainguard resources.

## Prerequisites

To complete this guide, you will need the following.

* One of:
    * `chainctl` — the Chainguard command line interface tool — installed on your local machine. Follow our guide on [How to install `chainctl`](/platform/chainctl-usage/how-to-install-chainctl/) to set this up.
    * `terraform` installed on your local machine. Terraform is an Infrastructure as Code tool which this guide will use to create various cloud resources. Follow [the official Terraform documentation](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli) for instructions on installing the tool.
* A GitHub repository you can use for testing out GitHub identity federation. To complete this guide, you must have permissions to create GitHub Actions on this testing repo.
* A Chainguard organization that can create assumable identities. [Chainguard Starter](/chainguard/containers/reference/catalog-starter/) organizations can't, so authenticate those pipelines with a pull token instead. Refer to [Authenticate CI pipelines with a pull token](/chainguard/containers/reference/catalog-starter/#authenticate-ci-pipelines-with-a-pull-token).

## Creating an identity

{{< note >}}
GitHub issues OIDC tokens whose `sub` claim embeds immutable numeric IDs for the repository owner and the repository. For example, the subject `repo:my-org@123456/repo-name@654321:ref:refs/heads/main` replaces the older name-only form `repo:my-org/repo-name:ref:refs/heads/main`. This format is the default for repositories created after July 15, 2026, and is available as an opt-in for older repositories through GitHub's OIDC settings.

An identity that matches the older name-only subject will not match a token that carries the immutable subject, so the workflow fails to authenticate. The examples that follow use the immutable format. If your repository still sends the name-only subject, leave out the `@[[GITHUB_OWNER_ID]]` and `@[[GITHUB_REPO_ID]]` portions.
{{< /note >}}

### Finding your repository's numeric identifiers

The immutable subject claim uses the numeric ID of the repository owner and the numeric ID of the repository.

To retrieve the subject claim in the GitHub UI, browse to this URL, replacing `[[GITHUB_ORG]]` and `[[GITHUB_REPO]]` with the repository's owner and name:

```http
https://github.com/[[GITHUB_ORG]]/[[GITHUB_REPO]]/settings/actions/oidc-configuration
```

To retrieve the subject claim with the [GitHub CLI](https://cli.github.com/):

```sh
gh api repos/OWNER/REPO --jq '{owner_id: .owner.id, repo_id: .id}'
```

You can also preview the exact subject your repository sends from its OIDC settings in the GitHub web interface. To confirm the subject a running workflow presents, inspect the `sub` claim of the OIDC token in the workflow logs. For background on the format, refer to GitHub's changelog announcing [immutable subject claims for GitHub Actions OIDC tokens](https://github.blog/changelog/2026-04-23-immutable-subject-claims-for-github-actions-oidc-tokens/).

### Choosing a role

The examples in this guide bind the `registry.pull` role, which lets the
workflow pull container images. Bind the role that matches what your workflow
pulls:

| Workflow pulls | Role |
| --- | --- |
| Chainguard Containers images from `cgr.dev` | `registry.pull` |
| Chainguard Libraries for Go | `libraries.go.pull` |
| Chainguard Libraries for Java | `libraries.java.pull` |
| Chainguard Libraries for JavaScript | `libraries.javascript.pull` |
| Chainguard Libraries for Python | `libraries.python.pull` |

To bind more than one role with `chainctl`, pass a comma-separated list, such
as `--role=libraries.javascript.pull,registry.pull`. With Terraform, add one
`chainguard_rolebinding` resource for each role. For every built-in role and
its capabilities, refer to the
[Built-in roles and capabilities reference](/platform/administration/iam-organizations/roles-role-bindings/capabilities-reference/).

### Chainctl

This command creates an identity that can be assumed by workflows in one
repository. Replace `[[GITHUB_ORG]]` and `[[GITHUB_REPO]]` with the repository's owner and name, and
`[[GITHUB_OWNER_ID]]` and `[[GITHUB_REPO_ID]]` with the IDs you retrieved earlier. The identity is bound to the `registry.pull` role.

```sh
chainctl iam identities create github my-identity-name \
    --github-repo=[[GITHUB_ORG]]@[[GITHUB_OWNER_ID]]/[[GITHUB_REPO]]@[[GITHUB_REPO_ID]] \
    --role registry.pull
```

You can also include the `--github-ref` flag to restrict it to workflows that
run from a specific branch. For instance, the `main` branch.

```sh
chainctl iam identities create github my-identity-name \
    --github-repo=[[GITHUB_ORG]]@[[GITHUB_OWNER_ID]]/[[GITHUB_REPO]]@[[GITHUB_REPO_ID]] \
    --github-ref=refs/heads/main \
    --role registry.pull
```

Regex is also available. For example, you can create an identity that can be assumed by multiple repositories and multiple branches. Because every repository in an organization shares the same owner ID, a single pattern can match all of them.

```sh
chainctl iam identities create github my-identity-name \
    --github-repo='[[GITHUB_ORG]]@[[GITHUB_OWNER_ID]]/.*' \
    --github-ref='refs/heads/main|master' \
    --role registry.pull
```

This will return the identity's
[UIDP (unique identity path)](/platform/administration/cloudevents/events-reference/#uidp-identifiers).
Note this value down, as you'll need it to set up the GitHub Actions workflow.

If you need to retrieve the UIDP later on, you can always run the following
`chainctl` command to list the identity.

```sh
chainctl iam identities list --name=my-identity-name
```

### Terraform

Alternatively, you could create the identity with the [Chainguard Terraform
provider](https://registry.terraform.io/providers/chainguard-dev/chainguard/latest).

Substitute your Chainguard organization name, GitHub organization, and GitHub
repository for `[[ORGANIZATION]]`, `[[GITHUB_ORG]]`, and `[[GITHUB_REPO]]`, respectively.
Substitute the numeric owner and repository IDs for `[[GITHUB_OWNER_ID]]` and
`[[GITHUB_REPO_ID]]`, following the steps in
[Finding your repository's numeric identifiers](#finding-your-repositorys-numeric-identifiers).

```hcl
data "chainguard_group" "org" {
  name = "[[ORG_NAME]]"
}

resource "chainguard_identity" "my_identity_name" {
  parent_id   = data.chainguard_group.org.id
  name        = "my-identity-name"

  claim_match {
    issuer  = "https://token.actions.githubusercontent.com"
    subject = "repo:[[GITHUB_ORG]]@[[GITHUB_OWNER_ID]]/[[GITHUB_REPO]]@[[GITHUB_REPO_ID]]:ref:refs/heads/main"
  }
}

data "chainguard_role" "registry_pull" {
  name = "registry.pull"
}

resource "chainguard_rolebinding" "my_identity_name_registry_pull" {
  identity = chainguard_identity.my_identity_name.id
  group = data.chainguard_group.org.id
  role  = data.chainguard_role.registry_pull.items[0].id
}

output "my_identity_name_id" {
  value = chainguard_identity.my_identity_name.id
}
```

In this example the `chainguard_identity.my_identity_name` resource defines an
identity in your organization that can be assumed by a GitHub workflow that
matches the claims in the `claim_match` block.

The `chainguard_rolebinding.my_identity_name_registry_pull` resource binds the
`registry.pull` role to the identity.

The `my_identity_name_id` output provides the identity's [UIDP (unique identity
path)](/platform/administration/cloudevents/events-reference/#uidp-identifiers).
You'll need this value to set up the GitHub Actions workflow.

## Creating and testing a GitHub Actions workflow

This example workflow definition assumes an identity with the [`setup-chainctl`](https://github.com/chainguard-dev/setup-chainctl)
GitHub Action, lists repositories with `chainctl` and pulls an
image from `cgr.dev`.

Commit this workflow to the `main` branch of your repository as
`.github/workflows/assume-and-explore.yaml`, substituting `[[IDENTITY_ID]]` with
the UIDP of the assumable identity you created in the previous step and
`[[ORG_NAME]]` with the name of your Chainguard organization.

```yaml
name: Assume and Explore

on:
  workflow_dispatch: {}

jobs:
  assume-and-explore:
    name: actions assume example

    permissions:
      id-token: write

    runs-on: ubuntu-latest
    steps:

    - uses: chainguard-dev/setup-chainctl@main
      with:
        identity: [[IDENTITY_ID]]

    - run: |
        chainctl image repo list --parent=[[ORG_NAME]]

    - run: |
        docker pull cgr.dev/[[ORG_NAME]]/example-image:latest
```

Once it's committed, you can trigger the workflow by navigating to
`Actions > Assume And Explore` from the home page of your repository and
selecting `Run workflow`.

If the identity has a Chainguard Libraries role, add a step after
`setup-chainctl` that configures your package manager. For npm, that step runs
`chainctl auth configure-npm`, as the
[JavaScript migration guide](/chainguard/libraries/javascript/migration/#cicd-and-automated-environments)
shows. For Python, use the
[Chainguard keyring provider](/chainguard/libraries/introduction/access/#python-keyring-provider).

## Learn more

For more information about how assumable identities work in Chainguard, check out our [conceptual overview of assumable identities](/platform/administration/assumable-ids/assumable-ids/). Additionally, the Terraform documentation includes a section on [recommended best practices](https://developer.hashicorp.com/terraform/cloud-docs/recommended-practices) which you can refer to if you'd like to build on the provided Terraform configuration for a production environment. Likewise, for more information on using GitHub Actions, we encourage you to check out the [official documentation on the subject](https://docs.github.com/en/actions).
