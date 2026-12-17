---
title : "Create an assumable identity for a GitLab CI/CD pipeline"
linktitle: "GitLab CI/CD"
aliases:
- /chainguard/chainguard-enforce/authentication/identity-examples/enforce-gitlab-identity/
- /chainguard/chainguard-enforce/iam-groups/enforce-gitlab-identity/
- /chainguard/administration/iam-organizations/identity-examples/gitlab-identity/
- /chainguard/administration/assumable-ids/identity-examples/gitlab-identity/
- /chainguard/administration/iam-groups/identity-examples/enforce-gitlab-identity/
lead: ""
description: "Procedural tutorial outlining how to create a Chainguard identity that can be assumed by a GitLab CI/CD pipeline."
type: "article"
date: 2023-06-28T08:48:45+00:00
lastmod: 2026-12-11T14:40:29+00:00
draft: false
tags: ["Chainguard Containers", "Procedural"]
images: []
weight: 20
---

Chainguard's [*assumable identities*](/platform/administration/assumable-ids/assumable-ids/) are identities that can be assumed by external applications or workflows in order to perform certain tasks that would otherwise have to be done by a human.

This procedural tutorial outlines two methods for how to create a Chainguard identity: `chainctl` and Terraform. It then walks through how to create a GitLab CI/CD pipeline that will assume the identity to interact with Chainguard resources.

## Prerequisites

To complete this guide, you will need the following.

Both methods outlined in this guide require you to have the following:

* Access to a GitLab project and CI/CD pipeline you can use to test out the identity you'll create. GitLab provides a [quickstart tutorial on creating your first pipeline](https://docs.gitlab.com/ee/ci/quick_start/) which can be useful for getting a testing pipeline up and running.
* `chainctl` — the Chainguard command line interface tool — installed on your local machine. Follow our guide on [How to install `chainctl`](/platform/chainctl-usage/how-to-install-chainctl/) to set this up.

Additionally, the Terraform method requires you to have `terraform` installed on your local machine. Terraform is an open source Infrastructure as Code tool which this guide will use to create various cloud resources. Follow [the official Terraform documentation](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli) for instructions on installing the tool.

## Create an assumable identity with `chainctl`

You can create a new Chainguard identity that a GitLab CI/CD pipeline can assume by running the following command.

Be sure to replace `[[GROUP_NAME]]` and `[[PROJECT_NAME]]` with your actual GitLab group and project names. If you have access to more than one Chainguard organization, add `--parent=[[ORGANIZATION]]` to choose where the identity is created.

For example, if your GitLab project URL is `https://gitlab.com/mycompany/myproject`, then:

* `[[GROUP_NAME]]` should be `mycompany`
* `[[PROJECT_NAME]]` should be `myproject`

```shell
chainctl iam identities create cg-gitlab-id \
  --identity-issuer="https://gitlab.com" \
  --subject="project_path:[[GROUP_NAME]]/[[PROJECT_NAME]]:ref_type:branch:ref:main" \
  --audience="https://gitlab.com" \
  --role=viewer
```

Take note of the identity's full UIDP (unique identity path) as you'll need it to test this identity out in a [GitLab CI/CD configuration](/platform/administration/assumable-ids/identity-examples/gitlab-identity/#testing-the-identity-with-a-gitlab-cicd-pipeline).

This command creates an identity named `cg-gitlab-id` with the following claim matching rules:

* Issuer: `https://gitlab.com` (GitLab's OIDC token issuer)
* Subject: Restricts access to a specific GitLab project running on the main branch
* Audience: `https://gitlab.com` (the intended recipient of the token)

These options' values are string literals; you can use `--identity-issuer-pattern`, `--subject-pattern`, and `--audience-pattern` to use regular expressions instead. These pattern flags don't work with pinned signing keys, as explained in [Self-managed GitLab instances](#self-managed-gitlab-instances).

This command also binds the `viewer` role to the new identity. The `viewer` role provides read-only access to Chainguard resources, which is appropriate for most CI/CD use cases that need to pull images or inspect resources. The `viewer` role can pull container images but not Chainguard Libraries. To pull libraries, bind the matching role listed in [Choosing a role](/platform/administration/assumable-ids/assumable-ids/#choosing-a-role). You can also chain together multiple roles, as in `--role=registry.push,registry.pull`.

{{< note >}}
A [Chainguard Starter](/chainguard/containers/reference/starter/) organization can have up to 3 CI identities, and can bind each one only to a pull role. Use `--role=registry.pull` instead of `--role=viewer` in the `chainctl` commands. In the Terraform method, set the `chainguard_role` data source's `name` to `registry.pull`. Binding `viewer` fails with `starter organizations may bind identities only to pull roles`.
{{< /note >}}

To see all available roles and their permissions, run `chainctl iam roles list`. You can also learn more by reviewing our [Overview of roles and role-bindings in Chainguard](/platform/administration/iam-organizations/roles-role-bindings/roles-role-bindings/).

If you ever need to retrieve information about it in the future, you can run the following command:

```shell
chainctl iam identities ls
```

This will return `cg-gitlab-id` listed among all your Chainguard identities.

### Self-managed GitLab instances

The previous example works for GitLab SaaS (`gitlab.com`) and for self-managed instances whose OIDC issuer is reachable from the public internet. To validate a pipeline's token, Chainguard's Security Token Service (STS) fetches the signing keys from the issuer's JWKS endpoint (`https://[[GITLAB_HOST]]/oauth/discovery/keys`). If your instance isn't reachable from the public internet, this fetch fails and the pipeline can't assume the identity.

For a private instance, pin the signing keys when you create the identity by passing them to `--issuer-keys`. Export the JWKS from a host that can reach your instance and provide it inline, replacing `[[GITLAB_HOST]]` with your instance's hostname:

```shell
chainctl iam identities create cg-gitlab-id \
  --identity-issuer="https://[[GITLAB_HOST]]" \
  --issuer-keys="$(curl -s https://[[GITLAB_HOST]]/oauth/discovery/keys)" \
  --subject="project_path:[[GROUP_NAME]]/[[PROJECT_NAME]]:ref_type:branch:ref:main" \
  --audience="https://[[GITLAB_HOST]]" \
  --role=viewer
```

Set `--identity-issuer` and `--audience` to your instance's URL instead of `https://gitlab.com`.

An identity with pinned keys matches the subject as an exact string. `chainctl` rejects `--subject-pattern`, `--identity-issuer-pattern`, and `--audience-pattern` when you pass `--issuer-keys`, so you can't use a regular expression to match more than one branch. Because GitLab includes the branch name in the token's subject by default, each branch that assumes an identity with pinned keys needs an identity of its own. To use one identity for every branch instead, change the subject GitLab sends, as described in the next section.

Because the keys are pinned rather than fetched on demand, the identity doesn't pick up key rotations automatically. GitLab rotates its signing keys, so `chainctl` creates a static identity that expires after a set period: 365 days by default, which is also the maximum. To set a shorter period, pass `--expiration=yyyy-mm-dd`.

Whenever the keys rotate, or before the identity expires, update the identity in place with the current JWKS and a new expiration date. Updating the identity keeps its ID and role bindings, so you don't need to recreate it. Replace `[[IDENTITY_ID]]` with the identity's UIDP and `[[EXPIRATION_DATE]]` with the new expiration date, in `YYYY-MM-DD` format:

```shell
chainctl iam identities update [[IDENTITY_ID]] \
  --issuer-keys="$(curl -s https://[[GITLAB_HOST]]/oauth/discovery/keys)" \
  --expiration=[[EXPIRATION_DATE]]
```

Updating only `--issuer-keys` leaves the existing expiration unchanged, so pass `--expiration` as well to extend it.

> **Note**: You don't need to register your self-managed GitLab as a [custom identity provider](/platform/administration/custom-idps/custom-idps/) to assume an identity from a pipeline. Custom identity providers federate human sign-in to Chainguard, whereas a pipeline assumes an identity through the OIDC token exchange described above. Registering a private instance as an identity provider won't work in any case, because Chainguard can't reach its issuer to validate it — the same reachability limit that requires you to pin the keys with `--issuer-keys`.

#### Use one identity for every branch

In GitLab 17.10 and later, the project setting `ci_id_token_sub_claim_components` controls what goes into the token's subject. By default, it includes the project path, the ref type, and the ref, so each branch sends a different subject:

```
project_path:[[GROUP_NAME]]/[[PROJECT_NAME]]:ref_type:branch:ref:main
project_path:[[GROUP_NAME]]/[[PROJECT_NAME]]:ref_type:branch:ref:feature-x
```

If you set it to `["project_path"]`, every pipeline in the project sends the same subject, so a single identity with pinned keys matches all of them:

```
project_path:[[GROUP_NAME]]/[[PROJECT_NAME]]
```

{{< note >}}
This setting lets every pipeline in the project assume the identity, including pipelines for any branch, tag, or merge request, and branch protection doesn't limit which ones. It also changes the subject of every ID token the project issues, so update any other service that matches on the branch in that subject. Bind the smallest role the pipelines need, such as `registry.pull`.
{{< /note >}}

To change the setting, use the GitLab [Projects API](https://docs.gitlab.com/api/projects/#update-a-project). You need the Maintainer or Owner role on the project, and an access token with the `api` scope. Replace `[[GITLAB_TOKEN]]` with the token and `[[PROJECT_ID]]` with the project's numeric ID:

```shell
curl --request PUT \
  --header "PRIVATE-TOKEN: [[GITLAB_TOKEN]]" \
  --header "Content-Type: application/json" \
  --data '{"ci_id_token_sub_claim_components": ["project_path"]}' \
  "https://[[GITLAB_HOST]]/api/v4/projects/[[PROJECT_ID]]"
```

The response includes `"ci_id_token_sub_claim_components": ["project_path"]` when the change succeeds.

Then create the identity with the shorter subject:

```shell
chainctl iam identities create cg-gitlab-id \
  --identity-issuer="https://[[GITLAB_HOST]]" \
  --issuer-keys="$(curl -s https://[[GITLAB_HOST]]/oauth/discovery/keys)" \
  --subject="project_path:[[GROUP_NAME]]/[[PROJECT_NAME]]" \
  --audience="https://[[GITLAB_HOST]]" \
  --role=registry.pull
```

## Create an assumable identity with Terraform

This section outlines how to use Terraform to create an identity for a GitLab pipeline to assume. This involves creating two Terraform configuration files that, together, will produce such an identity.

To help explain each configuration file's purpose, we will go over what they do and how to create each file one by one. First, though, create a directory to hold the Terraform configuration and navigate into it.

```shell
mkdir ~/gitlab-tf && cd $_
```

This will help make it easier to clean up your system at the end of this guide.

### `main.tf`

The first file, which we will call `main.tf`, will serve as the scaffolding for our Terraform infrastructure.

The file will consist of the following content.

```hcl
terraform {
  required_providers {
    chainguard = {
      source = "chainguard-dev/chainguard"
    }
  }
}
```

This is a fairly barebones Terraform configuration file, but we will define the rest of the resources in the other two files. In `main.tf`, we declare and initialize the Chainguard Terraform provider.

### `gitlab.tf`

The `gitlab.tf` file is what will actually create the identity for your GitLab CI pipeline workflow to assume. The file will consist of five sections, which we'll go over one by one.

The first section section looks up a Chainguard IAM organization named `myorg.biz`:

```hcl
data "chainguard_group" "group" {
  name     = "myorg.biz"
}
```

Be sure to change `myorg.biz` to the name of your own Chainguard organization.

The next section creates the identity itself.

```hcl
resource "chainguard_identity" "gitlab" {
  parent_id   = data.chainguard_group.group.id
  name     = "gitlab-ci"
  description = <<EOF
 This is an identity that authorizes Gitlab CI in this
 repository to assume to interact with chainctl.
  EOF

  claim_match {
    issuer   = "https://gitlab.com"
    subject  = "project_path:[[GROUP_NAME]]/[[PROJECT_NAME]]:ref_type:branch:ref:main"
    audience = "https://gitlab.com"
  }
}
```

First this section creates a Chainguard Identity tied to the `chainguard_group` looked up in the `sample.tf` file. The identity is named `gitlab-ci` and has a brief description.

The most important part of this section is the `claim_match`. When the GitLab pipeline tries to assume this identity later on, it must present a token matching the `issuer`, `subject`, and `audience` specified here in order to do so. The `issuer` is the entity that creates the token, the `subject` is the entity that the token represents (here, the GitLab pipeline), and the `audience` is the intended recipient of the token.

In this case, the `issuer` field points to `https://gitlab.com`, the issuer of JWT tokens for GitLab pipelines. Likewise, the `audience` field also points to `https://gitlab.com`. This will work for demonstration purposes, but if you're taking advantage of GitLab's support for custom audiences then be sure to change this to the appropriate audience. These values are string literals; you can use `identity-issuer-pattern`, `subject-pattern`, and `audience-pattern` to use regular expressions instead.

The GitLab documentation provides [several examples of `subject` claims](https://docs.gitlab.com/ee/ci/cloud_services/#configure-a-conditional-role-with-oidc-claims) which you can refer to if you want to construct a `subject` claim specific to your needs. For the purposes of this guide, though, you will need to replace `[[GROUP_NAME]]` and `[[PROJECT_NAME]]` with the name of your GitLab group and project names, respectively.

The next section will output the new identity's `id` value. This is a unique value that represents the identity itself.

```hcl
output "gitlab-identity" {
  value = chainguard_identity.gitlab.id
}
```

The section after that looks up the `viewer` role.

```hcl
data "chainguard_role" "viewer" {
  name = "viewer"
}
```

The final section grants this role to the identity.

```hcl
resource "chainguard_rolebinding" "view-stuff" {
  identity = chainguard_identity.gitlab.id
  group = data.chainguard_group.group.id
  role  = data.chainguard_role.viewer.items[0].id
}
```

Following that, your Terraform configuration will be ready. Now you can run a few `terraform` commands to create the resources defined in your `.tf` files.

### Creating your resources

First, run `terraform init` to initialize Terraform's working directory.

```shell
terraform init
```

Then run `terraform plan`. This will produce a speculative execution plan that outlines what steps Terraform will take to create the resources defined in the files you set up in the last section.

```shell
terraform plan
```

Then apply the configuration.

```shell
terraform apply
```

Before going through with applying the Terraform configuration, this command will prompt you to confirm that you want it to do so. Enter `yes` to apply the configuration.

```
...

Plan: 4 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + gitlab-identity = (known after apply)

Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value:
```

After typing `yes` and pressing `ENTER`, the command will complete and will output a `gitlab-ci` value.

```
...

Apply complete! Resources: 4 added, 0 changed, 0 destroyed.

Outputs:

gitlab-identity = "[[GITLAB_IDENTITY]]"
```

This is the identity's [UIDP (unique identity path)](/platform/administration/cloudevents/events-reference/#uidp-identifiers), which you configured the `gitlab.tf` file to emit in the previous section. Note this value down, as you'll need it to set up the GitLab CI pipeline you'll use to test the identity. If you need to retrieve this UIDP later on, though, you can always run the following `chainctl` command to obtain a list of the UIDPs of all your existing identities.

```shell
chainctl iam identities ls
```

Note that you may receive a `PermissionDenied` error part way through the apply step. If so, run `chainctl auth login` once more, and then `terraform apply` again to resume creating the identity and resources.

You're now ready to create a GitLab CI pipeline which you'll use to test out this identity.

## Testing the identity with a GitLab CI/CD pipeline

From the GitLab Dashboard, select **Projects** in the left-hand sidebar menu. From there, click on the project you specified in the `subject` claim to be taken to the project overview.

In the list of the repository's contents, there will be a file named `.gitlab-ci.yml`. This is a special file that's required when using GitLab CI/CD, as it contains the CI/CD configuration.

Click on the `.gitlab-ci.yml` file, then click the **Edit** button and select an option for editing the file. For the purpose of this guide, delete whatever content is in this file to start and replace it with the following.

```
image: cgr.dev/chainguard/wolfi-base

stages:
  - assume-and-explore

assume-and-explore:
  id_tokens:
    ID_TOKEN_1:
      aud: https://gitlab.com

  stage: assume-and-explore

  script:
  - |
    # Install wget
    apk add wget

    # Install chainctl.
    wget -O chainctl "https://dl.enforce.dev/chainctl/latest/chainctl_linux_$(uname -m | sed 's/aarch64/arm64/')"
    chmod +x chainctl
    mv chainctl /usr/bin

    # Assume the identity.
    chainctl auth login \
      --identity-token $ID_TOKEN_1 \
      --identity [[GITLAB_IDENTITY]]
    chainctl auth configure-docker \
      --identity-token $ID_TOKEN_1 \
      --identity [[GITLAB_IDENTITY]]

    # Explore available images.
    chainctl images repos list
```

Let's go over what this configuration does.

First, GitLab requires that pipelines have a shell. To this end, this configuration uses the [`cgr.dev/chainguard/wolfi-base` image](https://images.chainguard.dev/directory/image/wolfi-base/overview) since it includes the `sh` shell.

Next, this configuration creates a JSON Web Token (JWT) with an [`id_tokens`](https://docs.gitlab.com/ee/ci/yaml/index.html#id_tokens) block that will allow the job to be able to fetch an OIDC token and authenticate with Chainguard. GitLab requires that any JWTs created in this manner must include an `aud` keyword. In this case, it should align with the `audience` associated with the Chainguard identity you created: `https://gitlab.com`.

Following that, the job runs a few commands to download and install `chainctl`. It then uses `chainctl`, the JWT, and the Chainguard identity's `id` value to assume the Chainguard identity and log in.

> **Note**: Be sure to replace `[[GITLAB_IDENTITY]]` with the identity UIDP you noted down in the previous section.

After logging in, the pipeline is able to run any `chainctl` command under the assumed identity. To test out this ability, this configuration runs the `chainctl images repos list` command to list all available image repos associated with the organization.

After updating the configuration, commit the changes and the pipeline will run automatically. A status box in the dashboard will let you know whether the pipeline runs successfully.

Click **Build** and then **Pipelines** to view the pipeline, and then click the **assume-and-explore** job button to open the job's output from the last run. There you should see a list of container repositories accessible to your organization:

```Output
. . .
Successfully exchanged token.
Valid! Id: [[IDENTITY_ID]]
Updated auth config for cgr.dev
[cgr.dev/example.edu]
├ [buildkit]
├ [mongodb]
├ [nginx]
├ [node]
├ [postgresql]
└ [python]
```

This indicates that the GitLab CI/CD pipeline did indeed assume the identity and run the `chainctl images repos list` command.

## Next steps

If you'd like to experiment further with this identity and what the workflow can do with it, there are a few parts of this setup that you can tweak. For instance, if you'd like to give this identity different permissions you can change the role data source to the role you would like to grant.

```
data "chainguard_role" "editor" {
  name = "editor"
}
```

To retrieve a list of all the available roles — including any custom roles — you can run the following command.

```shell
chainctl iam roles list
```

You can also edit the pipeline itself to change its behavior. For example, instead of inspecting the image repos the identity has access to, you could have the workflow inspect the organization like in the following example.

```shell
chainctl iam orgs ls
```

The GitLab pipeline will only be able to perform certain actions on certain resources, depending on what kind of access you grant it.

## Removing sample resources

To delete the identity created directly with `chainctl`, run the following:

```shell
chainctl iam identities delete cg-gitlab-id
```

This will also remove the identity's role-binding.

To remove the resources Terraform created, you can run the `terraform destroy` command.

```shell
terraform destroy
```

This will destroy identity and the role-binding created in this guide. It will not delete the organization.

You can then remove the working directory to clean up your system.

```shell
rm -r ~/gitlab-tf/
```

Following that, all of the example resources created in this guide's Terraform instructions will be removed from your system.

## Learn more

For more information about how assumable identities work in Chainguard, check out our [conceptual overview of assumable identities](/platform/administration/assumable-ids/assumable-ids/). Additionally, the Terraform documentation includes a section on [recommended best practices](https://developer.hashicorp.com/terraform/cloud-docs/recommended-practices) which you can refer to if you'd like to build on this Terraform configuration for a production environment. Likewise, for more information on using GitLab CI/CD pipelines, we encourage you to check out the [official documentation on the subject](https://docs.gitlab.com/ee/ci/pipelines/).
