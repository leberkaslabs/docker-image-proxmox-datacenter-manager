FROM docker.io/library/debian:13.8-slim

LABEL org.opencontainers.image.source="https://github.com/leberkaslabs/docker-image-proxmox-datacenter-manager"

# Setup Proxmox Datacenter Manager Repository
ADD --chmod=0644 \
    https://enterprise.proxmox.com/debian/proxmox-release-trixie.gpg \
    /usr/share/keyrings/proxmox-archive-keyring.gpg

COPY <<EOT /etc/apt/sources.list.d/proxmox.sources
Types: deb
URIs: http://download.proxmox.com/debian/pdm
Suites: trixie
Components: pdm-no-subscription
Signed-By: /usr/share/keyrings/proxmox-archive-keyring.gpg
EOT

# Install packages
ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Europe/Berlin
RUN apt-get -qy update \
    && apt-get install -qy --no-install-recommends \
        curl \
        proxmox-archive-keyring \
        proxmox-datacenter-manager \
        proxmox-datacenter-manager-client \
        proxmox-datacenter-manager-ui \
        supervisor \
        tzdata \
    && rm -f /etc/apt/sources.list.d/pdm-enterprise.sources \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /usr/share/doc /usr/share/man

# Configure supervisor
COPY supervisor /etc/supervisor
RUN chmod +x /etc/supervisor/scripts/*.sh

VOLUME /etc/proxmox-datacenter-manager
VOLUME /var/log/proxmox-datacenter-manager
VOLUME /var/lib/proxmox-datacenter-manager

EXPOSE 8443

CMD ["supervisord", "-n", "-c", "/etc/supervisor/supervisord.conf"]
HEALTHCHECK --interval=15s --timeout=10s --retries=3 --start-period=30s \
    CMD curl -kf https://localhost:8443/ || exit 1
