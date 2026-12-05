# Umsetzungsleitfaden Enterprise AI Resource Hub

**Status:** Technischer PoC-Entwurf
**Sprache:** Deutsch
**Zielplattform:** Cloud Foundry
**CI/CD:** GitLab
**Letzter Prüfschritt:** siehe [Abnahmekriterien](acceptance.md)

Dieser Leitfaden ist als deutschsprachige, arc42-orientierte Dokumentation aufgebaut.
Die gefüllten Abschnitte beschreiben die PoC-Richtung. Alle Stellen mit `TODO` sind
vor dem ersten echten Deployment verbindlich zu prüfen oder zu ersetzen.
Skills können inhaltlich deutsch oder englisch sein.

## 1. Einführung und Ziele

### 1.1 Ziel

Die Plattform verwaltet unternehmensinterne KI-Ressourcen zentral:

- MCPHub bündelt Remote-MCP-Server.
- SkillHub verwaltet versionierte Skills und deren Freigabestatus.
- Optional verbindet ein MCP-Adapter lesende SkillHub-Funktionen mit MCPHub.
- Weitere spätere Ressourcentypen werden über dieselben administrativen Grundprinzipien
  geprüft: Identität, Berechtigung, Versionierung, Lifecycle und Auditierung.

### 1.2 Qualitätsziele

1. Konfiguration und Daten bleiben bei Neustart und Redeployment erhalten.
2. Skills und MCP-Konfigurationen werden nicht unkontrolliert in Git veröffentlicht.
3. Benutzer erhalten nur die für ihre Rolle notwendigen Rechte.
4. Images, Konfigurationsstand und Deployments bleiben nachweisbar und reproduzierbar.
5. Der PoC kann zunächst manuell gestartet und später automatisiert betrieben werden.

## 2. Randbedingungen

- Cloud Foundry stellt Docker-Apps und Managed Services bereit.
- GitLab verwaltet Quellcode, Pipeline und geschützte Variablen.
- Die produktiven Cloud Foundry API-, Org-, Space- und Domainwerte sind noch unbekannt.
- PostgreSQL und Redis können mit vorhandenen Managed-Service-Angeboten bereitgestellt werden.
- Object Storage und ein Scanner hängen vom gewählten SkillHub-Release ab.
- Die PDF beschreibt einen Technischen PoC und ist nicht praktisch getestet.
- Azure ist für dieses Projekt nicht vorgesehen.

## 3. Kontextabgrenzung

### 3.1 Fachlicher Kontext

```text
Mitarbeitende / Agenten
          |
          +--> MCPHub --> Remote-MCP-Server
          |
          +--> SkillHub Web/API --> Skills und Freigaben

Plattformadministration
          |
          +--> GitLab CI/CD
          +--> Cloud Foundry
          +--> Managed Services
          +--> Enterprise Identity Provider
```

### 3.2 Technischer Kontext

- MCPHub und SkillHub werden auf CF über das jeweils unterstützte Release-Artefakt betrieben:
  Docker-Image, Buildpack/Quellartefakt oder ausführbares JAR/Binärartefakt.
- Für den ersten PoC wird das gepinnte Docker-Image bevorzugt, wenn es offiziell verfügbar ist.
- MCPHub ist Node.js/TypeScript und verwendet Node 22.
- SkillHub Server ist Java 21/Spring Boot 3.
- SkillHub Web ist eine Node/Vite-Buildzeit mit Nginx-Runtime.
- SkillHub Scanner ist Python 3.11/FastAPI.
- MCPHub nutzt eine separate PostgreSQL-Datenbank.
- SkillHub nutzt PostgreSQL, Redis und voraussichtlich Object Storage.
- SkillHub und MCPHub werden über getrennte öffentliche Routen bereitgestellt.
- Der Scanner wird separat und zunächst ohne öffentliche Route betrieben.
- Mitarbeiter melden sich über einen IdP an.

## 4. Lösungsstrategie

Die Umsetzung folgt in dieser Reihenfolge:

1. Releases und Integrationsschnittstellen festlegen.
2. Managed Services in den Zielspaces provisionieren.
3. Je Komponente das geeignete Format auswählen: Docker-Image, Buildpack oder JAR/Executable.
4. MCPHub und SkillHub Backend, Web und Scanner über das gewählte Format deployen.
5. Gemeinsame Identität und Rollen prüfen.
6. Optional einen kleinen MCP-Adapter für lesende SkillHub-Funktionen ergänzen.
7. Backup, Wiederherstellung und Upgrade testen.

Ein eigenes Dockerfile ist kein Startpunkt. Zuerst ist pro Komponente zu entscheiden,
ob Cloud Foundry das verfügbare JAR, Quellartefakt oder gepinnte Docker-Image besser
unterstützt. Ein eigener Dockerfile wird erst erstellt, wenn ein ausgewähltes Release
ohne direkte Cloud Foundry Integration nicht vollständig konfigurierbar ist.

Siehe [Deployment-Modell](deployment-model.md).

## 5. Bausteinsicht

| Baustein | Verantwortung | Status |
|---|---|---|
| MCPHub | Remote-MCP-Server registrieren und bereitstellen | `TODO`: Release pinnen |
| MCPHub PostgreSQL | MCP-Konfiguration und Benutzerdaten persistieren | `TODO`: Offering und Plan |
| SkillHub Backend | Skills, Metadaten, Versionen und Berechtigungen | `TODO`: Release und Variablen |
| SkillHub Web | Benutzeroberfläche | `TODO`: Release und Route |
| SkillHub PostgreSQL | Skill-Metadaten und Freigaben persistieren | `TODO`: Offering und Plan |
| SkillHub Redis | Cache/Sitzungsdaten je Release konfigurieren | `TODO`: Offering und Plan |
| Object Storage | Skill-Pakete persistent speichern | `TODO`: Offering, Plan und Bucket |
| Scanner | Sicherheitsprüfung von Skill-Paketen | `TODO`: Release und Schnittstelle |
| MCP-Skill-Adapter | Optionaler lesender MCP-Zugriff auf SkillHub | Geplanter Folgeschritt |

## 6. Laufzeitsicht

### 6.1 Deployment eines Release

1. Image-Tag oder Digest prüfen und speichern.
2. CF-CLI im GitLab Job authentifizieren.
3. Ziel-Org und Ziel-Space auswählen.
4. Managed Services binden.
5. Secrets aus geschützten GitLab-Variablen setzen.
6. MCPHub/SkillHub-App mit `cf push --docker-image` ausrollen.
7. Startlogs prüfen.
8. Healthcheck und Smoke-Test ausführen.

### 6.2 Aufruf eines MCP-Servers

```text
Agent / IDE
  -> MCPHub-MCP-Endpunkt
  -> Berechtigungsprüfung
  -> ausgewählter Remote-MCP-Server
  -> Antwort
```

### 6.3 Abruf eines Skills

```text
Agent / CLI
  -> SkillHub Registry
  -> Benutzer-/Gruppenberechtigung
  -> veröffentlichte Skill-Version
  -> Download in den lokalen Agent-Kontext
```

Ein Skill wird bei Download nicht automatisch in jedem Agent aktiviert.

## 7. Verteilungssicht

### 7.1 Umgebungen

| Umgebung | CF-Ziel | Deployment |
|---|---|---|
| Review/MR | Review-Space, app-mr-ID | automatisch bei Merge Request |
| Development | Dev-Space | automatisch bei `dev` |
| Production | Prod-Space | manuell bei `main` |

Die konkreten Organisationen, Domains und Spaces sind noch mit Platzhaltern versehen.

### 7.2 GitLab CI

Die Pipeline enthält:

- `validate`: Mindeststruktur und Skript-Syntax prüfen.
- `build`: derzeit leer, weil zuerst gepinnte Upstream-Images festgelegt werden.
- `provision`: Managed Services in `dev` anlegen.
- `deploy_review`: Merge-Request-App erstellen.
- `deploy_dev`: `dev` automatisch ausrollen.
- `deploy_main`: `main` nur manuell ausrollen.
- `verify`: Healthchecks und Smoke-Tests ergänzen.

## 8. Querschnittliche Konzepte

### 8.1 Pinning

Verwende für produktionsnahe Deployments keinen Floating-Tag wie `latest`.

Erlaubt:

- Release-Tag mit unveränderlichem Inhalt
- Registry-Digest
- Versionsstring plus Digest in der CI-Konfiguration

`TODO` im Repository:

- MCPHub Release
- SkillHub Backend Release
- SkillHub Web Release
- SkillHub Scanner Release
- Registry-Zugriff

### 8.2 Secrets

Secrets gehören nicht in:

- Manifestdateien
- GitLab-Repository
- Dockerfiles
- Logs
- Pipeline-Artefakte

Geschützte GitLab-Variablen:

- CF-Zugang
- MCPHub Encryption Key
- Registry-Zugang, falls privat
- IdP-Clientdaten

Der MCPHub Encryption Key muss stabil bleiben und muss gesichert werden.

### 8.3 VCAP_SERVICES

Cloud Foundry liefert gebundene Services über `VCAP_SERVICES`:

```json
{
  "postgresql": [
    {
      "name": "mcphub-db",
      "credentials": {}
    }
  ]
}
```

Das tatsächliche Broker-Schema ist zu ermitteln. Erst danach dürfen die
`vcap_to_env.py`-Mappings vollständig implementiert werden.

Ohne erforderliche Übersetzung kann MCPHub/SkillHub direkt starten.
Ein VCAP-Wrapper ist erst nötig, wenn ein Release die Broker-Felder nicht selbst liest.

CF-spezifische Startpunkte:

- MCPHub liest `PORT` und kann damit auf den CF-Port lauschen. PostgreSQL-Variablen
  müssen mit `DATABASE_URL` oder den konkreten MCPHub-Feldern des gewählten Releases abgeglichen werden.
- SkillHub Spring Boot benötigt PostgreSQL-Variablen und kann Redis S3/TLS über
  `SPRING_*`- bzw. `SKILLHUB_*`-Variablen erhalten. Die Release-Compose-Datei ist verbindliche Referenz.
- SkillHub Web und Scanner verwenden feste Containerports. Ein Start-Wrapper oder eine
  Runtime-Konfiguration kann nötig sein, damit sie den Cloud-Foundry-`PORT` verwenden.

- SkillHub Web kommuniziert über eine interne Route mit dem Backend.
- SkillHub Backend kommuniziert über eine interne Route mit dem Scanner.
- Web, Backend und Scanner erhalten gezielte CF Network Policies.
- PostgreSQL, Redis und Object Storage bleiben gebundenen Services vorbehalten.

Siehe [Konfiguration](configuration.md).

### 8.4 Authentifizierung und Autorisierung

Startphase:

- GitLab OIDC als Web-Login prüfen.
- Keycloak als späterer Enterprise-IdP vorbereiten.

Vor Abnahme prüfen:

- OIDC Redirects
- MCP OAuth Discovery
- PKCE
- Audience
- Scopes
- 401/403 Verhalten
- Benutzeridentität bei Remote-MCP-Aufrufen
- Service-Accounts mit minimalen Rechten

Siehe [Security](security.md).

### 8.5 Logging und Audit

Zu erfassen sind:

- Benutzer und Rolle
- MCP-Server-Aufruf
- Skill-Upload, Freigabe und Download
- Deployment und Release-Digest
- Abgelehnte Zugriffe

Nicht protokollieren:

- Access-/Refresh-Tokens
- Encryption Keys
- Datenbankpasswörter
- unmaskierte Skill-Inhalte

## 9. Architekturentscheidungen

| Entscheidung | Aktuelle Vorgabe | Offener Punkt |
|---|---|---|
| MCPHub Deployment | Gepinntes Docker-Image direkt über CF | Release, Startport und DB-Variablen |
| SkillHub Deployment | Backend, Web und Scanner getrennt | Compose-Variablen und Scanner-Schnittstelle |
| Datenbank | Zwei separate PostgreSQL-Services | Offering und Plan |
| Redis | Managed Service mit TLS prüfen | Offering, Plan und Authentifizierung |
| Object Storage | Persistent für Skill-Pakete | Broker, Bucket und Credential-Felder |
| IdP | GitLab OIDC als erster Test, später Keycloak | Provider-Fähigkeit im gewählten Release |
| Adapter | Zunächst keine Implementierung | Erst nach erfolgreichem Kern-PoC |
| CI | GitLab main/dev/MR-Modell | CF API, Org, Spaces und Domains |

## 10. Qualitätsanforderungen

Prüfbare Anforderungen:

- MCPHub startet mit gebundener Datenbank.
- SkillHub startet mit seinen Abhängigkeiten.
- Daten über Restart und Redeployment hinaus erhalten.
- Agent ruft einen Remote-MCP-Server über MCPHub auf.
- Agent findet und erhält einen freigegebenen Skill.
- Nicht autorisierte Aufrufe werden abgelehnt.
- Secrets erscheinen nicht in Git oder Logs.
- Gepinntes Release wird reproduzierbar deployt.
- Wiederherstellung wird mit bekanntem Restore-Punkt getestet.

Siehe [Abnahmekriterien](acceptance.md).

## 11. Risiken und technische Schulden

| Risiko | Auswirkung | Gegenmaßnahme |
|---|---|---|
| Release-spezifische Variablen unbekannt | Fehlstart oder Datenverlust | Release-Dokumentation gegen Konfiguration prüfen |
| MCPHub Docker-Entrypoint startet Docker-in-Docker | Erweiterte Rechte sind in CF nicht tragbar | Standardbild ohne Docker-Funktionen oder bestätigte Alternative prüfen |
| Broker-Felder unbekannt | VCAP-Mapping scheitert | `cf env`, Broker-Doku und Testbinding nutzen |
| OIDC wird nicht vollständig unterstützt | Agent- oder Browserzugriff scheitert | Vor Adapter-Bau OAuth Discovery und PKCE testen |
| Skill-Dateien bleiben im Container | Datenverlust | Object Storage erzwingen |
| Floating Images | Nicht reproduzierbares Deployment | Tag/Digest pinnen |
| Gemeinsame Datenbank oder Benutzer | Vermischung der Daten | getrennte Services und Benutzer verwenden |

## 12. Glossar

- **CF**: Cloud Foundry
- **MCP**: Model Context Protocol
- **MCPHub**: Registry und Proxy für Remote-MCP-Server
- **Skill**: Versionierter, wiederverwendbarer Agent-Inhalt
- **SkillHub**: Verwaltung, Freigabe und Distribution von Skills
- **Adapter**: Optionaler Übersetzungsdienst MCP zu SkillHub REST
- **IdP**: Identity Provider
- **OIDC**: OpenID Connect
- **PKCE**: Proof Key for Code Exchange
- **VCAP_SERVICES**: Cloud Foundry Umgebungsvariable für gebundene Services
- **Digest**: Kryptografischer Hash eines bestimmten Container-Images
- **PoC**: Nachweis der technischen Machbarkeit, kein Produktionsbetrieb
