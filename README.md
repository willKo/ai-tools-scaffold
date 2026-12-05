# Enterprise AI Resource Hub

> **Status:** öffentliches Planungs-/Scaffolding-Projekt. Kein produktionsfertiger
> Deployment-Code. Umgebungen, Broker, Releases, OAuth und Service-Variablen werden
> anhand der jeweiligen Plattform dokumentiert.

Dieser PoC-Entwurf stellt MCPHub und SkillHub auf Cloud Foundry bereit und verwaltet
Skills sowie Remote-MCP-Server als interne Unternehmensressourcen.

Der erste Scaffold ist bewusst nicht produktionsfertig:

- Cloud Foundry API, Organisation und Service-Pläne sind Platzhalter.
- MCPHub-/SkillHub-Releases und deren Umgebungsvariablen müssen bestätigt werden.
- PostgreSQL und Redis sind für beide Apps vorgesehen; Object Storage folgt dem gewählten SkillHub-Release.
- Der MCP-Adapter ist als optionaler Folgeschritt dokumentiert.
- OAuth wird zunächst über GitLab OIDC vorbereitet; Keycloak bleibt später als Enterprise-IdP möglich.

## Zielarchitektur

```text
Agent / IDE
  |
  +--> MCPHub --> Remote-MCP-Server
  |       |
  |       +--> MCPHub PostgreSQL
  |
  +--> SkillHub Web/API --> SkillHub PostgreSQL
                             SkillHub Redis
                             Object Storage
                             Security Scanner

Optional: MCP-Adapter --> SkillHub REST API
```

## Technologiestack nach offizieller Quelle

- MCPHub: Node.js 22, TypeScript, React/Vite und Docker.
- SkillHub Backend: Java 21, Spring Boot 3, Maven und Docker.
- SkillHub Web: Node/Vite-Build und Nginx-Docker-Runtime.
- SkillHub Scanner: Python 3.11, FastAPI/Uvicorn und Docker.

MCPHub wird zunächst über sein Docker-Image geplant. SkillHub kann als getrennte
Docker-Images betrieben werden; der Java-Server kann alternativ mit dem Java-Buildpack
aus seinem Maven-Projekt geprüft werden.

## Repository-Inhalt

- `cf/`: Cloud Foundry Manifests und Service-Definitionen
- `docker/`: Platz für einen späteren, release-spezifischen VCAP-Start-Wrapper
- `scripts/`: Deployment- und Konfigurationshilfen
- `docs/`: Architektur, Security, Konfiguration und Abnahmekriterien
- `.gitlab-ci.yml`: wiederverwendbare GitLab-CI-Vorlage für MR-, `dev`- und `main`-Deployments

GitHub dient in diesem Projekt als öffentliches Vorlage-/Scaffolding-Repository.
Aktives Cloud-Foundry-Deployment und geschützte Parameter werden in einem privaten
oder separaten GitLab-Projekt gesetzt. Auf GitHub ist daher keine CI notwendig.

## Dokumentation

- [Umsetzungsleitfaden](docs/umsetzungsleitfaden.md): deutschsprachiger, arc42-orientierter
  Roter Faden von den Voraussetzungen bis zur Abnahme.
- [Architektur](docs/architecture.md): Komponenten, Daten und Netzwerk
- [Konfiguration](docs/configuration.md): Cloud Foundry, Managed Services und VCAP_BINDING
- [Deployment-Modell](docs/deployment-model.md): direkte Docker-Images und optionaler Wrapper
- [Security](docs/security.md): OAuth, Rollen und Berechtigungen
- [Abnahmekriterien](docs/acceptance.md): prüfbare PoC-Kriterien
- [Release-Nachweis](docs/release-evidence.md): bestätigte und noch offene Release-Eigenschaften
- [Offene Entscheidungen](docs/open-questions.md): priorisierte Fragen vor dem Deployment
- [Rollenmodell](docs/roles.md): Plattform-, Skill-, MCP- und Nutzersichten
- [Struktur-/Zusammenspiellreview](docs/review.md): Komponenten, Datenfluss und Prüfpunkte
- [Air-Gapped Betrieb](docs/air-gapped.md): interne Registry, Spiegelung und Egress-Grenzen

## Branch-/Deployment-Modell

| Ziel | Branch/Trigger | CF-Ziel | Deployment |
|---|---|---|---|
| Merge Request aus Feature-Branch | `merge_request_event` | `<review_org>/<review_space>` | automatisch |
| Entwicklung | `dev` | `<dev_org>/<dev_space>` | automatisch |
| Produktion | `main` | `<prod_org>/<prod_space>` | manuell freigegeben |

Review-Apps erhalten eine eindeutige ID wie `mcphub-mr-123`.

## Schnellstart

1. Cloud Foundry Werte in [docs/configuration.md](docs/configuration.md) ermitteln.
2. GitLab CI Variablen setzen.
3. Einmalig Services in den Zielspaces anlegen:
   ```bash
   ./scripts/cf-provision.sh dev
   ./scripts/cf-deploy.sh dev
   ```
4. MR-Pipeline ausführen und Abnahmekriterien aus [docs/acceptance.md](docs/acceptance.md) prüfen.

CF CLI und Docker werden lokal bzw. in GitLab Runnern benötigt.
