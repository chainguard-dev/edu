---
title : "Using custom identity providers to authenticate to Chainguard"
linktitle: "Authenticate with custom IdPs"
aliases:
- /chainguard/chainguard-enforce/authentication/custom-idps/
- /chainguard/administration/custom-idps/custom-idps/
lead: "Chainguard custom IdPs"
description: "An introduction to and overview of Chainguard's custom IdP support features"
type: "article"
date: 2023-04-17T08:48:45+00:00
lastmod: 2026-12-16T19:32:42+00:00
draft: false
tags: ["Chainguard Containers", "Overview"]
images: []
weight: 10
---

The Chainguard platform supports Single Sign-on (SSO) authentication for users. By default, users can log in with GitHub, GitLab, and Google, but SSO support allows users to bring their own identity provider for authentication. This is helpful when your organization mandates using a corporate identity provider — like Okta or Azure Active Directory — to authenticate to SaaS products.

## Usage

Once an administrator has [configured an identity provider](#setup-and-administration) and set up their organization, users can authenticate at the command line and in the web console using the identity provider’s organization.

### Authenticate with `chainctl`

[`chainctl`, the Chainguard command line interface (CLI)](/platform/chainctl/), supports SSO authentication by supplying the identity provider organization name as a flag or by setting it as a default in configuration. To use a flag to authenticate using SSO, pass the `--identity-provider` flag to `chainctl auth login`.

```sh
export IDP_ID=[[IDENTITY_PROVIDER_ID]]
chainctl auth login --identity-provider=$IDP_ID
```

Replace `[[IDENTITY_PROVIDER_ID]]` with your identity provider's unique ID. You can retrieve all your identity provider's unique IDs by running `chainctl iam identity-providers list`.

Note that you can also use the [`--headless` option](/platform/chainctl-usage/authentication-options/#headless-device-code-login) to log in with a custom IdP in an environment that doesn't have a browser installed, such as a container or a remote server. With this option, `chainctl` outputs a special URL. You can then navigate to the URL in another device's browser to log in with your custom IdP.

To log in with a custom IdP using the `--headless` option, you would run a command like the following:

```sh
chainctl auth login --headless --identity-provider=$IDP_ID
```

Then you can use the URL in this command's output to complete the login flow from another device's browser.

### Set a default identity provider

As an alternative to remembering identity provider IDs, you can set the default identity provider by editing the `chainctl` configuration file. You can do so with the following command.

```sh
chainctl config edit
```

This command opens your system's default text editor, where you can edit the local `chainctl` config. Add the following lines to this file.

```yaml
default:
  identity-provider: [[IDENTITY_PROVIDER_ID]]
```

Then save and close the file. If your system's default editor is `nano`, for example, you can do so by pressing `CTRL + X`, `Y`, and then `ENTER`.

You can also set this with a single command using the `chainctl config set` subcommand, as in this example.

```sh
chainctl config set default.identity-provider [[IDENTITY_PROVIDER_ID]]
```

After you set it, `chainctl auth login` uses the configured identity provider automatically.

### Authenticate with `chainctl` using a verified organization

If your organization is [verified](/platform/administration/iam-organizations/verified-orgs/), you can use your organization name instead of the ID of your identity provider to authenticate.

```sh
chainctl auth login --org-name example.com
```

You can add your organization's name to your `chainctl` config to make this a default setting.

```yaml
default:
  org-name: example.com
```

To learn more about working with your `chainctl` config, you can read our doc on [How to manage `chainctl` configuration](/platform/chainctl-usage/manage-chainctl-config/).

### Authenticate with the Chainguard Console

To authenticate with the Chainguard Console, [open the login screen](https://console.chainguard.dev). Then, select one of the following options:

- To use your organization's SSO, enter your Organization or email address and click **Continue**.
- To use a third-party identity provider, click the corresponding option from the list.
- To use your email and a password, enter your email and click **Continue**.

<center><img src="cg-all-signin-24.png" alt="Screenshot showing an example Chainguard login box, with all described options shown." style="width:600px;"></center>

In each of these cases, the Chainguard Console redirects you to an external identity provider to authenticate and then returns you to the Console. If you use your email and a password, [Auth0](https://auth0.com/) handles authentication and stores your credentials.

Multi-factor authentication follows the same split. Your own identity provider manages it for users who sign in through your SSO integration, while Chainguard manages it for users who sign in with an email address and a password. See [Change or reset your MFA device](/get-started/mfa-devices/) for what each group should do to move MFA to a new device.

## Setup and administration

Custom identity providers, SCIM provisioning, and group role mappings aren't included in the Chainguard Starter and Chainguard Team plans. Refer to [Chainguard self-serve plans](/get-started/plan-types/self-serve-plans/).

Chainguard SSO supports OpenID Connect (OIDC) compatible identity providers. In addition, identity providers must support the following:

- The `authorization code` grant type (sometimes called the `authorization code` *flow*).
- The standard `openid`, `email`, and `profile` scopes. The Chainguard platform [partially functions](https://openid.net/specs/openid-connect-basic-1_0.html#Scopes) with only the `openid` scope, but full functionality requires the `email` and `profile` scopes as well.
- A token that carries a populated, standard `email` claim, not only the requested scope. See [Required token claims](#required-token-claims).

Customer-managed identity providers must also have a public, unauthenticated OIDC discovery endpoint.

Typically, identity providers enable you to set up SSO by creating a specific resource on the provider's platform. For example, Ping Identity requires you to [add an application](https://docs.pingidentity.com/pingone/applications/p1_applications_add_applications.html), while Okta has you create [an app integration](https://help.okta.com/en-us/content/topics/apps/apps_apps.htm).

To set up SSO for your identity provider, you must configure one of these resources to use OIDC so that the Chainguard platform can interact with the provider. Following that, you have to configure the Chainguard platform to use that application.

### Required token claims

Chainguard reads the standard OIDC `email` claim to populate each user's email address. That address is used for display across the Console and for the [support portal](/get-started/get-support/) handoff; it is not used to authenticate users, grant access, or correlate identities. Even so, several things break without it, so the token your identity provider issues must carry a populated `email` claim — requesting the `email` scope alone isn't enough. Some identity providers store a user's email under a directory attribute, such as the LDAP `mail` attribute, that isn't mapped to the standard `email` claim by default. When that mapping is missing, sign-in still completes, but the identity is created without an email: the user appears in the Console by an internal ID rather than a name, and opening a support request fails.

If your users' email lives in a non-standard attribute, configure your identity provider so the token carries it as the standard `email` claim. What that takes depends on the provider: some let you map any attribute to the claim, while others — notably Microsoft Entra ID — populate `email` only from a specific source attribute and don't let you re-point it. See the [Okta](/platform/administration/custom-idps/idp-providers/okta/#send-a-usable-email-claim), [Microsoft Entra ID](/platform/administration/custom-idps/idp-providers/ms-entra-id/#send-a-usable-email-claim), [Ping Identity](/platform/administration/custom-idps/idp-providers/ping-id/#send-a-usable-email-claim), and [Keycloak](/platform/administration/custom-idps/idp-providers/keycloak/#send-a-usable-email-claim) guides for the specifics.

Chainguard currently reads email from the standard `email` claim. Where your provider supports it, also send the `email_verified` companion claim: when it is absent or `false`, Chainguard stores the address as unverified and re-evaluates it on each sign-in. Set `email_verified` to `true` only when the address has actually been verified.

### Confidential and public applications

OAuth classifies client applications as either confidential or public, and most identity providers use this terminology when you register an application. The classification determines whether your application authenticates with a client secret.

- **Confidential applications** can store credentials securely, so they authenticate with a client secret. A web application backed by a server is the typical example, and identity providers usually label these as "Web" applications.
- **Public applications** can't store credentials securely, because their code runs where the user can reach it. Native, mobile, desktop, and single-page applications fall here, and identity providers usually label these as "Native" or "SPA" applications.

A public application has no secret to prove its identity, so it uses PKCE (Proof Key for Code Exchange) instead. PKCE binds the authorization code to the client that requested it, so an intercepted code is useless to anyone else.

Chainguard supports both models:

- **Confidential**: a client ID and client secret. The integration guides describe this setup, and you can also [add PKCE on top of the client secret](/platform/administration/custom-idps/enabling-pkce/).
- **Public**: a client ID and PKCE, with no client secret. OAuth 2.1 requires this model for public clients going forward.

Identity providers usually tie this classification to the application *type* you select at registration rather than to a separate setting, and some don't let you change the type afterward. If you want a public application, choose the matching type when you first register it. For the underlying definitions, refer to [section 2.1 of RFC 6749](https://datatracker.ietf.org/doc/html/rfc6749#section-2.1); your identity provider's documentation names the application types it offers.

### Integration guides for supported identity providers

We have [published guides for multiple platforms](/platform/administration/custom-idps/), including Okta and Ping Identity. If you aren’t using one of these identity providers, you can complete the following Generic Integration Guide to configure your provider to work with Chainguard. However, be aware that Chainguard does not actively support identity providers other than the ones listed previously. If you are using an alternate identity provider, we encourage you to contact us to learn more.

### Generic integration guide

For a generic OIDC-compatible identity provider, start by creating an OIDC application. If possible, set as much metadata as possible for the application so that your users can identify this application as the Chainguard platform. The following assets and details can be helpful to include in the metadata:

- The Console homepage is [console.chainguard.dev/](https://console.chainguard.dev)
- Our terms of service can be found at [chainguard.dev/terms-of-service](https://www.chainguard.dev/terms-of-service)
- Our terms of use can be found at [chainguard.dev/terms-of-use](https://www.chainguard.dev/terms-of-use)
- Our privacy policy is located at [chainguard.dev/privacy-notice](https://www.chainguard.dev/privacy-notice)
- You can also add a Chainguard logo icon here to help your users visually identify this integration. The icon from the [Chainguard Console](https://console.chainguard.dev/logo512.png) suits most platforms

Next, configure your OIDC application as follows:

- Set redirect URI to `https://issuer.enforce.dev/oauth/callback`
- Restrict grant types to **authorization code** only. It is critical that your application does not support "client credentials", "device code", "implicit" or other grant types (sometimes called “flows”)
- Restrict response types to only authorization codes (sometimes called just “code”)
- Enable “openid”, “email” and “profile” scopes for application
- Set PKCE to **optional**. Chainguard supports PKCE for the OAuth token exchange, so you can also set it to **required** if you [enable PKCE on the Chainguard side](/platform/administration/custom-idps/enabling-pkce/). Don't disable PKCE if you plan to enable it for Chainguard.

Finally, configure a set of client credentials and make note of the following details to configure Chainguard:

- The issuer URL
- Client ID
- Client Secret

The following steps create the identity provider with `chainctl`. To create it in the Chainguard Console instead, refer to the "Create an identity provider" section of [Manage custom identity providers in the Chainguard Console](/platform/administration/custom-idps/manage-idps-in-console/#create-an-identity-provider).

Next, use `chainctl` to log in to Chainguard with an OIDC provider (such as Google, GitHub, or GitLab) to bootstrap your account.

```sh
chainctl auth login
```

The bootstrap account can use any supported IdP -- for example you may choose to temporarily use a personal Google account. You can leave this account active as a [backup account](/platform/administration/custom-idps/custom-idps/#backup-accounts) or, if you prefer, you can delete the account by removing the role-binding after configuring the custom IdP.

Create a new identity provider using the details you noted from your OIDC application. Replace `[[APPLICATION_CLIENT_ID]]`, `[[APPLICATION_CLIENT_SECRET]]`, and `[[ISSUER_URL]]` with the values from your own application.

```sh
export NAME=my-sso-identity-provider
export CLIENT_ID=[[APPLICATION_CLIENT_ID]]
export CLIENT_SECRET=[[APPLICATION_CLIENT_SECRET]]
export ISSUER=[[ISSUER_URL]]
chainctl iam identity-provider create \
  --configuration-type=OIDC \
  --oidc-client-id=${CLIENT_ID} \
  --oidc-client-secret=${CLIENT_SECRET} \
  --oidc-issuer=${ISSUER} \
  --oidc-additional-scopes=email \
  --oidc-additional-scopes=profile \
  --default-role=viewer \
  --name=${NAME}
```

`chainctl` installs the provider in your organization automatically when you belong to only one. If you have access to more than one, add `--parent=[[ORGANIZATION_ID]]` to choose where it is installed.

The `oidc-issuer`, `oidc-client-id`, and `oidc-client-secret` values are required when setting up an OIDC configuration with `chainctl`. You must also include a unique name for each custom IdP account.

If you omit the `--default-role` option, `chainctl` prompts you to select a value interactively. This option defines the default role granted to users registering with this identity provider. The previous example specifies the `viewer` role, but depending on your needs you might choose `editor` or `owner`. For more information, refer to the [IAM and Security section](#iam-and-security).

You can retrieve a list of all your Chainguard organizations — along with their UIDPs — with the following command.

```shell
chainctl iam organizations ls -o table
```

```output
                         ID                       |    NAME    | DESCRIPTION
--------------------------------------------------------+------------+---------------------
  59156e77fb23e1e5ebcb1bd9c5edae471dd85c43           | sample_org |
  . . .                                              | . . .      |
```

The organization you choose doesn't affect how your users authenticate, but it determines who has permission to modify the SSO configuration.

## Managing existing identity providers

You can manage your identity provider in the [Chainguard Console](/platform/administration/custom-idps/manage-idps-in-console/) or with the `chainctl iam identity-provider` subcommand. This section covers `chainctl`.

To create new providers, you can use the `create` subcommand.

```sh
chainctl iam identity-provider create
```

To list out every configured identity provider, run the `list` subcommand.

```sh
chainctl iam identity-provider list
```

This command returns details for each of your identity providers, including their names and unique IDs.

To modify an existing identity provider, use the `update` subcommand.

```sh
chainctl iam identity-provider update
```

This can be useful for rotating client credentials.

Lastly, to delete an identity provider, run the `delete` subcommand.

```sh
chainctl iam identity-provider delete
```

For more details, check out the [`chainctl` documentation for these commands](/platform/chainctl/chainctl-docs/chainctl_iam_identity-providers/).

## IAM and security

After you create an identity provider on the Chainguard platform, any user who can authenticate with that identity provider can use it to access the Chainguard platform. It’s important to note that users can do so even if they have no IAM capabilities with the IAM organization at which the identity provider is defined. Identity providers give access to the Chainguard platform, but not the specific IAM organization where the identity provider is defined.

The IAM capabilities `identity_providers.create`, `identity_providers.update`, `identity_providers.list` and `identity_providers.delete` control which users can read and manipulate identity providers. The built-in roles `viewer`, `editor` and `owner` have the following capabilities related to identity providers.

| **Role** | **Capabilities** |
|----------|----------|
| `viewer`   | `identity_providers.list`   |
| `editor`   | `identity_providers.list`   |
| `owner`   | `identity_providers.create`, `identity_providers.list`, `identity_providers.update`, `identity_providers.delete`   |

## Backup accounts

If your identity provider has an outage or a misconfiguration, you need another way to sign in to the Chainguard platform. We recommend keeping at least one backup account, sometimes called a *break-glass account*, that holds the `owner` role in your organization and doesn't sign in through your identity provider. You can use any of the following options:

- A Google, GitHub, or GitLab account
- An email and password account
- An assumable identity

If you plan to [disable social logins](/platform/administration/custom-idps/disabling-social-logins/) for your organization, make sure your backup account doesn't depend on the login you block.

### A Google, GitHub, or GitLab account

You need an account with one of Chainguard's built-in OIDC login providers (Google, GitHub, or GitLab) to bootstrap your identity provider, so you can keep that account as a backup. However, these accounts are usually tied to a single person, which makes them hard to share as a backup.

### An email and password account

Chainguard's email and password sign-in doesn't depend on your identity provider, but the address you choose matters. When you enter an email address on the Console login screen, the Console checks its domain. If the domain, or any parent domain of it, is one your organization registered with a custom identity provider, the Console sends you to that provider and never shows a password prompt. The Console has no setting that exempts a single address from this redirect.

To create an email and password backup account, use an address in a domain your organization hasn't registered with its identity provider. A subdomain of a registered domain doesn't work either. For example, if your organization registered `example.com`, the Console sends both `admin@example.com` and `admin@it.example.com` to your identity provider, while an address at `example-recovery.com` reaches the password prompt.

To add the account to your organization, follow these steps:

1. Create an invite that grants the `owner` role and that only the backup address can accept, replacing `[[ORGANIZATION]]` with your organization's name and `[[BACKUP_EMAIL]]` with the backup address:

    ```sh
    chainctl iam invite create [[ORGANIZATION]] --role=owner --email=[[BACKUP_EMAIL]] --single-use
    ```

2. Accept the invite with the backup address, replacing `[[INVITE_CODE]]` with the code from the previous step:

    ```sh
    chainctl auth login --invite-code [[INVITE_CODE]] --social-login email
    ```

    You can also open the invite link from the previous step in a browser and enter the backup address on the login screen.

For more on invites, refer to [Inviting others to an organization](/platform/administration/iam-organizations/how-to-manage-iam-organizations-in-chainguard/#inviting-others-to-an-organization).

Chainguard, not your identity provider, manages multi-factor authentication (MFA) for email and password accounts. If the backup account uses MFA and you lose its authenticator device, you can't use the account until Chainguard support resets its MFA, and an owner in your organization has to open that support ticket. For the process, refer to [Change or reset your MFA device](/get-started/mfa-devices/).

### An assumable identity

Instead of a person's account, you can set up an assumable identity as a backup. Refer to the [conceptual guide on assumable identities](/platform/administration/assumable-ids/assumable-ids/) to learn more.

## Troubleshooting

### SSO users have no email, or the support portal redirect fails

If SSO users sign in successfully but appear in the Console by an internal ID instead of a name or email — or see an error such as "There was an issue redirecting you to our support platform" when opening a support request — their token is most likely reaching Chainguard without an `email` claim. Sign-in itself still works; only the email-dependent parts break.

Confirm it by decoding a user's ID token with your identity provider's token preview and checking for a non-empty `email` claim. If it's missing, configure the provider to emit one as described in [Required token claims](#required-token-claims) and your [provider guide](/platform/administration/custom-idps/). This affects every user on the identity provider, so one corrected configuration fixes the whole organization. Existing identities pick up the email on the user's next sign-in, so have an affected user sign out and back in to confirm.
