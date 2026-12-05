# Nachgewiesene Release-Eigenschaften

Diese Liste trennt bestätigte Repository-Eigenschaften von noch zu prüfenden
Cloud-Foundry-Eigenschaften.

## MCPHub

Bestätigte Quellen:

- Repository: <https://github.com/samanhappy/mcphub>
- Dockerfile: <https://github.com/samanhappy/mcphub/blob/main/Dockerfile>
- Node.js 22 oder neuer
- pnpm 10.34.9 und `node dist/index.js`
- Docker-Port 3000
- Variable `PORT`
- PostgreSQL über das gewählte Release prüfen

Noch nicht bestätigt:

- konkrete Release-Version oder Digest
- PostgreSQL-Credential-Felder
- Persistenz- und DB-Variablen des finalen Releases
- Docker-in-Docker-Benötigung
- offizieller Cloud-Foundry-Test

## SkillHub Server

Bestätigte Quellen:

- Repository: <https://github.com/iflytek/skillhub>
- Release-Compose: <https://github.com/iflytek/skillhub/blob/main/compose.release.yml>
- Server-Dockerfile: <https://github.com/iflytek/skillhub/blob/main/server/Dockerfile>
- Java 21, Spring Boot 3 und Maven
- ausführbare JAR `app.jar`
- Docker-Port 8080
- PostgreSQL, Redis, S3-Storage und Scanner-Konfiguration

Noch nicht bestätigt:

- veröffentlichtes JAR-Artefakt
- Java-Buildpack-Kompatibilität
- Broker-Credential-Felder
- Redis TLS/Sentinel/Cluster-Mapping
- externes S3/Objekt-Storage-Mapping

## SkillHub Web

- Node/Vite-Build und Nginx-Runtime
- Docker-Port 80
- API-Upstream über `SKILLHUB_API_UPSTREAM`
- Öffentliche URL und Base-Path müssen zur CF-Route passen

## SkillHub Scanner

- Python 3.11/FastAPI/Uvicorn
- Docker-Port 8000
- Healthcheck `/health`
- Backend über `SKILLHUB_SECURITY_SCANNER_URL`
- CF-Port-Zuordnung für den Container muss vor Deployment geprüft werden

## Noch nicht bestätigt

- Cloud Foundry API, Organisation und Spaces
- Managed-Service-Angebote und Plans
- öffentliche Domains und TLS
- Enterprise-IdP
- GitLab-Runner und Registry-Zugriff
- Backup-/Restore-Automation
- interne `apps.internal`-Domain des Zieltenants
- Network-Policy-Funktion und CF-Clientberechtigungen
