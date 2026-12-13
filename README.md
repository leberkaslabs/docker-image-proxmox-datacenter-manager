# Proxmox Datacenter Manager

[![Container Release (Proxmox Datacenter Manager)](https://github.com/leberkaslabs/docker-image-proxmox-datacenter-manager/actions/workflows/build.yml/badge.svg)](https://github.com/leberkaslabs/docker-image-proxmox-datacenter-manager/actions/workflows/build.yml)

This repository provides a Docker image for [Proxmox Datacenter Manager](https://www.proxmox.com/en/products/proxmox-datacenter-manager/overview).

```bash
docker pull dudecalledbro/proxmox-datacenter-manager:latest
```

## Build

This image build is scheduled with GitHub Actions and will be pushed to DockerHub. The image will also be rebuilt, if the `main` branch is updated. If you need to build the image locally, ensure [Docker](https://docs.docker.com/engine/installation/) is installed and execute the following:

```bash
docker build -t proxmox-backup-server:latest .
```

## License

Copyright (c) 2026 Niclas Spreng
