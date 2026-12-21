#!/bin/sh
set -eu

# SPT keeps everything it writes (certs, credentials, profiles, cache, mods,
# logs) inside ./user relative to its working directory.
DATA_DIR=/opt/spt/user

mkdir -p "$DATA_DIR" "$DATA_DIR/mods" 2>/dev/null || true

cd /opt/spt
exec "$@"
