#!/bin/bash

# /etc, /var/lib, /var/log are volumes and /run is tmpfs - all of them need
# to exist with the exact ownership and mode before the setup step will run
install -d -o root -g www-data -m 1770 /etc/proxmox-datacenter-manager
install -d -o root -g www-data -m 1770 /run/proxmox-datacenter-manager
install -d -o www-data -g www-data -m 0755 /var/lib/proxmox-datacenter-manager
install -d -o root -g www-data -m 0755 /var/log/proxmox-datacenter-manager

# recycle lock files left behind by an unclean shutdown
rm -f /etc/proxmox-datacenter-manager/.*.lck /etc/proxmox-datacenter-manager/*.lock

for mp in /etc/proxmox-datacenter-manager /var/lib/proxmox-datacenter-manager /var/log/proxmox-datacenter-manager; do
  if ! mountpoint -q "$mp"; then
    echo "[PRIV-API] warning: '$mp' is not a volume, data will be lost when the container is recreated"
  fi
done

if ! mountpoint -q /run; then
  echo "[PRIV-API] warning: '/run' is not a tmpfs mount, proxmox-datacenter-privileged-api might not work correctly"
fi

# root@pam authenticates via PAM against the container's root user, so the
# PDM admin password is set via the OS - and /etc/shadow isn't persisted
# across container recreation, so this needs to run on every start.
if [[ -n "$PDM_ROOT_PASSWORD" ]] && [[ -n "$PDM_ROOT_PASSWORD_FILE" ]]; then
  echo "[PRIV-API] error: PDM_ROOT_PASSWORD and PDM_ROOT_PASSWORD_FILE are mutually exclusive" >&2
  exit 1
elif [[ -n "$PDM_ROOT_PASSWORD_FILE" ]]; then
  echo "[PRIV-API] setting root password from PDM_ROOT_PASSWORD_FILE"
  echo "root:$(< "$PDM_ROOT_PASSWORD_FILE")" | chpasswd
elif [[ -n "$PDM_ROOT_PASSWORD" ]]; then
  echo "[PRIV-API] setting root password from PDM_ROOT_PASSWORD"
  echo "root:${PDM_ROOT_PASSWORD}" | chpasswd
fi

echo "[PRIV-API] running setup"
/usr/libexec/proxmox/proxmox-datacenter-privileged-api setup || exit 1

echo "[PRIV-API] starting proxmox-datacenter-privileged-api"
exec /usr/libexec/proxmox/proxmox-datacenter-privileged-api
