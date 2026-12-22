---
title: "Getting started with the PHP Chainguard Container"
type: "article"
linktitle: "PHP"
aliases:
- /chainguard/chainguard-images/getting-started/getting-started-php
- /chainguard/chainguard-images/getting-started/php/
- /chainguard/containers/getting-started/getting-started-php
- /chainguard/containers/getting-started/php/
description: "Learn how to use Chainguard's PHP container images for secure web applications, featuring FPM and CLI variants with minimal vulnerabilities and reduced attack surface"
date: 2023-01-09T11:07:52+02:00
lastmod: 2026-12-22T00:00:00+00:00
tags: ["Chainguard Containers"]
draft: false
images: []
menu:
  docs:
    parent: "getting-started"
weight: 50
toc: true
---

Chainguard's PHP container images provide secure foundations for PHP applications with minimal vulnerabilities compared to traditional PHP images. These images come in multiple variants: the `latest-fpm` variant for serving web applications through FastCGI, the `latest` variant for CLI applications, and development variants that include additional tools for building and debugging PHP workloads.

In this guide, you'll set up a demo application and use Chainguard Containers to develop, build, and run PHP applications.

## Prerequisites

To follow this guide, you need the following on your local machine:

- [Docker](https://docs.docker.com/get-docker/), including Docker Compose for the PHP-FPM example.
- [Git](https://git-scm.com/downloads), to clone the demos repository.
- `curl`, to send requests to the PHP-FPM example.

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

## 1. Set up a CLI demo application

Start by getting the demo application ready. This CLI app generates random names from lists of animals and adjectives. The app has one dependency, [minicli](https://github.com/minicli/minicli), a minimalist CLI framework for PHP, which you'll install with Composer.

Clone the demos repository to your local machine:

```shell
git clone https://github.com/chainguard-dev/edu-images-demos.git
```

Locate the `namegen` demo and navigate into its directory:

```shell
cd edu-images-demos/php/namegen
```

You can use the `php:latest-dev` image variant with a volume to install application dependencies with Composer. The command runs as the `root` user so it can write to the volume mounted in the container:

```shell
docker run --rm -v ${PWD}:/app --entrypoint composer --user root \
    cgr.dev/chainguard/php:latest-dev \
    install --no-progress --no-dev --prefer-dist
```

You'll get output like this, showing that Composer installed the `minicli/minicli` package:

```output
Installing dependencies from lock file
Verifying lock file contents can be installed on current platform.
Package operations: 1 install, 0 updates, 0 removals
  - Downloading minicli/minicli (4.2.0)
  - Installing minicli/minicli (4.2.0): Extracting archive
Generating autoload files
1 package you are using is looking for funding.
Use the `composer fund` command to find out more!
```

Composer ran as `root`, so it created the new files as `root`. Next, make your user the owner of the files.

On Linux, run the following:

```shell
sudo chown -R ${USER}:${USER} .
```

On macOS, run the following:

```shell
sudo chown -R ${USER} .
```

The application is ready to run. The `namegen` script contains the following code:

```php
#!/usr/bin/php
<?php

require __DIR__ . '/vendor/autoload.php';

use Minicli\App;

$app = new App();

$app->registerCommand('get', function () use ($app) {

    $animals = [ 'turtle', 'seagull', 'octopus', 'shark', 'whale', 'dolphin', 'walrus', 'penguin', 'seahorse'];
    $adjectives = [ 'ludicrous', 'mischievous', 'graceful', 'fortuitous', 'charming', 'ravishing', 'gregarious'];

    $app->info($adjectives[array_rand($adjectives)] . '-' . $animals[array_rand($animals)]);
});

$app->runCommand($argv);

```

Run the app to test it:

```shell
docker run --rm -v ${PWD}:/work \
    cgr.dev/chainguard/php:latest \
    /work/namegen get
```

The command outputs a random name combination:

```output
ludicrous-walrus
```

In the next step, you'll build the application in a multi-stage Dockerfile.

## 2. Build a distroless container for the application

Next, build a distroless container for the application. To install dependencies with Composer, the build has **two** stages:

1. The first stage builds the application with the development variant, a Wolfi-based image that includes Composer and other useful tools for development.
2. The second stage creates the final container. That container is based on the distroless PHP Wolfi image, which means it doesn't come with Composer or even a shell.

The demo includes the following `Dockerfile`:

```Dockerfile
FROM cgr.dev/chainguard/php:latest-dev AS builder
USER root
COPY . /app
RUN chown -R php /app
USER php
RUN cd /app && \
    composer install --no-progress --no-dev --prefer-dist

FROM cgr.dev/chainguard/php:latest
COPY --from=builder /app /app

ENTRYPOINT [ "php", "/app/namegen" ]
```

This Dockerfile does the following:

1. Start a new build stage based on the `php:latest-dev` container image and name it `builder`.
2. Copy files from the current directory to the `/app` location in the container.
3. Enter the `/app` directory and run `composer install` to install any dependencies.
4. Start a new build stage based on the `php:latest` image.
5. Copy the application from the `builder` stage.
6. Set the application as the entry point for this container.

Build the image:

```shell
docker build . --pull -t php-namegen
```

When the build finishes, run the container:

```shell
docker run --rm php-namegen get
```

The output is a random name combination, as before:

```output
fortuitous-octopus
```

To check what the multi-stage build added, compare the number of layers in the `php:latest` image and in your image:

```shell
docker image inspect --format '{{len .RootFS.Layers}}' cgr.dev/chainguard/php:latest php-namegen
```

The output lists the `php:latest` image's layer count first:

```output
11
12
```

Your image has one more layer than `php:latest`. Only the last `FROM` stage of a Dockerfile makes up the final image, so the build adds a single layer on top of `php:latest`: the one from the `COPY` instruction that copies the application from the build stage.

A stage carries over nothing from an earlier stage unless you copy it, so the final image holds only what the application needs to run.

## 3. Run the PHP-FPM image variant

The `latest-fpm` image variant runs PHP applications over FastCGI, behind a web server such as Nginx. In this section, you'll run a Docker Compose setup using the `latest-fpm` image variant and Chainguard's `nginx` container image.

The `namegen-api` demo is a variation of the previous demo, but it serves the random name generation over HTTP. The application responds with a JSON payload containing the animal and adjective combination, and accepts an optional `animal` parameter to specify the animal for the final suggested name.

The `namegen-api` folder sits next to the `namegen` folder in the `edu-images-demos` repository. If your terminal is still in the `namegen` folder, move to `namegen-api`:

```shell
cd ../namegen-api
```

The `index.php` file contains the following code:

```php
<?php

$animals = [ 'turtle', 'seagull', 'octopus', 'shark', 'whale', 'dolphin', 'walrus', 'penguin', 'seahorse'];
$adjectives = [ 'ludicrous', 'mischievous', 'graceful', 'fortuitous', 'charming', 'ravishing', 'gregarious'];

$chosenAdjective = $adjectives[array_rand($adjectives)];
$chosenAnimal = $_GET['animal'] ?? $animals[array_rand($animals)];

echo json_encode(['animal' => $chosenAnimal, 'adjective' => $chosenAdjective]);
```

To serve this application over HTTP, the demo uses the `latest-fpm` image variant in a Docker Compose setup. The `namegen-api` folder includes the following `docker-compose.yaml` file:

```yaml
services:
  app:
    image: cgr.dev/chainguard/php:latest-fpm
    restart: unless-stopped
    working_dir: /app
    volumes:
      - ./:/app

  nginx:
    image: cgr.dev/chainguard/nginx
    restart: unless-stopped
    ports:
      - 8000:80
    volumes:
      - ./:/app
      - ./nginx.conf:/etc/nginx/nginx.conf
```

This Docker Compose setup defines two services: `app` and `nginx`. The `app` service uses the `latest-fpm` image variant and mounts the current directory to the `/app` directory in the container. The `nginx` service uses Chainguard's `nginx` container image and also mounts the current directory to the `/app` directory in the container, setting it as the document root with a custom configuration. A second volume replaces the default Nginx configuration with a custom one, included as `nginx.conf` in the same directory:

```nginx
worker_processes  auto;

error_log  /var/log/nginx/error.log notice;
pid        /var/run/nginx.pid;

events {
  worker_connections  1024;
}

http {
    server {
        listen 80;
        index index.php index.html;
        root /app;
        location ~ \.php$ {
            try_files $uri =404;
            fastcgi_split_path_info ^(.+\.php)(/.+)$;
            fastcgi_pass app:9000;
            fastcgi_index index.php;
            include fastcgi_params;
            fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
            fastcgi_param PATH_INFO $fastcgi_path_info;
        }
        location / {
            try_files $uri $uri/ /index.php?$query_string;
            gzip_static on;
        }
    }
}
```

To run this setup in the background, run the following:

```shell
docker compose up -d
```

This command starts the services defined in the `docker-compose.yaml` file. You can access the application at `http://localhost:8000` in your browser, or you can make a curl request to it:

```shell
curl http://localhost:8000
```

The response is JSON with a random name combination:

```output
{"animal":"octopus","adjective":"ludicrous"}
```

To choose the animal, pass an `animal` parameter in the URL:

```shell
curl 'http://localhost:8000?animal=cat'
```

```output
{"animal":"cat","adjective":"mischievous"}
```

To stop and remove the services, run:

```shell
docker compose down
```

## Advanced usage

{{< blurb/images-advanced image="PHP" >}}
