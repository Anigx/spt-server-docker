#!/bin/bash

cd /home/container || exit 1

# Pelican/Wings passes the startup command in $STARTUP with {{VARIABLE}}
# placeholders. Resolve them against the environment, like the official yolks.
MODIFIED_STARTUP=$(eval echo "$(echo "${STARTUP}" | sed -e 's/{{/${/g' -e 's/}}/}/g')")

echo ":/home/container$ ${MODIFIED_STARTUP}"

# Run the server
eval "${MODIFIED_STARTUP}"
