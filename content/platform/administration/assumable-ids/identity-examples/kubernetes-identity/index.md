---
title : "Create an assumable identity for a Kubernetes pod"
linktitle: "Kubernetes"
aliases:
- /chainguard/administration/assumable-ids/identity-examples/kubernetes-identity/
lead: ""
description: "Procedural tutorial outlining how to create a Chainguard identity that can be assumed by a Kubernetes pod."
type: "article"
date: 2025-08-07T13:00:00+00:00
lastmod: 2026-10-27T14:25:39+00:00
draft: false
tags: ["Chainguard Containers", "Procedural"]
images: []
weight: 40
---

Chainguard's [*assumable identities*](/platform/administration/assumable-ids/assumable-ids/)
are identities that can be assumed by external applications or workflows in
order to perform certain tasks that would otherwise have to be done by a human.

This procedural tutorial outlines how to create an identity that can be assumed
by a Kubernetes pod and then used to interact with the Chainguard API.

## Prerequisites

To complete this guide, you will need the following.

* `chainctl` — the Chainguard command line interface tool — installed on your
  local machine. Follow our guide on
  [How to install `chainctl`](/platform/chainctl-usage/how-to-install-chainctl/)
  to set this up.
* `kubectl` - the command line interface tool for Kubernetes.
* Access to a Kubernetes cluster.

## Find the issuer URL of the Kubernetes cluster

A Kubernetes cluster operates as an OIDC issuer. How you find the URL for that
issuer depends on where the cluster is running.

### GKE  (Google Kubernetes Engine)

The issuer URL for a GKE cluster will follow this format.

```
https://container.googleapis.com/v1/projects/[[PROJECT]]/locations/[[LOCATION]]/clusters/[[CLUSTER_NAME]]
```

### EKS (Amazon Elastic Kubernetes Service)

Replace `[[CLUSTER_NAME]]` with your cluster's name:

```shell
aws eks describe-cluster \
  --name [[CLUSTER_NAME]] \
  --query "cluster.identity.oidc.issuer" \
  --output text
```

### AKS (Azure Kubernetes Service)

Replace `[[CLUSTER_NAME]]` and `[[RESOURCE_GROUP]]` with your cluster's name and resource group:

```shell
az aks show \
  --name [[CLUSTER_NAME]] \
  --resource-group [[RESOURCE_GROUP]] \
  --query "oidcIssuerProfile.issuerUrl" \
  --output tsv
```

### Generic

You can issue a token with `kubectl` and find the issuer URL in the `iss`
claim with [`jwt`](https://github.com/mike-engel/jwt-cli).

```shell
kubectl create token default | jwt decode -
```

## Create an assumable identity

Run this `chainctl` command to create an identity for the `default` service
account in the `default` namespace and assign it the `registry.pull` role.

To pull from Chainguard Libraries instead of, or as well as, container images, bind the matching role listed in [Choosing a role](/platform/administration/assumable-ids/assumable-ids/#choosing-a-role).

Replace `[[ISSUER_URL]]` with the issuer URL you identified in the previous step.

```shell
chainctl iam id create example-identity \
    --identity-issuer="[[ISSUER_URL]]" \
    --subject-pattern="system:serviceaccount:default:default" \
    --role=registry.pull
```

This will return the ID of the identity which we will use in the next section.

If your cluster's issuer URL is not available over the internet then you can
create an identity by exporting the JWKS (JSON Web Key Set) from the cluster
with `kubectl` and provide it with the `--issuer-keys` flag.

```shell
chainctl iam identities create example-identity \
  --issuer-keys="$(kubectl get --raw /openid/v1/jwks)" \
  --identity-issuer=[[ISSUER_URL]] \
  --subject=system:serviceaccount:default:default \
  --role=registry.pull
```

Many Kubernetes clusters will rotate the keys in the JWKS, so this command
creates a static identity that expires after a period of time. The default
duration is 365 days, which is also the maximum. To set a shorter duration, pass
`--expiration=yyyy-mm-dd`.

When the cluster rotates its keys, or before the identity expires, update the
identity in place with the latest JWKS and a new expiration date. Updating the
identity keeps its ID and role bindings, so you don't need to recreate it. Replace `[[EXPIRATION_DATE]]` with the new expiration date, in `YYYY-MM-DD` format:

```shell
chainctl iam identities update [[IDENTITY_ID]] \
  --issuer-keys="$(kubectl get --raw /openid/v1/jwks)" \
  --expiration=[[EXPIRATION_DATE]]
```

Updating only `--issuer-keys` leaves the existing expiration unchanged, so pass
`--expiration` as well to extend it.

## Assume the identity in a pod

Create `pod.yaml` with this content. Replace `[[IDENTITY_ID]]` in the
list of environment variables with the ID of the identity you created in the
previous step.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: assumable-id-demo
  namespace: default
spec:
  serviceAccountName: default
  restartPolicy: Never
  containers:
    - name: curl
      image: cgr.dev/chainguard/curl:latest-dev
      command:
        - sh
        - -c
        - |
          # Exchange the service account token for a Chainguard
          # API token
          IDENTITY_TOKEN=$(cat /var/run/chainguard/oidc/oidc-token)
          API_TOKEN=$(curl \
            -sSf \
            -H "Authorization: Bearer $IDENTITY_TOKEN" \
            "https://issuer.enforce.dev/sts/exchange?aud=https://console-api.enforce.dev&identity=$IDENTITY" \
            | jq -r .token
          )

          # List repos in the Chainguard registry
          curl -sSf -H "Authorization: Bearer $API_TOKEN" https://console-api.enforce.dev/registry/v1/repos | jq -r .items[].name
      env:
        - name: IDENTITY
          value: "[[IDENTITY_ID]]"
      volumeMounts:
        - name: oidc-token
          mountPath: /var/run/chainguard/oidc
          readOnly: true
  volumes:
    - name: oidc-token
      projected:
        sources:
          - serviceAccountToken:
              path: oidc-token
              expirationSeconds: 600
              audience: issuer.enforce.dev
```

Then create the pod.

```shell
kubectl create -n default -f pod.yaml
```

Wait for the pod to complete and then view the logs. It should return a list of
the repositories in your organization.

```shell
kubectl -n default logs assumable-id-demo
```

## Clean up

Delete the pod.

```shell
kubectl -n default delete pod assumable-id-demo
```

Delete the identity.

```shell
chainctl iam id delete [[IDENTITY_ID]]
```

## Learn more

For more information about how assumable identities work in Chainguard, check
out our [conceptual overview of assumable identities](/platform/administration/assumable-ids/assumable-ids/).
