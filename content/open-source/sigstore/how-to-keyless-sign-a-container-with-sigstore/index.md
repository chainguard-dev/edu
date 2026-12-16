---
title: "How to keyless sign a container image with Sigstore"
linktitle: "Keyless signing"
type: "article"
lead: "Sign container images in GitHub Actions with Cosign, without managing keys"
description: "Use Cosign and GitHub Actions to keyless sign a container image built on a Chainguard Container"
date: 2022-08-24T08:49:31+00:00
lastmod: 2026-12-10T00:00:00+00:00
draft: false
tags: ["Cosign", "Sigstore", "Procedural"]
images: []
menu:
  docs:
    parent: "sigstore"
weight: 10
toc: true
---

Chainguard signs every Chainguard Container in its build pipeline with *keyless signing*. There's no private key to store, rotate, or leak. Instead, the signature is tied to the identity of the pipeline that built the container image, and anyone can check that identity with [Cosign](https://docs.sigstore.dev/cosign/).

You can sign the container images you build the same way. In this tutorial, you build a small Python web app on the `python` Chainguard Container, push it to GitHub Container Registry with GitHub Actions, sign it with keyless signing, and verify the signature from your own machine.

## Prerequisites

To follow this tutorial, you need:

* A GitHub account, with Git installed and set up to push to GitHub.
* Docker, to test the container image locally.
* Cosign, to verify the signature. To install it, follow [How to install Cosign](/open-source/sigstore/cosign/how-to-install-cosign/).

## How keyless signing works in GitHub Actions

When a GitHub Actions workflow has the `id-token: write` permission, it can request an OpenID Connect (OIDC) token from GitHub. The token states which repository, workflow, and branch the job is running from.

When the workflow runs `cosign sign`, Cosign exchanges that token for a short-lived signing certificate from Sigstore's certificate authority. The certificate records the workflow's identity, Cosign signs the container image, and Sigstore records the signature in its public transparency log. The signing key exists only for the length of the job.

To verify the signature, you tell Cosign which workflow identity to expect. Cosign confirms that the signature came from that workflow and that the transparency log recorded it. For more on these pieces, refer to [How keyless signing works](/open-source/sigstore/cosign/an-introduction-to-cosign/#how-keyless-signing-works).

## Create the project

On GitHub, create a new public repository named `keyless-signing-demo`. Keep the repository public, so that the container image it publishes is public and anyone can verify its signature.

On your machine, create a directory for the project and move into it:

```sh
mkdir keyless-signing-demo && cd keyless-signing-demo
```

Create a file named `app.py` with the following contents. It's a minimal web server from the Python standard library, so it has no dependencies to install:

```python
from http.server import BaseHTTPRequestHandler, HTTPServer


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()
        self.wfile.write(b"Hello from a signed container image!\n")


HTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
```

Create a file named `Dockerfile` that builds the app on the `python` Chainguard Container:

```Dockerfile
FROM cgr.dev/chainguard/python:latest
WORKDIR /app
COPY app.py .
EXPOSE 8080
ENTRYPOINT ["python", "app.py"]
```

To check that the app works, build and run the container image locally:

```sh
docker build -t keyless-signing-demo .
docker run --rm -p 8080:8080 keyless-signing-demo
```

In another terminal, send a request to the app:

```sh
curl localhost:8080
```

```output
Hello from a signed container image!
```

Stop the container with `CTRL + C`.

## Create the GitHub Actions workflow

Create a directory for the workflow:

```sh
mkdir -p .github/workflows
```

Create a file named `.github/workflows/sign.yaml` with the following contents:

```yaml
name: Build and sign container image

on:
  push:
    branches: [main]

permissions: {}

jobs:
  build-and-sign:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write
      id-token: write

    steps:
      - name: Check out the repository
        uses: actions/checkout@v7

      - name: Install Cosign
        uses: sigstore/cosign-installer@v4.1.4

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v4

      - name: Log in to GitHub Container Registry
        uses: docker/login-action@v4
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}

      - name: Set the container image name
        run: echo "IMAGE=ghcr.io/${GITHUB_REPOSITORY,,}" >> "$GITHUB_ENV"

      - name: Build and push the container image
        id: build
        uses: docker/build-push-action@v7
        with:
          push: true
          tags: ${{ env.IMAGE }}:latest

      - name: Sign the container image
        env:
          DIGEST: ${{ steps.build.outputs.digest }}
        run: cosign sign --yes "${IMAGE}@${DIGEST}"
```

The workflow runs on every push to the `main` branch. A few parts of it make keyless signing work:

* **`id-token: write`** lets the job request the OIDC token that Cosign exchanges for a signing certificate. The job also needs `packages: write` to push to GitHub Container Registry. The top-level `permissions: {}` removes every permission the job doesn't ask for.
* **The container image name** is your repository's name in lowercase, because GitHub Container Registry requires lowercase names.
* **`cosign sign --yes`** signs the container image by its digest, which the build step outputs. The digest always identifies the same container image, while a tag can later point to a different one. The `--yes` flag accepts the Sigstore terms of use without a prompt, because no one is present to answer one in CI.

The workflow pins each action to a version tag. For stronger protection against a tag being moved to different code, you can pin each action to a full commit SHA instead.

## Push the project and run the workflow

Commit the files and push them to your repository. Replace `[[GITHUB_USERNAME]]` with your GitHub username:

```sh
git init -b main
git add app.py Dockerfile .github/workflows/sign.yaml
git commit -m "Add a sample app and a signing workflow"
git remote add origin https://github.com/[[GITHUB_USERNAME]]/keyless-signing-demo.git
git push -u origin main
```

The push starts the workflow. On GitHub, open your repository's **Actions** tab and select the **Build and sign container image** run. When the run finishes, open the **Sign the container image** step. Its log ends with a line that names the registry Cosign pushed the signature to:

```output
Generating ephemeral keys...
Signing artifact...
Pushing signature to: ghcr.io/[[GITHUB_USERNAME]]/keyless-signing-demo
```

## Verify the signature

To verify the signature, tell Cosign which identity to expect. For a GitHub Actions workflow, the identity is the workflow file's URL plus the branch it ran on, and the OIDC issuer is GitHub's token service.

Run the following command. Replace `[[GITHUB_USERNAME]]` with your GitHub username. In the container image name, write your username in lowercase:

```sh
cosign verify \
  --certificate-identity https://github.com/[[GITHUB_USERNAME]]/keyless-signing-demo/.github/workflows/sign.yaml@refs/heads/main \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  ghcr.io/[[GITHUB_USERNAME]]/keyless-signing-demo
```

Cosign reports the checks it ran:

```output
Verification for ghcr.io/[[GITHUB_USERNAME]]/keyless-signing-demo:latest --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - Existence of the claims in the transparency log was verified offline
  - The code-signing certificate was verified using trusted certificate authority certificates
```

Cosign also prints the verified signature payload in JSON format, including the digest of the container image the signature covers.

If the identity doesn't match, for example because the workflow file has a different name or ran on a different branch, Cosign reports `none of the expected identities matched what was in the certificate` and lists the identity it found.

## Compare with a Chainguard Container

You verify a Chainguard Container the same way, with Chainguard's release workflow as the identity:

```sh
cosign verify \
  --certificate-identity https://github.com/chainguard-images/images/.github/workflows/release.yaml@refs/heads/main \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  cgr.dev/chainguard/python
```

The people who run your container image can now check its origin the same way you check Chainguard's. For the identities that sign Chainguard Containers in your organization's private registry, refer to [Verifying Chainguard Containers and metadata signatures with Cosign](/chainguard/containers/security-and-compliance/verifying-chainguard-images-and-metadata-signatures-with-cosign/).

## Clean up

When you're done, you can delete the `keyless-signing-demo` repository and its container image package on GitHub. The signature's entry in the Sigstore transparency log is permanent. It records the workflow identity, not your email address.

*An earlier version of this material was published in the [lab in chapter 5](https://learning.edx.org/course/course-v1:LinuxFoundationX+LFS182x+2T2022/block-v1:LinuxFoundationX+LFS182x+2T2022+type@sequential+block@5fb8482a3b764ce0903e2c424842d32f/block-v1:LinuxFoundationX+LFS182x+2T2022+type@vertical+block@2e3388391d6040f5beb5bacbf19f96f5) of the Linux Foundation [Sigstore course](https://learning.edx.org/course/course-v1:LinuxFoundationX+LFS182x+2T2022/home).*
