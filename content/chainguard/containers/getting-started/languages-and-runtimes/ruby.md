---
title: "Getting started with the Ruby Chainguard Container"
linktitle: "Ruby"
aliases:
- /chainguard/chainguard-images/getting-started/getting-started-ruby
- /chainguard/chainguard-images/getting-started/ruby/
- /chainguard/containers/getting-started/getting-started-ruby
- /chainguard/containers/getting-started/ruby/
type: "article"
description: "Learn how to use Chainguard's Ruby container images for secure Ruby applications, including multi-stage builds for Rubygems and minimal runtime images"
date: 2023-05-10T11:07:52+02:00
lastmod: 2026-12-22T00:00:00+00:00
tags: ["Chainguard Containers"]
draft: false
images: []
menu:
  docs:
    parent: "getting-started"
weight: 70
toc: true
---

Chainguard's [Ruby container images](https://images.chainguard.dev/directory/image/ruby/versions) provide secure foundations for Ruby applications with minimal vulnerabilities through both development and production-ready distroless variants. These images significantly reduce attack surface compared to traditional Ruby base images while maintaining full compatibility with Ruby applications and the RubyGems ecosystem.

Ruby applications typically install third-party dependencies from [RubyGems](https://rubygems.org/), so a distroless image alone can't build them. Instead, use a [multi-stage Docker build](https://docs.docker.com/build/building/multi-stage/) that sets up the application in one of the `-dev` images.

In this guide, you'll build two example applications with Chainguard's Ruby container images. The first runs a demo with no external dependencies in a minimal image that contains only Ruby. The second uses a multi-stage Docker build to run a demo that installs gems with Bundler.

## Prerequisites

To follow this guide, you need the following on your local machine:

- [Docker](https://docs.docker.com/get-docker/), to build and run the examples.
- `curl`, to download each demo's data file.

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

## Example 1: Minimal Ruby container in a single-stage build

Start by creating a small command-line Ruby application to serve as a demo. This application has no external dependencies: it reads a text file of facts about octopuses and prints a random line from it. The demo is also available in the [demos repository](https://github.com/chainguard-dev/edu-images-demos/tree/main/ruby), if you want to review the source files before building it.

### Step 1: Set up the application

First, create a directory for your app, `octo-facts`, and move into it:

```shell
mkdir ~/octo-facts && cd ~/octo-facts
```

Next, create the application's entry point, `octo.rb`. The following command writes Ruby code that reads a random line from the `facts.txt` file and prints it to the terminal:

```shell
cat > octo.rb <<'EOF'
#!/usr/bin/env ruby

class OctoFact
  attr_accessor :source

  def initialize(source = "facts.txt")
    @source = source
  end

  def random_line
    puts File.readlines(@source).sample
  end
end

if __FILE__ == $0
  fact = OctoFact.new
  fact.random_line
end
EOF
```

Next, download the `facts.txt` file with `curl`. You can [inspect the file's contents](https://raw.githubusercontent.com/chainguard-dev/edu-images-demos/main/ruby/octo-facts/facts.txt) before downloading it to make sure it's safe. Run the command from the same directory as your `octo.rb` script:

```shell
curl -O https://raw.githubusercontent.com/chainguard-dev/edu-images-demos/main/ruby/octo-facts/facts.txt
```

With all files in place, run the demo with Docker. The following command uses the same base image as the Dockerfile in the next step. It mounts the current directory at `/work` inside the container, then runs the `octo.rb` script:

```shell
docker run --rm -v ${PWD}:/work cgr.dev/chainguard/ruby octo.rb
```

The output is a random fact about octopuses, like this one:

```output
Octopuses have decentralized brains.
```

In the next step, you'll create a Dockerfile to build and run the demo.

### Step 2: Create the Dockerfile

With the demo ready, set up a Dockerfile to build a custom image for your Ruby application. The Dockerfile does the following:

1. Starts a new image based on the `cgr.dev/chainguard/ruby:latest` container image.
2. Sets the working directory to `/app`.
3. Copies the application files to the working directory.
4. Sets the container's entry point to `ruby octo.rb`.

From the directory with the application files, create the `Dockerfile`:

```shell
cat > Dockerfile <<'EOF'
FROM cgr.dev/chainguard/ruby:latest

WORKDIR /app

COPY octo.rb facts.txt ./

ENTRYPOINT [ "ruby", "octo.rb" ]
EOF
```

Next, build the container image:

```shell
docker build . --pull -t octo-ruby-demo
```

When the build finishes, run the container:

```shell
docker run --rm octo-ruby-demo
```

The output is a random octopus fact, as before.

## Example 2: Multi-stage build for Ruby application runtime

This example shows how to containerize an application that installs third-party dependencies. It uses a [Docker multi-stage build](https://docs.docker.com/build/building/multi-stage/) that builds the application in the `cgr.dev/chainguard/ruby:latest-dev` development image and runs it in the `cgr.dev/chainguard/ruby:latest` distroless image.

The demo uses the [rainbow](https://rubygems.org/gems/rainbow) Ruby gem to print a colorful quote to the command line, inspired by _cowsay_.

### Step 1: Set up the application

First, create a directory for your app, `linky-says`, and move into it:

```shell
mkdir ~/linky-says && cd ~/linky-says
```

Then, create a Gemfile that requires the rainbow gem:

```shell
cat > Gemfile <<'EOF'
source 'https://rubygems.org'

gem 'rainbow'
EOF
```

Next, create a Ruby script called `linky.rb`. Its code prints a quote provided at runtime, followed by an ASCII drawing of Linky from a `linky.txt` file in the same directory as the script. The quote's words alternate randomly between purple and magenta:

```shell
cat > linky.rb <<'EOF'
#!/usr/bin/env ruby

require 'rainbow'
Rainbow.enabled = true

class Linky
  def says(message = "Hello World")
    colors = [:purple, :magenta]
    words = message.split(" ")

    print "\n ".ljust(40, " ")
    words.each do |n|
      print Rainbow(n).color(colors.sample) + " "
    end

    print "\n"
    puts File.readlines('linky.txt')
  end
end

if __FILE__ == $0
  linky = Linky.new
  inputArray = ARGV
  message = inputArray.length > 0 ? inputArray.join(' ') : "Hello Wolfi"
  linky.says(message)
end
EOF
```

Next, download the ASCII `linky.txt` file with `curl`. You can [inspect the file's contents](https://raw.githubusercontent.com/chainguard-dev/edu-images-demos/main/ruby/linky-says/linky.txt) before downloading it to make sure it's safe. Run the command from the same directory as your `linky.rb` script:

```shell
curl -O https://raw.githubusercontent.com/chainguard-dev/edu-images-demos/main/ruby/linky-says/linky.txt
```

With everything in place, you can create the Dockerfile that installs the application's dependencies and runs your Ruby script.

### Step 2: Create the Dockerfile

To install gems and still keep the final container _distroless_, the build has two stages. The first stage builds the application with the `dev` image variant, a Wolfi-based image that includes the `gem` executable, Bundler, and other development tools. The second stage builds the final container from the distroless Ruby image, which has neither the `gem` executable nor a shell.

The Dockerfile does the following:

1. Starts a new build stage based on the `cgr.dev/chainguard/ruby:latest-dev` container image and names it `builder`.
2. Sets environment variables that define the default location of installed gems.
3. Copies the Gemfile from the current directory to the `/work` location in the container.
4. Installs Bundler and runs `bundle install`.
5. Starts a new build stage based on the `cgr.dev/chainguard/ruby:latest` image.
6. Sets environment variables that define the default location of installed gems.
7. Copies the build artifacts from `builder` into the final container.
8. Copies the `linky.rb` and `linky.txt` files into the final container.
9. Sets the application entry point to `ruby linky.rb`.

Create the `Dockerfile`:

```shell
cat > Dockerfile <<'EOF'
FROM cgr.dev/chainguard/ruby:latest-dev AS builder

ENV GEM_HOME=/work/vendor
ENV GEM_PATH=${GEM_PATH}:/work/vendor
COPY Gemfile /work/
RUN gem install bundler && bundle install

FROM cgr.dev/chainguard/ruby:latest

ENV GEM_HOME=/work/vendor
ENV GEM_PATH=${GEM_PATH}:/work/vendor

COPY --from=builder /work/ /work/
COPY linky.rb linky.txt /work/

ENTRYPOINT [ "ruby", "linky.rb" ]
EOF
```

Build the image:

```shell
docker build . --pull -t linky-says
```

When the build finishes, run the container:

```shell
docker run --rm linky-says Wolfi says hi
```

The output looks like this, with the quote's words in purple or magenta:

```output

                                       Wolfi says hi
                   @@@
              @@@*******@@@              /
           @@%**@@@@*******@@@          /
          @@*@@***********///@@        /
         @*************///////&@      /
        @@*****%@@@**////@@@&//@@    /
        @*****@**##@////@//##@//@   /
        @@*****@@@@//////@@@@//@@  /
      ,@@@@***////////////////@@@@,
 @@@*******/////////////////////(((((@@@
 @*******//////////////////////((((((((@
    @@@/////////@///////@///(((((%@@@
     #@///////@@@///////@@@((((((#@
         @@@    /@@///@@,    @@@

```

To check what the multi-stage build added, compare the number of layers in the `ruby:latest` image and in your image:

```shell
docker image inspect --format '{{len .RootFS.Layers}}' cgr.dev/chainguard/ruby:latest linky-says
```

The output lists the `ruby:latest` image's layer count first:

```output
11
13
```

Your image has two more layers than `ruby:latest`. Only the last `FROM` stage of a Dockerfile makes up the final image, so the build adds two layers on top of `ruby:latest`: one for each `COPY` instruction that copies the application's dependencies and files into the final image.

A stage carries over nothing from an earlier stage unless you copy it with a `COPY` instruction, so the final image holds only what the application needs to run. A final image without shell tools or interactive language interpreters is also more secure.

## Advanced usage

{{< blurb/images-advanced image="Ruby" >}}
