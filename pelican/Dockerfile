# syntax=docker/dockerfile:1
#
# Pelican Panel yolk (runtime image) for the SPT server.
# Used by pelican/egg-spt-server.yaml -> ghcr.io/anigx/spt-server-docker:pelican
#
# The egg's install script puts the SPT server files into /home/container
# (the Pelican server volume). Wings mounts that volume at /home/container
# and passes the startup command via the STARTUP environment variable.

FROM mcr.microsoft.com/dotnet/aspnet:10.0-noble

LABEL org.opencontainers.image.title="SPT Server Pelican Yolk" \
      org.opencontainers.image.description="Pelican Panel runtime image (yolk) for the SPT 4.1.7 server" \
      org.opencontainers.image.source="https://github.com/Anigx/spt-server-docker" \
      org.opencontainers.image.licenses="MIT"

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl tzdata tini iproute2 openssl \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --uid 1000 --create-home --home-dir /home/container --shell /bin/bash container

USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container

COPY --chown=container:container pelican/entrypoint.sh /entrypoint.sh
RUN chmod 0755 /entrypoint.sh

STOPSIGNAL SIGINT

ENTRYPOINT ["/usr/bin/tini", "-g", "--"]
CMD ["/entrypoint.sh"]
