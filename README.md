# SPT Server Docker

[![Docker image](https://github.com/Anigx/spt-server-docker/actions/workflows/docker.yml/badge.svg)](https://github.com/Anigx/spt-server-docker/actions/workflows/docker.yml)
[![GitHub Pages](https://github.com/Anigx/spt-server-docker/actions/workflows/pages.yml/badge.svg)](https://github.com/Anigx/spt-server-docker/actions/workflows/pages.yml)

Der **SPT-Server 4.1.7** (Escape from Tarkov Singleplayer) als schlankes Linux-Container-Image.
Das Image wird per GitHub Actions gebaut und in die GitHub Container Registry (`ghcr.io`) gepusht.

- **Info- & Downloadseite:** https://Anigx.github.io/spt-server-docker/
- **Container-Image:** `ghcr.io/Anigx/spt-server-docker:latest`
- **Zielversion:** SPT `4.1.7` · Escape from Tarkov `0.16.9.40743`

> Inoffizielles Community-Projekt. Weder mit Battlestate Games noch mit dem SPT-Team verbunden.
> Das Repository enthält **keine** SPT-Binaries – der Build lädt das offizielle Release von
> [`SP-Tushonka/build`](https://github.com/SP-Tushonka/build/releases/tag/4.1.7) und prüft dessen SHA-256.

## Schnellstart

```bash
docker pull ghcr.io/Anigx/spt-server-docker:latest
```

`compose.yaml` anlegen (liegt auch im Repository):

```yaml
services:
  spt-server:
    image: ghcr.io/Anigx/spt-server-docker:latest
    container_name: spt-server
    restart: unless-stopped
    ports:
      - "6969:6969"
    environment:
      TZ: Europe/Berlin
    volumes:
      - spt_user:/opt/spt/user

volumes:
  spt_user:
```

```bash
docker compose up -d
docker compose logs -f --tail=20
```

Danach ist der Server unter **https://127.0.0.1:6969** erreichbar (selbstsigniertes Zertifikat
im Browser einmal bestätigen). Standard-Login der Weboberfläche: Benutzer `spt`, Passwort `spt` –
**bitte sofort ändern**.

Zum Spielen brauchst du zusätzlich eine legal erworbene Kopie von *Escape from Tarkov* in der
Version `0.16.9.40743` sowie Launcher/Patch aus dem
[offiziellen SPT-Release 4.1.7](https://github.com/SP-Tushonka/build/releases/tag/4.1.7).
Das Image enthält nur den Server.

## Was steckt drin?

| | |
|---|---|
| Basis | `mcr.microsoft.com/dotnet/aspnet:10.0-noble` |
| Server | `dotnet SPT.Server.Linux.dll` (offizieller Linux-Build aus dem Release) |
| Port | `6969/tcp` (HTTPS + WebSocket) |
| Benutzer | `spt` (UID/GID `10001`) |
| Daten | Volume `/opt/spt/user` (Certs, Credentials, Profile, Cache, Logs, Mods) |
| Healthcheck | `GET https://127.0.0.1:6969/launcher/v2/ping` alle 30 s |
| Architektur | `linux/amd64` |

Im Image wird `SPT_Data/configs/http.json` so gepatcht, dass der Server auf `0.0.0.0:6969`
lauscht (SPT nutzt standardmäßig `127.0.0.1`). Eigene `http.json` kannst du per Bind-Mount
unter `/opt/spt/SPT_Data/configs/http.json` einhängen.

## Daten & Profile

Alles, was der Server schreibt, liegt unter `/opt/spt/user`. Das Compose-Beispiel nutzt das
Named Volume `spt_user`; `docker compose down` löscht es nicht, `docker compose down -v` schon.

Alternativ einen Host-Ordner einbinden:

```yaml
volumes:
  - ./data/user:/opt/spt/user
```

Der Ordner muss für UID `10001` beschreibbar sein (`chown -R 10001:10001 ./data/user`).

Bestehende Windows-Profile weiterverwenden? Inhalt von `SPT_Runtime/user` (mindestens
`profiles`, `certs`, `credentials`, `mods`) in das Volume bzw. den Ordner kopieren.

## Mods

Server-Mods (ein Ordner pro Mod, wie in `SPT_Runtime/user/mods/`) in den Ordner [`mods/`](mods/)
legen und neu bauen:

```bash
docker compose build
```

Beim ersten Start mit leerem Volume werden sie automatisch hineinkopiert. Bei bestehendem Volume:

```bash
docker cp ./mods/. spt-server:/opt/spt/user/mods/
docker restart spt-server
```

Mod-Inhalte sind in `.gitignore` ausgeschlossen; nur `mods/README.md` wird versioniert.
Client-Mods müssen zusätzlich im Spiel-Ordner liegen.

## Image bauen & veröffentlichen

Der Workflow [`.github/workflows/docker.yml`](.github/workflows/docker.yml) baut bei jedem Push
auf `main`, bei Tags `v*` und manuell (`workflow_dispatch`):

| Tag | Bedeutung |
|---|---|
| `latest` | aktueller Build des Default-Branches |
| `sha-<short>` | Commit-basierter Build |
| `X.Y.Z` / `X.Y` | aus Git-Tags `vX.Y.Z` |

Nach dem Build startet der Workflow das Image als Smoke-Test, wartet bis
`https://127.0.0.1:6969/launcher/v2/ping` antwortet und gibt die Server-Logs aus.

Manuell bauen (ohne Registry):

```bash
docker build -t spt-server-docker:local .
docker run --rm -p 6969:6969 -v spt_user:/opt/spt/user spt-server-docker:local
```

Neue SPT-Version? Im `Dockerfile` die Argumente `SPT_VERSION`, `SPT_BUILD` und `SPT_SHA256`
anpassen – die URL wird daraus zusammengesetzt:

```
https://github.com/SP-Tushonka/build/releases/download/<SPT_VERSION>/SPT-<SPT_VERSION>-<SPT_BUILD>.7z
```

### GHCR-Paket öffentlich machen

Nach dem ersten Push ist das Paket standardmäßig privat. Einmalig unter
*GitHub → Profil/Organisation → Packages → spt-server-docker → Package settings → Change visibility*
auf **Public** stellen, damit `docker pull` ohne Login funktioniert.

## GitHub Pages

Die Seite liegt in [`site/`](site/) und wird von [`.github/workflows/pages.yml`](.github/workflows/pages.yml)
veröffentlicht. Einmalig unter *Settings → Pages → Build and deployment → Source* die Option
**GitHub Actions** aktivieren (bzw. `POST /repos/{owner}/{repo}/pages` mit `{"build_type":"workflow"}`).

## Projektstruktur

```
.
├── .github/workflows/docker.yml   # Buildx-Build → ghcr.io
├── .github/workflows/pages.yml    # Deployt site/ auf GitHub Pages
├── docker/entrypoint.sh           # bereitet /opt/spt/user vor und startet den Server
├── mods/                          # optionale Server-Mods (Inhalte git-ignoriert)
├── site/                          # statische Info- & Downloadseite (GitHub Pages)
├── Dockerfile
├── compose.yaml
└── README.md
```

## Sicherheit & Hinweise

- Standard-Zugangsdaten (`spt` / `spt`) sofort in der Weboberfläche ändern.
- Der Server nutzt ein selbstsigniertes Zertifikat (`user/certs/server.crt`).
- Bei öffentlicher Erreichbarkeit Port `6969` nur so weit wie nötig freigeben (Reverse Proxy / VPN).
- SPT ist kostenfrei; eine kommerzielle Nutzung ist untersagt. Nutzung nur mit einer legal
  erworbenen Kopie von *Escape from Tarkov*.

## Lizenz

Die Docker-Konfiguration, Workflows und die Website in diesem Repository stehen unter der
[MIT-Lizenz](LICENSE). SPT selbst und alle Inhalte aus dem Release unterliegen deren eigenen
Bedingungen.
