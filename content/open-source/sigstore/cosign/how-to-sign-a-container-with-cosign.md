---
title: "How to sign a container image with Cosign"
linktitle: "Sign a container image"
type: "article"
lead: "Container image signing using Cosign"
description: "Signing container images with Cosign"
date: 2022-07-13T13:26:54+01:00
lastmod: 2026-12-10T00:00:00+00:00
draft: false
tags: ["Cosign", "Procedural"]
images: []
menu:
  docs:
    parent: "cosign"
weight: 30
toc: true
---

Chainguard signs every Chainguard Container with [Cosign](https://docs.sigstore.dev/cosign/), so you can [verify](/open-source/sigstore/cosign/an-introduction-to-cosign/#verify-a-chainguard-container-with-cosign) that a container image came from Chainguard and hasn't changed since. When you build your own container images on top of Chainguard Containers, you can sign them the same way, so the people who run your container images can verify them too.

This guide builds a small container image on a Chainguard Container, publishes it to a registry, signs it with Cosign, and verifies the signature. The same steps work for any artifact you can publish to a container registry. To sign files that aren't in a registry, refer to [How to sign blobs and standard files with Cosign](/open-source/sigstore/cosign/how-to-sign-blobs-with-cosign/).

## Prerequisites

Before beginning this section, ensure that you have Docker installed and that you are running Docker Desktop if that is relevant for your operating system. For guidance on installing and using Docker, refer to the [official Docker documentation](https://docs.docker.com/get-docker/). To push to the Docker container registry, you need a [Docker Hub account](https://hub.docker.com/signup). If you are familiar with using a different container registry, feel free to use that instead.

You also need Cosign installed, which you can set up by following [How to install Cosign](/open-source/sigstore/cosign/how-to-install-cosign/).

## Creating a container image

Set a variable to your Docker Hub username to use in later commands. Replace `[[DOCKER_HUB_USERNAME]]` with your username. If you're using a registry other than Docker Hub, use your username for that registry:

```sh
DH_USERNAME=[[DOCKER_HUB_USERNAME]]
```

Create a directory called `hello-container` and move into it:

```sh
mkdir -p ~/hello-container && cd ~/hello-container
```

Next, create the Dockerfile that describes the container image. It's essentially a "Hello, World" container image for demonstration purposes. Create the `Dockerfile` with the following command:

```sh
cat > Dockerfile <<'EOF'
FROM cgr.dev/chainguard/wolfi-base
CMD ["echo", "Hello, Cosign!"]
EOF
```

This file builds the container image on `wolfi-base`, a minimal Chainguard Container. When the container runs, it prints a "Hello, Cosign!" message onto the command-line interface.

## Building and running the container image

Within the same `hello-container` directory, you can build the container image. Tag the image with your username and the image name, since you're going to publish it to a registry:

```sh
docker build -t $DH_USERNAME/hello-container .
```

If you receive an error message or a "failed" message, check that your user is part of the `docker` group and that you have the right permissions to run Docker. For testing, you may also try to run the preceding command with `sudo`.

If there are no errors, the output shows that your build succeeded:

```output
=> => naming to docker.io/[[DOCKER_HUB_USERNAME]]/hello-container
```

At this point your container image is built, and you can verify that it works as expected by running a container from it:

```sh
docker run $DH_USERNAME/hello-container
```

The container prints the echo message you added to the Dockerfile:

```output
Hello, Cosign!
```

You can further confirm that the Docker container is among your listed containers by listing all of your containers, including stopped ones:

```sh
docker ps -a
```

```output
CONTAINER ID   IMAGE             COMMAND                  CREATED          STATUS                     PORTS     NAMES
c828db494203   hello-container   "echo 'Hello, Cosign…"   13 seconds ago   Exited (0) 9 seconds ago             confident_lamarr
```

Your output is similar to the preceding example, but with different timestamps and a different name.

Now that you have built your container image and are satisfied that it is working as expected, you can publish and sign it.

## Publishing the container image to a registry

This guide publishes the container image to Docker Hub. If you're using a different registry, the steps are similar.

At this point, you can access the Docker container registry at [hub.docker.com](https://hub.docker.com/) and create a new repository under your username called `hello-container`. This guide makes it public, but you can make it private if you prefer. If you're happy for it to be public, you can skip this step, because pushing the container image creates the repository. In any case, you can delete the repository once you are satisfied that you have signed the container image.

Once this is set up, you can push the container image you created to the Docker Hub repository:

```sh
docker push $DH_USERNAME/hello-container
```

You should be able to now access your published container image via your Docker Hub account. After you confirm that it's there, you're ready to sign it.

## Signing the container image and pushing the signature to a registry

Now that the container image is in a registry (in this example, Docker Hub), you are ready to sign it and push that signature to the registry.

Sign the container image by its digest rather than its tag. A tag can later point to a different container image, but a digest always identifies the same one, and Cosign warns that signing by tag will be removed in a future release. The following command saves the digest of the container image you pushed to a variable:

```sh
DIGEST=$(docker inspect --format='{{index .RepoDigests 0}}' $DH_USERNAME/hello-container)
```

Pass the digest to `cosign sign`. This example uses keyless signing, so you don't need a key pair:

```sh
cosign sign $DIGEST
```

Cosign asks you to agree to have your information stored in the transparency log, then takes you through an OIDC workflow:

```output
    The sigstore service, hosted by sigstore a Series of LF Projects, LLC, is provided pursuant to the Hosted Project Tools Terms of Use, available at https://lfprojects.org/policies/hosted-project-tools-terms-of-use/.
    Note that if your submission includes personal data associated with this signed artifact, it will be part of an immutable record.
    This may include the email address associated with the account with which you authenticate your contractual Agreement.
    This information will be used for signing this artifact and will be stored in public transparency logs and cannot be removed later, and is subject to the Immutable Record notice at https://lfprojects.org/policies/hosted-project-tools-immutable-records/.

By typing 'y', you attest that (1) you are not submitting the personal data of any other person; and (2) you understand and agree to the statement and the Agreement terms at the URLs listed above.
Are you sure you would like to continue? [y/N] y
Your browser will now be opened to:
...
```

After you type `y`, a browser window opens and asks you to log in to Sigstore. Cosign then pushes the signature to the registry and attaches it to the container image.

{{< note >}}
The email address tied to the account you log in with becomes permanently and publicly visible in the Rekor transparency log. This tells others that you signed the artifact, so choose your login account with that in mind.
{{< /note >}}

To confirm that the signature is attached, list the artifacts attached to the container image with `cosign tree`:

```sh
cosign tree $DIGEST
```

The output lists the signature as an artifact attached through an OCI referrer:

```output
📦 Supply Chain Security Related artifacts for an image: index.docker.io/[[DOCKER_HUB_USERNAME]]/hello-container@sha256:...
└── 🔗 https://sigstore.dev/cosign/sign/v1 artifacts via OCI referrer: index.docker.io/[[DOCKER_HUB_USERNAME]]/hello-container@sha256:...
   └── 🍒 sha256:...
```

`cosign tree` shows that a signature is attached, but not who created it or whether it's valid. To check both, verify the signature.

## Verify a container image's signature

This section verifies the container image you just pushed, but the same steps work for any other signed container image. While you're more likely to verify signatures in workloads than by hand, it is still helpful to understand how everything works and is formatted.

Use Cosign to verify that the signature exists in the transparency log and matches the signer you expect. To verify the entry, use the identity flags `--certificate-identity`, which corresponds to the email address of the signer, and `--certificate-oidc-issuer`, which corresponds to the OIDC provider that the signer used. For example, the following command verifies a signature made with a Gmail account, which uses Google as the OIDC issuer:

```sh
cosign verify \
    --certificate-identity username@gmail.com \
    --certificate-oidc-issuer https://accounts.google.com \
    $DH_USERNAME/hello-container
```

Cosign reports that the claims were validated:

```output
Verification for index.docker.io/[[DOCKER_HUB_USERNAME]]/hello-container:latest --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - Existence of the claims in the transparency log was verified offline
  - The code-signing certificate was verified using trusted certificate authority certificates
```

Cosign also prints the verified signature payload in JSON format. The payload includes the digest of the container image, which is how you can be sure the signature covers the correct container image.

The people who run your container image can verify it with the same command, using your identity and OIDC issuer. This is the same check you run when you verify a Chainguard Container, with Chainguard's signing identity in place of yours.

*An earlier version of this material was published in the [Cosign chapter](https://learning.edx.org/course/course-v1:LinuxFoundationX+LFS182x+2T2022/block-v1:LinuxFoundationX+LFS182x+2T2022+type@sequential+block@204b98f35bca48c194d1868e0356bef1/block-v1:LinuxFoundationX+LFS182x+2T2022+type@vertical+block@2f0ad9cb8f124a39ab555ac8bf1a114c) of the Linux Foundation [Sigstore course](https://learning.edx.org/course/course-v1:LinuxFoundationX+LFS182x+2T2022/home).*
