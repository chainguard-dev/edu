---
title: "Getting started with the nginx Chainguard Container"
type: "article"
linktitle: "nginx"
aliases:
- /chainguard/chainguard-images/getting-started/nginx
- /chainguard/containers/getting-started/nginx
description: "Learn how to deploy an nginx web server using Chainguard's security-hardened container image with minimal vulnerabilities and a distroless runtime"
date: 2023-01-09T11:07:52+02:00
lastmod: 2026-12-22T00:00:00+00:00
tags: ["Chainguard Containers"]
draft: false
images: []
menu:
  docs:
    parent: "getting-started"
weight: 30
toc: true
---

Chainguard's nginx container images come in two variants: a development variant (`:latest-dev`) and a distroless production variant (`:latest`). The production variant has no shell or package manager, which gives it a smaller attack surface. Both variants include full nginx functionality. For current CVE data on each image and tag, check the [nginx entry in the Chainguard Containers directory](https://images.chainguard.dev/directory/image/nginx/overview).

In this tutorial, you create a demo website and serve its static HTML content to a local port with nginx. Then you use the nginx Chainguard Container to build and run the same website in a lightweight container.

You can watch the [Getting Started with the nginx Chainguard Container video](https://youtu.be/KirTeDMzzxk) as you work through this tutorial. It walks through the same steps as this guide.

{{< youtube KirTeDMzzxk >}}

## Prerequisites

To follow this guide, you need the following on your local machine:

- [nginx](https://nginx.org/en/download.html) 1.19.5 or later, to serve the website locally.
- [Docker Engine](https://docs.docker.com/engine/install/), to build and run the container.
- `curl`, to download an image for the website.

You can copy the demo code from this guide, or find the complete demo in the [demos repository](https://github.com/chainguard-dev/edu-images-demos/tree/main/nginx).

{{< details "What is distroless?" >}}
{{< blurb/distroless >}}
{{< /details >}}

{{< details "What is Wolfi?" >}}
{{< blurb/wolfi >}}
{{< /details >}}

{{< details "Chainguard Containers" >}}
{{< blurb/images >}}
{{< /details >}}

## Step 1: Set up a demo website

Start by serving static content from a local web server with nginx.

Create a directory for the demo named `nginxdemo`, with a `data` directory inside it for the content the web server hosts, and move into the `data` directory:

```shell
mkdir -p ~/nginxdemo/data && cd ~/nginxdemo/data
```

Create an `index.html` file for the content to serve. The page shows a graphic of Linky alongside a fun octopus fact:

```shell
cat > index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
<title>Chainguard nginx Demo Website</title>
<link rel="stylesheet" href="stylesheet.css">
</head>

<body>

<h1>nginx Demo Website</h1>

<h2>from <a href="https://www.chainguard.dev/docs" target="_blank">Chainguard Docs</a></h2>

<img src="linky.png" class="corners" width="250px">

<i><h3>Did you know?</h3></i>
<p>The Wolfi octopus is the world's smallest octopus, weighing in on average at less than a gram!</p>
<p>They are found near the coastlines of the west Pacific Ocean.</p>

</body>

</html>
EOF
```

Next, create the `stylesheet.css` file:

```shell
cat > stylesheet.css <<'EOF'
/*
Chainguard Docs nginx Demo Website
*/

body {
    text-align: center;
    background-color: #fcebfc;
    font-family: Arial, sans-serif;
}

h1 {
    color: #df45e6;
}

h2, h3 {
    color: #9745e6;
}

p {
    color: #583ce8
}

.corners {
    border-radius: 10px;
}
EOF
```

Download the `linky.png` file with `curl`. Always [inspect the URL](https://raw.githubusercontent.com/chainguard-dev/edu-images-demos/fb54a9767a5474716398ac33de81d66e263d4c6f/nginx/data/linky.png) before downloading a file, to make sure it comes from a safe and trustworthy location:

```shell
curl -O https://raw.githubusercontent.com/chainguard-dev/edu-images-demos/fb54a9767a5474716398ac33de81d66e263d4c6f/nginx/data/linky.png
```

Return to the `nginxdemo` directory:

```shell
cd ..
```

Create the `nginx.conf` configuration file that nginx uses to run the local web server:

```shell
cat > nginx.conf <<'EOF'
worker_processes  1;
pid               nginx.pid;

events {
    worker_connections  1024;
}

http {
    include       mime.types;
    default_type  application/octet-stream;
    access_log    off;

    client_body_temp_path  temp/client_body;
    proxy_temp_path        temp/proxy;
    fastcgi_temp_path      temp/fastcgi;
    uwsgi_temp_path        temp/uwsgi;
    scgi_temp_path         temp/scgi;

    sendfile        on;

    keepalive_timeout  65;

    server {
        listen 8080;
        server_name localhost;

        location / {
            root data;
        }
    }
}
EOF
```

This configuration keeps every file nginx writes inside the `nginxdemo` directory, so you can run nginx without root privileges:

- `pid` and the `*_temp_path` directives store the process ID file and temporary files in `nginxdemo`, rather than in system directories.
- `access_log off` turns off request logging.
- `root data` serves the files in the `data` directory.

Create a `mime.types` file. This file tells nginx which content type to send for the HTML, CSS, and PNG files:

```shell
cat > mime.types <<'EOF'
types {
    text/html                                        html htm shtml;
    text/css                                         css;
    image/png                                        png;
}
EOF
```

Create the `temp` directory for nginx's temporary files:

```shell
mkdir temp
```

Start nginx from the `nginxdemo` directory. The `-p` flag sets the directory that nginx resolves relative paths against, `-c` names the configuration file, and `-e stderr` sends error messages to your terminal rather than to a system log file:

```shell
nginx -p "${PWD}" -c nginx.conf -e stderr
```

To view the website, navigate to `localhost:8080` in your web browser. The page shows a picture of Linky and a fun fact about the Wolfi octopus.

If you change any of the files nginx is serving, reload nginx to pick up the changes:

```shell
nginx -p "${PWD}" -c nginx.conf -e stderr -s reload
```

When you're finished with the website, stop nginx. The container in the next step listens on the same port, 8080:

```shell
nginx -p "${PWD}" -c nginx.conf -e stderr -s quit
```

## Step 2: Create the Dockerfile

Next, use a Dockerfile to build an image that contains the demo website.

The Dockerfile does the following:

1. Starts a new build based on the `cgr.dev/chainguard/nginx:latest` container image.
2. Notes the container port that nginx listens on.
3. Copies the website's files from the `data` directory into the image.

Create the `Dockerfile` in the `nginxdemo` directory:

```shell
cat > Dockerfile <<'EOF'
FROM cgr.dev/chainguard/nginx:latest

EXPOSE 8080

COPY data /usr/share/nginx/html/
EOF
```

Build the container image:

```shell
docker build . --pull -t nginx-demo
```

When the build finishes, run the container:

```shell
docker run -d --rm --name nginxcontainer -p 8080:8080 nginx-demo
```

The flags in this command do the following:

- `-d` runs the container in the background.
- `--rm` removes the container when it stops.
- `--name` names the container `nginxcontainer`, which sets it apart from other containers.
- `-p` publishes the container's port to a port on your local machine.

Navigate to `localhost:8080` in your web browser to view the content the container serves. It's the same page as before, with Linky and an octopus fun fact. To publish to a different port on your machine, such as `1313`, change the `-p` value to `1313:8080`.

When you're done with the container, stop it:

```shell
docker container stop nginxcontainer
```

## Advanced usage

This demo doesn't copy the configuration file into the container image, because the image's default configuration serves the content in `/usr/share/nginx/html`. To use a custom configuration file, make sure its file paths, ports, and other system-specific settings match the container environment. The [Chainguard nginx Container Overview](https://images.chainguard.dev/directory/image/nginx/overview) explains how to make these changes.

{{< blurb/images-advanced image="nginx" >}}
