# syntax=docker/dockerfile:1
#
# SPT Server (Escape from Tarkov single-player server) as a Linux container.
#
# The SPT release archive is downloaded from the official GitHub release at
# build time and verified against its SHA-256. No SPT binaries are stored in
# this repository.

ARG SPT_VERSION=4.1.7
ARG SPT_BUILD=40743-2ef1a5a
ARG SPT_SHA256=53358b00180c499797de1b79aff8825605f728d540ac9ee2a5127bac75043951
ARG SPT_URL=https://github.com/SP-Tushonka/build/releases/download/${SPT_VERSION}/SPT-${SPT_VERSION}-${SPT_BUILD}.7z

# ---------------------------------------------------------------------------
# Stage 1: download and unpack the official SPT release
# ---------------------------------------------------------------------------
FROM debian:bookworm-slim AS fetch

ARG SPT_URL
ARG SPT_SHA256

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl p7zip-full \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/spt

RUN curl -fsSL --retry 3 --retry-delay 5 -o spt.7z "${SPT_URL}" \
 && echo "${SPT_SHA256}  spt.7z" | sha256sum -c - \
 && 7z x -y spt.7z 'SPT_Runtime/*' -o/tmp/extract > /dev/null \
 && mv /tmp/extract/SPT_Runtime /opt/spt \
 && rm -rf /tmp/spt /tmp/extract

# ---------------------------------------------------------------------------
# Stage 2: runtime
# ---------------------------------------------------------------------------
FROM mcr.microsoft.com/dotnet/aspnet:10.0-bookworm-slim AS runtime

ARG SPT_VERSION

LABEL org.opencontainers.image.title="SPT Server" \
      org.opencontainers.image.description="Escape from Tarkov single-player server (SPT) in Docker" \
      org.opencontainers.image.version="${SPT_VERSION}" \
      org.opencontainers.image.source="https://github.com/Anigx/spt-server-docker" \
      org.opencontainers.image.licenses="MIT"

ENV DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    DOTNET_NOLOGO=1 \
    DOTNET_RUNNING_IN_CONTAINER=true \
    TZ=Europe/Berlin

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl tzdata \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --uid 10001 --create-home --shell /usr/sbin/nologin spt

WORKDIR /opt/spt

COPY --from=fetch --chown=spt:spt /opt/spt/ /opt/spt/

# SPT listens on 127.0.0.1 by default. Inside the container it has to listen on
# all interfaces so the published port (6969) is reachable from the host.
RUN sed -i \
      -e 's/"ip": "127.0.0.1"/"ip": "0.0.0.0"/' \
      -e 's/"backendIp": "127.0.0.1"/"backendIp": "0.0.0.0"/' \
      SPT_Data/configs/http.json \
 && grep -q '"ip": "0.0.0.0"' SPT_Data/configs/http.json \
 && grep -q '"backendIp": "0.0.0.0"' SPT_Data/configs/http.json

# Optional: server mods placed in ./mods before building are baked into the
# image and seeded into the user volume on first start.
COPY --chown=spt:spt mods/ /opt/spt/user/mods/
RUN rm -f /opt/spt/user/mods/README.md \
 && mkdir -p user/mods \
 && chown -R spt:spt user

COPY --chown=spt:spt docker/entrypoint.sh /usr/local/bin/spt-entrypoint
RUN chmod 0755 /usr/local/bin/spt-entrypoint

VOLUME ["/opt/spt/user"]
EXPOSE 6969

USER spt

HEALTHCHECK --interval=30s --timeout=5s --start-period=180s --retries=3 \
  CMD curl -ksSf https://127.0.0.1:6969/launcher/v2/ping > /dev/null || exit 1

ENTRYPOINT ["/usr/local/bin/spt-entrypoint"]
CMD ["dotnet", "/opt/spt/SPT.Server.Linux.dll"]
