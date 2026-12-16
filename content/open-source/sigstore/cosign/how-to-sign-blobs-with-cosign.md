---
title: "How to sign blobs and standard files with Cosign"
linktitle: "Sign blobs and files"
type: "article"
description: "Use Cosign to sign non-container software artifacts"
lead: "Cosign can sign software artifacts beyond containers"
date: 2022-07-13T15:22:20+01:00
lastmod: 2026-12-10T00:00:00+00:00
draft: false
tags: ["Cosign", "Procedural"]
images: []
menu:
  docs:
    parent: "cosign"
weight: 40
toc: true
---

In addition to container images, [Cosign](https://docs.sigstore.dev/cosign/) can sign blobs (binary large objects), such as release binaries, scripts, and other files. Chainguard signs the releases of its open source tools this way, and [How to verify file signatures with Cosign](/open-source/sigstore/cosign/how-to-verify-file-signatures-with-cosign/) shows how to check them. This guide shows how to sign and verify your own files.

This tutorial assumes you have a Cosign key pair set up, which you can create by following [Sign with a key pair](/open-source/sigstore/cosign/an-introduction-to-cosign/#sign-with-a-key-pair) in the Introduction to Cosign guide.

Navigate to the directory that contains your `cosign.pub` and `cosign.key` key pair. Create an artifact (in this case, a text file) named `artifact` that contains the "hello, cosign" text:

```sh
echo "hello, cosign" > artifact
```

Cosign signs and verifies blobs with the `cosign sign-blob` and `cosign verify-blob` commands. To sign the file, pass your signing key and the name of the file to the `cosign sign-blob` command:

```sh
cosign sign-blob --key cosign.key --bundle artifact.sigstore.json artifact
```

Note that this command includes the `--bundle` flag, which writes everything required to verify the blob to a file named `artifact.sigstore.json`.

Cosign prompts you for the password for your signing key, then confirms that it wrote the bundle:

```output
Enter password for private key:
Using payload from: artifact
Signing artifact...
Wrote bundle to file artifact.sigstore.json
```

To verify the signature, run the `cosign verify-blob` command and pass in the public key, the bundle, and the name of your file:

```sh
cosign verify-blob --key cosign.pub --bundle artifact.sigstore.json artifact
```

Cosign confirms that the blob's signature was verified:

```output
Verified OK
```

You can also publish the artifact to a container registry such as Docker Hub. The following command creates a new repository named `artifact` in your Docker Hub account, but you can use any name you choose. Replace `[[DOCKER_HUB_USERNAME]]` with your Docker Hub username:

```sh
cosign upload blob -f artifact [[DOCKER_HUB_USERNAME]]/artifact
```

Cosign confirms that the file was uploaded and prints the digest of the resulting image:

```output
Uploading file from [artifact] to [index.docker.io/[[DOCKER_HUB_USERNAME]]/artifact:latest] with media type [text/plain]
File [artifact] is available directly at [index.docker.io/v2/[[DOCKER_HUB_USERNAME]]/artifact/blobs/sha256:dcf8ff…
Uploaded image to:
index.docker.io/[[DOCKER_HUB_USERNAME]]/artifact@sha256:d10846…
```

Being able to sign blobs provides you with the opportunity to sign README files and scripts rather than just container images. This can ensure that every piece of a software project is accounted for through signatures and provenance.

*An earlier version of this material was published in the [Cosign chapter](https://learning.edx.org/course/course-v1:LinuxFoundationX+LFS182x+2T2022/block-v1:LinuxFoundationX+LFS182x+2T2022+type@sequential+block@204b98f35bca48c194d1868e0356bef1/block-v1:LinuxFoundationX+LFS182x+2T2022+type@vertical+block@2f0ad9cb8f124a39ab555ac8bf1a114c) of the Linux Foundation [Sigstore course](https://learning.edx.org/course/course-v1:LinuxFoundationX+LFS182x+2T2022/home).*
