---
title: "Getting started with the Go Chainguard Container"
type: "article"
linktitle: "Go"
aliases:
- /chainguard/chainguard-images/getting-started/getting-started-go
- /chainguard/chainguard-images/getting-started/go/
- /chainguard/containers/getting-started/getting-started-go
- /chainguard/containers/getting-started/go/
- /chainguard/migration/migration-guides/migrating_go/
- /chainguard/chainguard-images/videos/migrating_go/
- /chainguard/migration/migrating_go/
- /chainguard/containers/videos/migrating_go/
- /get-started/migration/migration-guides/migrating_go/
- /chainguard/containers/migration/migration-guides/migrating_go/
description: "Learn how to build more secure Go applications with Chainguard's Go container images, featuring minimal attack surface and multi-stage build patterns for optimized runtime"
date: 2023-02-28T11:07:52+02:00
lastmod: 2026-12-17T00:00:00+00:00
tags: ["Chainguard Containers"]
draft: false
images: []
menu:
  docs:
    parent: "getting-started"
weight: 20
toc: true
---

Chainguard's [Go container image](https://images.chainguard.dev/directory/image/go/overview) provides a secure foundation for building Go applications. The `latest` variant is a minimal image with the Go toolchain, while the `latest-dev` variant adds a package manager and Bash for development workflows.

In this guide, we'll demonstrate how to build and execute Go applications using Chainguard Containers, using three examples from our [demos repository](https://github.com/chainguard-dev/edu-images-demos). In the first example, we'll build a CLI application using a Docker multi-stage build. In the second example, we'll build a web application, also using a Docker multi-stage build to obtain an optimized runtime. The third example shows how to build an image using [ko](https://ko.build/), a tool that enables you to build container images from Go programs and push them to container registries without requiring a Dockerfile.

The examples in this guide recommend executing Go binaries from one of our runtime Chainguard Containers, such as the [`glibc-dynamic`](https://images.chainguard.dev/directory/image/glibc-dynamic/overview) or [`static`](https://images.chainguard.dev/directory/image/static/overview) Chainguard Containers. This works because Go compiles applications to binaries, so a runtime container image doesn't need the Go toolchain.

{{< details "What is distroless?" >}}
{{< blurb/distroless >}}
{{< /details >}}

{{< details "What is Wolfi?" >}}
{{< blurb/wolfi >}}
{{< /details >}}

{{< details "What are multi-stage builds?" >}}
{{< blurb/multistage >}}
{{< /details >}}

{{< details "Chainguard Containers" >}}
{{< blurb/images >}}
{{< /details >}}

## Preparation

To follow this tutorial, you need Docker, Git, curl, and jq installed on your local machine. If you don't have Docker installed, you can download and install it from the [official Docker website](https://docs.docker.com/get-docker/). The third example is optional and needs [Go](https://go.dev/doc/install) and [ko](https://ko.build/install/). Follow each tool's installation instructions to install them.

### Cloning the demos repository

Start by cloning the demos repository to your local machine:

```shell
git clone https://github.com/chainguard-dev/edu-images-demos.git
```

Access the `go` folder in the repository:

```shell
cd edu-images-demos/go
```

The `go` folder contains three folders, one for each demo in this guide.

## Example 1: CLI application in multi-stage build

The following example demonstrates a command line application with support for flags and positional arguments. The application prints a modifiable greeting message and provides usage information if a user passes the wrong number of arguments or an unrecognized flag.

Start by accessing the `go-greeter` folder in the demos repository:

```shell
cd go-greeter
```

For reference, here is the content of the `Dockerfile` for this demo:

```Dockerfile
FROM cgr.dev/chainguard/go AS builder
COPY . /app
RUN cd /app && go build -o go-greeter .

FROM cgr.dev/chainguard/static
COPY --from=builder /app/go-greeter /usr/bin/
ENTRYPOINT ["/usr/bin/go-greeter"]
```

This Dockerfile does the following:

1. Start a build stage based on the `go:latest` container image and name it `builder`.
2. Copy the application files to the `/app` directory in the image.
3. Build the application in the `/app` directory.
4. Start a new build stage based on the `static:latest` image.
5. Copy the built application from the `builder` stage to the `/usr/bin` directory in the new image.
6. Set the entrypoint to the built application.

Run the following command to build the container image, tagging it `go-greeter`:

```shell
docker build . --pull -t go-greeter
```

You can now run the container image with the following command. The `--rm` option removes the container when it exits:

```shell
docker run --rm go-greeter
```

You should get output similar to the following:

```output
Hello, Linky 🐙!
```

You can also pass arguments to the application:

```shell
docker run --rm go-greeter -g Greetings "Chainguard user"
```

This produces the following output:

```output
Greetings, Chainguard user!
```

The application also prints usage instructions when you pass the `--help` flag or an invalid flag.

Because we used the `static` Chainguard Container as our runtime, the final container image only requires a few megabytes on disk:

```shell
docker inspect go-greeter | jq -c 'first' | jq .Size | numfmt --to iec --format "%8.4f"
```

```output
 4.5155M
```

The build stage uses the `go` Chainguard Container, which includes the full Go toolchain and takes about 1 GB on disk. The final image keeps only the compiled binary on top of the `static` Chainguard Container, so it takes about 4.5 MB. However, if your application is dynamically linked to shared objects, consider using the `glibc-dynamic` Chainguard Container for your runtime or take extra steps to build your Go binary statically. In the next example, we'll build a web application and use the `glibc-dynamic` Chainguard Container as the runtime.

## Example 2: Web application

The second example demonstrates a web application that serves HTTP requests. The application renders a simple message that changes based on the URI.

Start by accessing the `greet-server` folder in the Go demos repository:

```shell
cd ../greet-server
```

For reference, here is the content of the `Dockerfile` for this demo:

```Dockerfile
FROM cgr.dev/chainguard/go AS builder
COPY . /app
RUN cd /app && go build

FROM cgr.dev/chainguard/glibc-dynamic
COPY --from=builder /app/greet-server /usr/bin/

EXPOSE 8080

ENTRYPOINT ["/usr/bin/greet-server"]
```

Use the following command to build the container image, tagging it `greet-server`:

```shell
docker build . --pull -t greet-server
```

Now you can run the container image in the background with the following command:

```shell
docker run --rm -d --name greet-server -p 8080:8080 greet-server
```

Send a request to the application with `curl`. You can also visit `http://localhost:8080/` in a web browser:

```shell
curl http://localhost:8080/
```

The application responds with a greeting message:

```output
<!DOCTYPE html>
Hello, Linky 🐙!
```

The application uses the URI path as the name in the greeting. Try requesting `/Chainguard%20Customer`:

```shell
curl http://localhost:8080/Chainguard%20Customer
```

This time, the greeting includes the name from the URI:

```output
<!DOCTYPE html>
Hello, Chainguard Customer!
```

The application also shares version information at `http://localhost:8080/version`.

When you're finished, stop the container. Because you started it with the `--rm` option, Docker also removes it:

```shell
docker stop greet-server
```

## Example 3: Minimal Go Chainguard Container built with ko

In this example, we'll build a distroless Go Chainguard Container with [ko](https://ko.build/). ko offers fast container image builds for Go applications without requiring a Dockerfile. Additionally, ko produces [SBOMs](https://www.chainguard.dev/supply-chain-security-101/what-is-an-sbom) by default, so you can check what's in each image you build.

Start by accessing the `go-digester` folder in the Go demos repository:

```shell
cd ../go-digester
```

The `go-digester` demo uses the `go-containerregistry` library to print the digest of the latest build of a Chainguard Container, using `go` as the default image to pull the digest from, and with an optional parameter to specify a different container image name. If you have Go installed locally, you can run the application with:

```shell
go run main.go
```

You should get output similar to the following:

```output
The latest digest of the go Chainguard Image is sha256:b1a98d21d651e3dd0befbb97d467ead2854309e6abba271d6d71af303cc6fea1
```

Next, use ko to build an image that runs the application in `main.go`. By default, ko uses the `cgr.dev/chainguard/static` image as the base image for the build. You can override this by setting the `KO_DEFAULTBASEIMAGE` environment variable to a different base image.

Before building the container image, you'll need to set up the environment variable `KO_DOCKER_REPO`. This environment variable identifies where ko should push images that it builds. This is usually a remote registry like the GitHub Container registry or Docker Hub, but you can publish to your local machine for testing and demonstration purposes.

Run the following command to set the `KO_DOCKER_REPO` environment variable to your local machine:

```shell
export KO_DOCKER_REPO=ko.local
```

From the folder that contains `main.go`, run the following command to build the container image with ko. The `--base-import-paths` option names the image after the folder, `go-digester`, instead of adding a hash of the import path to the name:

```shell
ko build --base-import-paths .
```

Once you run this command, you'll receive output similar to the following:

```output
2026/12/17 22:54:18 Using base cgr.dev/chainguard/static:latest-tzdata@sha256:218b3cb8fca3cd3a092905bf31228eaa4f1f9e5c3034ebfb3939e2661b2fec44 for go-digester
2026/12/17 22:54:19 git doesn't contain any tags. Tag info will not be available
2026/12/17 22:54:19 Building go-digester for linux/amd64
2026/12/17 22:54:25 Loading ko.local/go-digester:e19343094aa8f615d3ee50e80ebb018d484015606c9cf3288b4d31edb8971116
2026/12/17 22:54:25 Loaded ko.local/go-digester:e19343094aa8f615d3ee50e80ebb018d484015606c9cf3288b4d31edb8971116
2026/12/17 22:54:25 Adding tag latest
2026/12/17 22:54:25 Added tag latest
ko.local/go-digester:e19343094aa8f615d3ee50e80ebb018d484015606c9cf3288b4d31edb8971116
```

At this point, ko has built your container image. Because the output of `ko build` is an image reference, you can pass it to other tools like Docker. You can learn more about [deployment with ko](https://ko.build/deployment/) and [Kubernetes integration](https://ko.build/features/k8s/) in the ko documentation.

We'll demonstrate running the container with Docker. Because ko tagged the image `latest`, you can refer to it as `ko.local/go-digester`:

```shell
docker run --rm ko.local/go-digester
```

You'll receive the same output as before, showing the digest of the Go container image:

```output
The latest digest of the go Chainguard Image is sha256:b1a98d21d651e3dd0befbb97d467ead2854309e6abba271d6d71af303cc6fea1
```

You can also pass in an optional argument to specify which Chainguard Container to pull the latest digest from:

```shell
docker run --rm ko.local/go-digester mariadb
```

```output
The latest digest of the mariadb Chainguard Image is sha256:96bb08b19fdc65fe80204cd63567f6ae3403c744be2a88b86b3b788a5e8b9187
```

## Advanced usage

{{< blurb/images-advanced image="Go" >}}
