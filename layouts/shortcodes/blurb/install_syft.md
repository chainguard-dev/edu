[Syft](https://github.com/anchore/syft) is a CLI tool for generating a Software Bill of Materials (SBOM). Anchore created and maintains it.

The recommended way to install Syft is to run its [installation script](https://github.com/anchore/syft/blob/main/install.sh). Inspect the script before you run it on your machine.

The following command downloads the installation script and installs Syft to `/usr/local/bin`. Writing to that directory usually requires root privileges, so the command runs the script with `sudo`:

```sh
curl -sSfL https://raw.githubusercontent.com/anchore/syft/main/install.sh | \
 sudo sh -s -- -b /usr/local/bin
```

Alternatively, you can install Syft with Homebrew, which doesn't need `sudo`:

```sh
brew install syft
```

You can also run Syft from its container image on Docker Hub. The following command pulls the Syft container image and uses it to scan the official Python container image from Docker Hub:

```sh
docker run -it anchore/syft:latest python
```

For more on installing Syft, review the project's [installation instructions on GitHub](https://github.com/anchore/syft#installation).
