---
title: "Getting started with the MinIO Chainguard Container"
type: "article"
linktitle: "MinIO"
description: "Learn how to deploy MinIO object storage with Chainguard's secure, minimal container images for S3-compatible storage solutions with reduced vulnerabilities"
date: 2025-10-27T11:07:52+02:00
lastmod: 2026-12-22T00:00:00+00:00
tags: ["Chainguard Containers"]
draft: false
images: []
menu:
  docs:
    parent: "getting-started"
weight: 20
toc: true
aliases:
- /chainguard/chainguard-images/getting-started/minio/
- /chainguard/containers/getting-started/minio/
---

MinIO is a high-performance, S3-compatible object storage system that's widely adopted across the cloud-native ecosystem. Teams use it for testing, local development, and production deployments, both on premises and in the cloud. Engineers choose it when they need S3-compatible storage without AWS dependencies, and open source projects such as Trino and Apache Spark integrate it for backup and archival, AI/ML workloads, data lakes, and application data storage.

On October 23, 2025, the MinIO project stopped publishing the free community edition of its container image to Docker Hub and Quay, and it has since removed the `minio/minio` repository from Docker Hub. Anyone who wants a current image has to build and maintain it from source, and the change broke many build pipelines and CI/CD workflows. A new vulnerability, [CVE-2025-62506](https://www.cve.org/CVERecord?id=CVE-2025-62506), also affects MinIO containers, and the maintainers declined to patch it in the community edition.

Chainguard's [MinIO container image](https://images.chainguard.dev/directory/image/minio/overview) is free and publicly available. It has a distroless design, and Chainguard rebuilds it from source daily on SLSA L3 hardened infrastructure to pick up new releases and security fixes.

This guide shows how to deploy and use MinIO with Chainguard Containers through two examples. The first deploys MinIO for testing and development. The second builds an application that works with MinIO through the S3 API, as CI/CD pipelines, backup systems, and data processing workflows do.

## Prerequisites

To follow this guide, you need the following on your local machine:

- [Docker](https://docs.docker.com/get-docker/), including [Docker Compose](https://docs.docker.com/compose/install/), to run the examples.
- [Git](https://git-scm.com/downloads), to clone the demos repository.
- `curl`, to check that the MinIO server is running.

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

## Clone the demos repository

Start by cloning the demos repository to your local machine:

```shell
git clone https://github.com/chainguard-dev/edu-images-demos.git
```

Move into the repository's `minio` directory:

```shell
cd edu-images-demos/minio
```

This directory contains the Docker Compose configurations and the sample Python application for this guide.

## Example 1: Run MinIO with Docker Compose

This example deploys MinIO for local development and testing. This setup is useful when you need S3-compatible storage to develop applications locally, run integration tests, or test data pipelines before deploying to production. With Docker Compose, you can start an object storage environment that behaves like S3 in production, without cloud resources or complex configuration.

You can use the MinIO Chainguard Container directly, without a custom Dockerfile. The image is preconfigured and ready to run.

The `docker-compose.yml` file defines the `minio` service as follows:

```yaml
services:
  minio:
    image: cgr.dev/chainguard/minio:latest
    container_name: minio-server
    ports:
      - "9000:9000"
      - "9001:9001"
    environment:
      MINIO_ROOT_USER: minioadmin
      MINIO_ROOT_PASSWORD: minioadmin123
    command: server /data --console-address ":9001"
    volumes:
      - minio-data:/data
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:9000/minio/health/live"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 10s
    networks:
      - minio-net

volumes:
  minio-data:
    driver: local

networks:
  minio-net:
    driver: bridge
```

This configuration does the following:

1. Pulls the `cgr.dev/chainguard/minio:latest` image from the Chainguard registry.
2. Exposes port 9000 for the MinIO API and port 9001 for the web console.
3. Sets the administrator credentials with environment variables.
4. Configures MinIO to serve data from the `/data` directory, with the console on port 9001.
5. Creates a persistent volume to store MinIO data.
6. Defines a health check for the server.

Start the MinIO server:

```shell
docker compose up -d minio
```

After a few seconds, check that the MinIO API is up. Its health endpoint returns a `200 OK` status:

```shell
curl -sI http://localhost:9000/minio/health/live | head -n 1
```

```output
HTTP/1.1 200 OK
```

The server provides two endpoints:

- **MinIO API**: `http://localhost:9000`
- **MinIO Console**: `http://localhost:9001`

To open the console, navigate to `http://localhost:9001` in your web browser and log in with the credentials from the Compose file:

- **Username**: `minioadmin`
- **Password**: `minioadmin123`

The MinIO console is a graphical interface for creating buckets, uploading files, and managing your object storage. You can also work with MinIO programmatically through the S3 API, as the next example shows.

To stop the MinIO server, run:

```shell
docker compose down
```

The data persists in the `minio-data` volume after the container stops. To also remove the volume and all stored data, add the `-v` flag:

```shell
docker compose down -v
```

## Example 2: Build a Python client application with a multi-stage build

This example builds a containerized application that works with MinIO through the S3 API. Production systems use this pattern in many automated workflows: CI/CD pipelines that upload build artifacts, data processing jobs that read and write large datasets, backup systems that archive files to object storage, and microservices that store and retrieve user-generated content.

The example uses a multi-stage Docker build with Chainguard's Python container images. Separating build dependencies from runtime requirements reduces the final container's size and attack surface, which matters for production deployments.

The demo includes a Python script that does the following:

- Connects to the MinIO server, retrying until the server is ready.
- Creates a bucket.
- Uploads objects.
- Lists the objects in a bucket.
- Downloads an object.
- Deletes an object.

### Step 1: Review the application structure

The application in the `app` directory consists of three main files: `requirements.txt`, which lists the Python dependencies; `main.py`, the Python application that performs the MinIO operations; and `Dockerfile`, the multi-stage build configuration.

The `requirements.txt` file pins two packages:

```text
minio==7.2.8
urllib3==2.2.3
```

The `main.py` script uses the MinIO Python SDK to connect to the object storage server:

```python
from minio import Minio
from minio.error import S3Error

def get_minio_client():
    """Create and return a MinIO client instance"""
    endpoint = os.getenv("MINIO_ENDPOINT", "localhost:9000")
    access_key = os.getenv("MINIO_ACCESS_KEY", "minioadmin")
    secret_key = os.getenv("MINIO_SECRET_KEY", "minioadmin123")
    secure = os.getenv("MINIO_SECURE", "false").lower() == "true"

    return Minio(
        endpoint,
        access_key=access_key,
        secret_key=secret_key,
        secure=secure
    )
```

The rest of the application has functions for common operations such as creating buckets, uploading objects, and listing a bucket's contents. It retries the connection while the server starts, and it handles errors from the server.

### Step 2: Review the multi-stage Dockerfile

The `Dockerfile` uses a multi-stage build to keep the final image minimal:

```Dockerfile
# Multi-stage build using Chainguard images
# Stage 1: Build stage with Python dev image to install dependencies
FROM cgr.dev/chainguard/python:latest-dev as builder

WORKDIR /app

# Copy requirements and install dependencies
COPY requirements.txt .
RUN pip install --user --no-cache-dir -r requirements.txt

# Stage 2: Runtime stage with minimal Python image
FROM cgr.dev/chainguard/python:latest

WORKDIR /app

# Copy installed packages from builder
COPY --from=builder /home/nonroot/.local/lib/python3.*/site-packages /home/nonroot/.local/lib/python3.13/site-packages

# Copy application code
COPY main.py .

# Run as non-root user (already set in base image)
USER nonroot

# Set Python path to include user-installed packages
ENV PYTHONPATH=/home/nonroot/.local/lib/python3.13/site-packages

CMD ["main.py"]
```

This Dockerfile does the following:

1. Starts a build stage based on the `python:latest-dev` container image, which includes build tools and pip.
2. Installs the MinIO Python SDK and its dependencies.
3. Starts a new runtime stage based on the minimal `python:latest` distroless image.
4. Copies only the installed packages and the application code into the runtime stage.
5. Runs the application as a non-root user.
6. Sets `main.py` as the script the image's Python entry point runs.

### Step 3: Run the complete example

Besides the `minio` service, the `docker-compose.yml` file defines an `app` service for the Python application:

```yaml
  app:
    build:
      context: ./app
      dockerfile: Dockerfile
    container_name: minio-app
    depends_on:
      - minio
    environment:
      MINIO_ENDPOINT: minio:9000
      MINIO_ACCESS_KEY: minioadmin
      MINIO_SECRET_KEY: minioadmin123
      MINIO_SECURE: "false"
    volumes:
      - ./app:/app
    networks:
      - minio-net
```

First, start the MinIO server:

```shell
docker compose up -d minio
```

Then build and run the Python application. The app waits until MinIO is ready, runs its operations, and exits:

```shell
docker compose up app
```

Docker Compose prints the build progress, then the application's output, prefixed with the container's name. The output looks like this:

```output
minio-app  | ============================================================
minio-app  | MinIO Sample Application with Chainguard Container
minio-app  | ============================================================
minio-app  |
minio-app  | Waiting for MinIO server to be ready...
minio-app  | MinIO server is ready!
minio-app  |
minio-app  | 1. Creating bucket 'demo-bucket'...
minio-app  | ✓ Created bucket: demo-bucket
minio-app  |
minio-app  | 2. Listing all buckets...
minio-app  |   - demo-bucket (created: 2026-12-23 01:21:21.548000+00:00)
minio-app  |
minio-app  | 3. Uploading sample objects...
minio-app  | ✓ Uploaded object: hello.txt to bucket: demo-bucket
minio-app  | ✓ Uploaded object: data.json to bucket: demo-bucket
minio-app  | ✓ Uploaded object: info.txt to bucket: demo-bucket
minio-app  |
minio-app  | 4. Listing objects in bucket 'demo-bucket'...
minio-app  |   - data.json (size: 58 bytes)
minio-app  |   - hello.txt (size: 17 bytes)
minio-app  |   - info.txt (size: 50 bytes)
minio-app  |
minio-app  | 5. Downloading and displaying 'hello.txt'...
minio-app  | ✓ Downloaded object: hello.txt from bucket: demo-bucket
minio-app  |    Content: Hello from MinIO!
minio-app  |
minio-app  | 6. Deleting 'info.txt'...
minio-app  | ✓ Deleted object: info.txt from bucket: demo-bucket
minio-app  |
minio-app  | 7. Listing objects in bucket 'demo-bucket' after deletion...
minio-app  |   - data.json (size: 58 bytes)
minio-app  |   - hello.txt (size: 17 bytes)
minio-app  |
minio-app  | ============================================================
minio-app  | Demo completed successfully!
minio-app  | ============================================================
```

The application runs through a complete workflow with MinIO object storage. You can also find the bucket and its remaining objects in the MinIO console at `http://localhost:9001`.

To stop all services and remove the data volume, run:

```shell
docker compose down -v
```

### Step 4: Extend the application for your use case

This demo application is a foundation for production object storage workflows. You can extend it to meet requirements such as:

- Uploading files from disk for backup or archival systems.
- Implementing bucket policies and access control for multi-tenant environments.
- Adding versioning and lifecycle management for compliance requirements.
- Integrating with data processing pipelines or application services.

The MinIO Python SDK supports the full S3 API, so you can implement any S3-compatible functionality your use case requires. That makes MinIO a suitable replacement for AWS S3 in development environments or in production deployments where you need control over your storage infrastructure.

## Why use Chainguard's MinIO image

Unlike the last community images, which contain known vulnerabilities such as CVE-2025-62506, Chainguard's MinIO image provides:

- **Minimal attack surface**: a distroless design with only essential components.
- **Zero CVEs**: regular security updates to maintain a clean vulnerability profile.
- **Non-root by default**: the server doesn't run as the root user.
- **Smaller image size**: faster deployments and lower storage requirements.
- **SBOM included**: a complete software bill of materials for compliance.
- **Free and publicly available**: no authentication required to pull the image.

## Video walkthrough: Multi-stage build and image scanning

This video walks through Example 2, building the Python client application with a multi-stage Docker build on Chainguard Containers. It also scans the Chainguard MinIO image and the Docker Hub image with Grype to compare the vulnerabilities in a maintained image and an unmaintained one.

{{< youtube iaEvQdZ9gh4 >}}
