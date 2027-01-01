---
title: "Getting started with the MariaDB Chainguard Container"
type: "article"
linktitle: "MariaDB"
aliases:
- /chainguard/chainguard-images/getting-started/getting-started-mariadb
- /chainguard/chainguard-images/getting-started/mariadb/
- /chainguard/containers/getting-started/getting-started-mariadb
- /chainguard/containers/getting-started/mariadb/
description: "Learn how to deploy MariaDB databases using Chainguard's security-hardened container image with minimal vulnerabilities and a distroless design"
date: 2023-07-28T11:07:52+02:00
lastmod: 2026-12-22T00:00:00+00:00
tags: ["Chainguard Containers"]
draft: false
images: []
menu:
  docs:
    parent: "getting-started"
weight: 10
toc: true
---

Chainguard's MariaDB container image is built on Wolfi with a distroless design: it leaves out components that a database server doesn't need, such as a shell and package manager, while keeping full MariaDB functionality. Chainguard rebuilds the image daily with the latest patches, which keeps its attack surface small. For current CVE data on each image and tag, check the [MariaDB entry in the Chainguard Containers directory](https://images.chainguard.dev/directory/image/mariadb/overview).

To show how you might use the MariaDB Chainguard Container in practice, this tutorial sets up an example PHP application that stores data in a MariaDB database.

## Prerequisites

To follow this guide, you need the following on your local machine:

- [Docker](https://docs.docker.com/get-docker/), including [Docker Compose](https://docs.docker.com/compose/install/), to run the demo environment.
- [Git](https://git-scm.com/downloads), to download the demo application.
- `curl`, to check the application from your terminal.

{{< details "What is distroless?" >}}
{{< blurb/distroless >}}
{{< /details >}}

{{< details "What is Wolfi?" >}}
{{< blurb/wolfi >}}
{{< /details >}}

{{< details "Chainguard Containers" >}}
{{< blurb/images >}}
{{< /details >}}

## Step 1: Set up a demo application

The demo application's code is in Chainguard's public demos repository on GitHub, along with other examples. Clone the repository with the `--sparse` option, so Git downloads only the files you need:

```shell
git clone --sparse https://github.com/chainguard-dev/edu-images-demos.git
```

The `--sparse` option initializes a sparse checkout, which limits the working directory to the files in the root of the repository until you change the sparse-checkout configuration.

Move into the new directory and list its contents:

```shell
cd edu-images-demos/ && ls
```

For now, the directory contains only the repository's `LICENSE` and `README.md` files:

```output
LICENSE  README.md
```

To retrieve the files for this tutorial's sample application, add the repository's `mariadb` directory to the sparse checkout:

```shell
git sparse-checkout set mariadb
```

Move into the `mariadb` directory:

```shell
cd mariadb/
```

From here, you can run the application and check that it works in your web browser, as detailed in the next section.

## Step 2: Inspect, run, and test the sample application

To understand the application in more detail, review [its code on GitHub](https://github.com/chainguard-dev/edu-images-demos/tree/main/mariadb). In brief, the demo creates a LEMP (Linux, NGINX, MariaDB, and PHP-FPM) environment based on Chainguard Containers. Docker Compose brings up the environment as three services, each in its own container: `app`, `mariadb`, and `nginx`.

Once the environment is up, you can visit the demo in your web browser. The `public/index.php` file contains code that does the following:

- Connects to the MariaDB server running in the `mariadb` container.
- Creates a new table named `data` if it doesn't already exist.
- Inserts a new entry with a random number into the table.
- Queries the table to show all the entries.

Each time you reload the page, the application adds a new entry to the table.

Create and start the three containers to bring up the application:

```shell
docker compose up -d
```

The `-d` option, short for `--detach`, runs the containers in the background, so you can keep using the same terminal window. If you run into permissions issues with this command, try running it again with `sudo`.

Once all the containers have started, open your web browser and navigate to `localhost:8000`. The page shows text like the following:

![Screenshot showing a Firefox web browser window with "localhost:8000" in the address bar. On the page is the following text: "Array ( [data_key] => code [data_value] => 7064 )"](mdb-demo-success-1.png)

Each time you reload the page, a new entry appears:

![Screenshot showing a Firefox web browser window with "localhost:8000" in the address bar. On the page is the following text: "Array ( [data_key] => code [data_value] => 7064 ), Array ( [data_key] => code [data_value] => 7006 ) Array ( [data_key] => code [data_value] => 7507 )". This indicates that the page was refreshed twice since the previous screenshot.](mdb-demo-success-2.png)

You can also request the page from your terminal. Each request adds another entry:

```shell
curl localhost:8000
```

The output is HTML that lists every entry in the table. After one visit, it looks like this:

```output
<pre>Array
(
    [data_key] => code
    [data_value] => 7064
)
</pre>
```

The growing list of entries shows that the application records each visit in the MariaDB database.

## Step 3: Work with the database

The `docker-compose.yml` file contains configuration details for the MariaDB database that the application uses. Print the file's contents:

```shell
cat docker-compose.yml
```

The relevant part is the `mariadb` service:

```output
  mariadb:
    image: cgr.dev/chainguard/mariadb
    restart: unless-stopped
    environment:
      MARIADB_ALLOW_EMPTY_ROOT_PASSWORD: 1
      MARIADB_USER: php
      MARIADB_PASSWORD: password
      MARIADB_DATABASE: php-test
    ports:
      - 3306:3306
    volumes:
      - ./:/app
    networks:
      - wolfi
```

This section's environment variables configure the application's database: a database named `php-test`, which a user named `php` accesses with the password `password`. With this information, connect to the `php-test` database from inside the `mariadb` container:

```shell
docker compose exec mariadb mariadb --user php -p php-test
```

`docker compose exec` runs a command in a service's running container, and it gives the command an interactive terminal. The rest of the command runs the `mariadb` client, connecting as the `php` user to the `php-test` database. The `-p` option makes the client prompt you for the password:

```output
Enter password:
```

Enter `password`, and the MariaDB SQL shell starts:

```output
Reading table information for completion of table and column names
You can turn off this feature to get a quicker startup with -A

Welcome to the MariaDB monitor.  Commands end with ; or \g.
Your MariaDB connection id is 7
Server version: 13.2.1-MariaDB MariaDB Server

Copyright (c) 2000, 2018, Oracle, MariaDB Corporation Ab and others.

Help others discover MariaDB. Star it on GitHub: https://github.com/MariaDB/server

Type 'help;' or '\h' for help. Type '\c' to clear the current input statement.

MariaDB [php-test]>
```

From here, you can work with the database as you would with any other MariaDB database. For example, query the `data` table for the entries the application added:

```sql
SELECT * FROM data;
```

The table holds one row for each request to the application:

```output
+----------+------------+
| data_key | data_value |
+----------+------------+
| code     | 7064       |
| code     | 7006       |
| code     | 7507       |
+----------+------------+
3 rows in set (0.000 sec)
```

To close the MariaDB shell, enter the following command:

```sql
\q
```

It's unlikely that you will manage containerized databases from the command line. This section shows that the database in this container works like any other MariaDB database.

When you're finished with the demo, stop and remove its containers:

```shell
docker compose down
```

## Advanced usage

{{< blurb/images-advanced image="MariaDB" >}}
