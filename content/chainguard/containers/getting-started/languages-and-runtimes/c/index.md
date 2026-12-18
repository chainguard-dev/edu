---
title: "Getting started with the C/C++ Chainguard Containers"
type: "article"
linktitle: "C/C++"
aliases:
- /chainguard/chainguard-images/getting-started/getting-started-c
- /chainguard/chainguard-images/getting-started/getting-started-c++
- /chainguard/chainguard-images/getting-started/c/
- /chainguard/containers/getting-started/getting-started-c
- /chainguard/containers/getting-started/getting-started-c++
- /chainguard/containers/getting-started/c/
description: "Learn how to compile and run C/C++ applications using Chainguard's security-hardened containers with minimal CVEs and optimized runtime environments"
date: 2024-07-30T15:54:33+00:00
lastmod: 2026-12-18T00:00:00+00:00
tags: ["Chainguard Containers"]
draft: false
images: []
menu:
  docs:
    parent: "getting-started"
weight: 10
toc: true
---

Chainguard provides security-hardened container images for C and C++ development, offering minimal runtime environments with significantly reduced vulnerabilities compared to traditional base images. Built on Chainguard's own OS, these containers enable more secure deployment of compiled programs through purpose-built images for different linking scenarios. This guide demonstrates three approaches to compiling and running C/C++ applications using Chainguard's specialized containers.

The container image with which you choose to run your compiled program depends on the nature of your binaries. Static binaries can be executed in the minimal `static` Chainguard Container, while dynamically linked binaries can be run in the `glibc-dynamic` Chainguard Container. For this demonstration, you'll first compile a C binary using the `gcc-glibc` Chainguard Container, and then learn how to use a multi-stage build to run the resulting binary in the `glibc-dynamic` image. You'll also cover an example showing the multi-stage build process for the C++ programming language. To learn more about the differences between these container images, read our article on [Choosing a container for your compiled programs](/chainguard/containers/concepts/choosing-a-base-container/).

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

## Video

The content in this article is also available as a video.

{{< youtube g7fCIRJ8_pE >}}

## Prerequisites

To follow along with this guide, you need [Docker Engine](https://docs.docker.com/engine/install/) and the `gcc` and `g++` compilers from the [GNU Compiler Collection](https://gcc.gnu.org/) installed on your machine. You can find the code and Dockerfiles used in our [Containers demos GitHub repository](https://github.com/chainguard-dev/edu-images-demos/tree/main/c).

## Example 1 --- Minimal C Chainguard Container

### Step 1: Set up a demo application

To start, create a demo C application to run in your container. First, create a folder for your demo files. The following command creates a new directory, `cguide`, and moves into it:

```sh
mkdir -p ~/cguide && cd ~/cguide
```

Within this directory, create a file named `hello.c` to hold the code for your first program. The following command writes a "Hello, world!" application to the file:

```sh
cat > hello.c <<'EOF'
/* Chainguard Docs (www.chainguard.dev/docs)
*  Getting Started with the C/C++ Chainguard Containers
*  Examples 1 & 2 - C
*/

#include <stdio.h>

// Main Function
int main(){
 printf("Hello, world!\n");
 printf("I am a demo from Chainguard Docs.\n");
 printf("My code was written in C.\n");

 return 0;
}
EOF
```

Next, compile this file with `gcc`. The `-Wall` flag enables common compiler warnings, and the `-o` flag names your executable `hello`:

```sh
gcc -Wall -o hello hello.c
```

Once your program has compiled, you can run it with the following command:

```sh
./hello
```

If the program runs successfully, it prints the "Hello, world!" output in your terminal:

```Output
Hello, world!
I am a demo from Chainguard Docs.
My code was written in C.
```

Now that you've tested your example program locally, compile and run it inside a container image.

### Step 2: Create the Dockerfile

An advantage of choosing to run your code inside of containerized environments is portability. In the previous step, `gcc` compiled the binary to run on your machine. However, if you ran this binary on a different operating system, it might not run properly. A container runs your program the same way on every machine, because the containerized environment is consistent across platforms.

Begin by creating a Dockerfile called `Dockerfile1` for your container image. This Dockerfile does the following:

1. Use the `gcc-glibc:latest` Chainguard Container as the base image.
2. Create and set the current working directory to `/home/build`.
3. Copy the `hello.c` program code to the current directory.
4. Compile the program and name it `hello`.
5. Copy the compiled binary to `/usr/bin`.
6. Set the image to run as a non-root user.
7. Execute the compiled binary when the container starts.

Run the following command to create the Dockerfile:

```sh
cat > Dockerfile1 <<'EOF'
# Example 1 - Single Stage Build for C

FROM cgr.dev/chainguard/gcc-glibc:latest

RUN ["mkdir", "/home/build"]
WORKDIR /home/build

COPY hello.c ./

RUN ["gcc", "-Wall", "-o", "hello", "hello.c"]
RUN ["cp", "hello", "/usr/bin/hello"]

USER 65532

ENTRYPOINT ["/usr/bin/hello"]
EOF
```

Next, use the Dockerfile you just created to build a container image named `example1` by running the following command. The `-f` flag specifies the Dockerfile to build from, and the `-t` flag tags your image with a meaningful name:

```sh
docker build -f Dockerfile1 -t example1:latest .
```

With your container image built, run it with the following command:

```sh
docker run --name example1 example1:latest
```

The output in your terminal is identical to that of the binary you compiled locally:

```Output
Hello, world!
I am a demo from Chainguard Docs.
My code was written in C.
```

The next example shows an alternative way to run your binary using a multi-stage build.

## Example 2 --- Multi-stage build for C applications

In our first example, you successfully compiled and executed your C binary in the `gcc-glibc` image. To go a step further, you can use a multi-stage build, which lets you compile your program in one image and run it in another.

A multi-stage build gives you more control over your final image, as you can transfer your program to an image with a smaller footprint after build time to reduce your program's attack surface. The `glibc-dynamic` image, which you'll use as the second stage in the build, doesn't contain `gcc`. Because of this, an attacker who tampers with the image can't use it to compile a malicious binary.

### Create the Dockerfile

Next, create a new Dockerfile called `Dockerfile2`. This time, the Dockerfile does the following:

1. Use the `gcc-glibc` Chainguard Container as the builder stage.
2. Create and set the current working directory to `/home/build`.
3. Copy your example `hello.c` program code to the current directory.
4. Compile the program using `gcc` and name it `hello`.
5. Begin a new stage using the `glibc-dynamic` Chainguard Container.
6. Copy the compiled binary to `/usr/bin` from the builder stage.
7. Set the image to run as a non-root user.
8. Execute your binary from the `glibc-dynamic` image when the container starts.

Run the following command to create the Dockerfile:

```sh
cat > Dockerfile2 <<'EOF'
# Example 2 - Multi-Stage Build for C

FROM cgr.dev/chainguard/gcc-glibc:latest AS builder

RUN ["mkdir", "/home/build"]
WORKDIR /home/build

COPY hello.c ./

RUN ["gcc", "-Wall", "-o", "hello", "hello.c"]

FROM cgr.dev/chainguard/glibc-dynamic:latest

COPY --from=builder /home/build/hello /usr/bin/

USER 65532

ENTRYPOINT ["/usr/bin/hello"]
EOF
```

With the new Dockerfile created, you can build the image. Run the following command in your terminal to build your multi-stage image:

```sh
docker build -f Dockerfile2 -t example2:latest .
```

With your image built, run it with the following command:

```sh
docker run --name example2 example2:latest
```

The output in your terminal is identical to that of the previous example:

```Output
Hello, world!
I am a demo from Chainguard Docs.
My code was written in C.
```

Having your program execute from a smaller container image with fewer packages reduces your potential attack surface, making it a more secure approach for production-facing builds.

## Example 3 --- Multi-stage build for C++ applications

So far, our demonstrations have featured a program coded in C. A similar image building process applies to binaries compiled for the C++ programming language.

### Step 1: Set up a demo application

In your terminal, create a new file called `hello.cpp` that holds the following C++ code. This code displays a greeting saying that it was written in C++.

```sh
cat > hello.cpp <<'EOF'
/* Chainguard Docs (www.chainguard.dev/docs)
*  Getting Started with the C/C++ Chainguard Containers
*  Example 3 - C++
*/

#include <iostream>
using namespace std;

// Main Function
int main(){
    cout << "Hello, world!\n";
    cout << "I am a demo from Chainguard Docs.\n";
    cout << "My code was written in C++.\n";

    return 0;
}
EOF
```

You can now compile your C++ program using `g++`. Run the following command in your terminal to compile the program. As before, `-Wall` enables common compiler warnings, and `-o` names the resulting binary `hello`:

```sh
g++ -Wall -o hello hello.cpp
```

Now you can test your compiled binary:

```sh
./hello
```

The program prints the following output in your terminal:

```Output
Hello, world!
I am a demo from Chainguard Docs.
My code was written in C++.
```

Now that you have confirmed that your C++ program executes, you are ready to build it inside of a container image.

### Step 2: Create the Dockerfile

With a working C++ example, you can compile and run your program using a multi-stage build. Create a new file named `Dockerfile3`. This Dockerfile does the following:

1. Use the `gcc-glibc` Chainguard Container as the builder stage.
2. Create and set the current working directory to `/home/build`.
3. Copy your example `hello.cpp` program code to the current directory.
4. Compile the program using `g++` and name it `hello`.
5. Begin a new stage using the `glibc-dynamic` Chainguard Container.
6. Copy the compiled binary to `/usr/bin` from the builder stage.
7. Set the image to run as a non-root user.
8. Execute your binary from the `glibc-dynamic` image when the container starts.

Run the following command to create the Dockerfile:

```sh
cat > Dockerfile3 <<'EOF'
# Example 3 - Multi-Stage Build for C++

FROM cgr.dev/chainguard/gcc-glibc:latest AS builder

RUN ["mkdir", "/home/build"]
WORKDIR /home/build

COPY hello.cpp ./

RUN ["g++", "-Wall", "-o", "hello", "hello.cpp"]

FROM cgr.dev/chainguard/glibc-dynamic:latest

COPY --from=builder /home/build/hello /usr/bin/

USER 65532

ENTRYPOINT ["/usr/bin/hello"]
EOF
```

With your new Dockerfile created, you can build the container image. Run the following command in your terminal to build your multi-stage C++ image:

```sh
docker build -f Dockerfile3 -t example3:latest .
```

With your image built, run it with the following command:

```sh
docker run --name example3 example3:latest
```

The output in your terminal is identical to that of the C++ binary you compiled locally:

```Output
Hello, world!
I am a demo from Chainguard Docs.
My code was written in C++.
```

With that, you have successfully performed a multi-stage image build for both C and C++ programs.

## Clean up

After you complete the previous examples, containers, images, and files remain on your local machine. This section shows you how to remove them.

Remove the containers you built with the following command:

```sh
docker container rm example1 example2 example3
```

Then remove their container images:

```sh
docker image rm example1:latest example2:latest example3:latest
```

To remove the directory containing your Dockerfiles, binaries, and program code, run the following command:

```sh
rm -r ~/cguide
```

These commands remove everything this guide created on your machine.

## Advanced usage

{{< blurb/images-advanced image="C/C++" >}}
