#!/bin/bash

until [[ -S /run/proxmox-datacenter-manager/priv.sock ]]; do
  echo "[API] waiting for proxmox-datacenter-privileged-api to finish initializing..."
  sleep 1
done

# the host metrics collection reads the I/O stats of the block device behind
# '/' every 10s - in a container '/' is an overlay without a block device, so
# this always fails, and PROXMOX_DEBUG only knows a global log level, so the
# message is dropped here instead
filter="^failed to collect blockdev statistics for '/': could not read disk stats for /"
exec 2> >(grep --line-buffered -v "$filter" >&2)

echo "[API] starting proxmox-datacenter-api"
exec setpriv --reuid www-data --regid www-data --clear-groups \
    /usr/libexec/proxmox/proxmox-datacenter-api
