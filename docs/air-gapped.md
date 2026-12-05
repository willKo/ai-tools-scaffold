# Air-gapped und offline Betrieb

## Betriebsziel

Die Plattform soll in einer Umgebung ohne direkten öffentlichen Internetzugriff
betreibbar sein. Nur der GitLab-Runner, die CF-API, die interne Registry und die
zugeordneten Unternehmensdienste benötigen Netzwerkverbindungen.

```text
Interner GitLab-Runner
  -> Cloud Foundry API
  -> interne Container-Registry
  -> Cloud Foundry Apps
  -> interne Managed Services
  -> interner IdP
  -> interne Remote-MCP-Server
```

## Anforderungen

### Interne Container-Registry

Für MCPHub, SkillHub Server, SkillHub Web und SkillHub Scanner sind gespiegte Images
erforderlich. Images werden außerhalb oder über einen genehmigten Transfer gespiegelt
und anschließend mit unveränderlichem Tag oder Digest referenziert.

Der CF-Deploymentprozess darf nur interne Registry-Adressen akzeptieren:

```text
INTERNAL_REGISTRY=registry.internal.example
MCPHUB_IMAGE=registry.internal.example/enterprise-ai/mcphub:<tag-or-digest>
SKILLHUB_BACKEND_IMAGE=registry.internal.example/enterprise-ai/skillhub-server:<tag-or-digest>
SKILLHUB_WEB_IMAGE=registry.internal.example/enterprise-ai/skillhub-web:<tag-or-digest>
SKILLHUB_SCANNER_IMAGE=registry.internal.example/enterprise-ai/skillhub-scanner:<tag-or-digest>
```

Der öffentliche GHCR-/Docker-Hub-Name darf nicht als produktive CF-Laufzeitquelle dienen.

### Image-Build

Alle Buildabhängigkeiten müssen vor der CF-Ausführung im Image enthalten sein:

- Node/pnpm-Abhängigkeiten für MCPHub
- Java/Maven-Artefakt für SkillHub Server
- Node/Vite-Buildartefakte für SkillHub Web
- Python-Paket für SkillHub Scanner
- CA-Zertifikate für interne TLS-Verbindungen

Der MCPHub-Dockerbuild darf keine externe Paketquelle zur Laufzeit benötigen.
Der erweiterte MCPHub-Container darf Docker-in-Docker nicht als Grundvoraussetzung
einführen, wenn Cloud Foundry privilegierte Operationen nicht erlaubt.

### GitLab-Runner

Der Runner benötigt:

- Zugriff zur CF-API
- Zugriff zur internen Registry
- Zugang zu geschützten, gemaskten CI-Variablen
- kein verfügbares öffentliches GitHub als Betriebsabhängigkeit

Der Source-Checkout des Projekts kann aus einer internen GitLab-Instanz erfolgen.
Der öffentliche GitHub-Scaffold wird nur als Vorlage genutzt.

### Managed Services

Die folgenden Dienste müssen air-gapped erreichbar sein:

- MCPHub PostgreSQL
- SkillHub PostgreSQL
- Redis, falls vom gewählten Release benötigt
- S3-kompatibles Object Storage
- Enterprise-IdP, falls Web-Login aktiviert ist

Broker-Credentials werden über `VCAP_SERVICES` oder über einen CF-Secret-Mechanismus
gebunden. Keine Broker-Passwörter dürfen in Registries, Images oder GitLab-Artefakten
stehen.

### Scanner

Der Scanner benötigt seinen internen Uvicorn-Port 8000 nicht öffentlich zu routen.
Optional kann ein LLM-Endpunkt verwendet werden:

- `SKILL_SCANNER_LLM_BASE_URL` auf einen internen Endpunkt setzen
- `SKILL_SCANNER_LLM_MODEL` auf ein internes Modell setzen
- API-Key aus geschützten GitLab-Variablen setzen

Host, Port und Pfad können unabhängig konfiguriert werden:

```text
SKILL_SCANNER_LLM_HOST=http://llm.apps.internal
SKILL_SCANNER_LLM_PORT=11434
SKILL_SCANNER_LLM_BASE_PATH=/v1
SKILL_SCANNER_LLM_MODEL=<model-name>
SKILL_SCANNER_LLM_API_KEY=<masked-secret>
```

Alternativ kann `SKILL_SCANNER_LLM_BASE_URL` als vollständige URL gesetzt werden.
Ein voller Override hat Vorrang vor Host, Port und Pfad.

Die Annahme für den PoC ist ein LLM als eigener interner Service in Cloud Foundry
oder als intern erreichbarer Unternehmensendpunkt:

```text
SKILL_SCANNER_LLM_BASE_URL=http://llm.apps.internal:<port>
```

`localhost` ist in der Scanner-App nicht der LLM-Host, sondern die Scanner-Instanz
selbst. Ein OpenAI-kompatibler Endpunkt oder die vom gewählten Scanner erwartete
API-Variante muss daher in `SKILL_SCANNER_LLM_BASE_URL` geprüft werden.

Ohne freigegebenes internes LLM:

- Regel-/lokale Scan-Funktionen weiter verwenden
- LLM-gestützte Prüfung explizit deaktivieren
- Freigabe nicht allein auf einen fehlenden Healthcheck stützen

### GitHub-/GitLab-Synchronisation

Externe GitHub-Synchronisation ist standardmäßig nicht Teil des offline Betriebs.
Sie darf nur aktiviert werden, wenn ein genehmigter interner GitHub- oder GitLab-Mirror
verwendet wird.

Der MCPHub-Remote-MCP-Zugriff darf auch nur interne, freigegebene Ziele verwenden.
Öffentliche MCP-Endpunkte benötigen eine explizite Egress-Freigabe.

## Netzwerkregeln

Erlaubte Richtungen:

```text
SkillHub Web -> SkillHub Backend: 8080
SkillHub Backend -> SkillHub Scanner: 8000
SkillHub Backend -> PostgreSQL: Brokerport
SkillHub Backend -> Redis: Brokerport
SkillHub Backend -> Object Storage: HTTPS
MCPHub -> registrierte interne MCP-Server: explicit allowlist
Apps -> Enterprise-IdP: HTTPS
```

Standardmäßig nicht erlaubte Richtungen:

- Scanner → öffentliches Internet
- SkillHub Web → Datenbank
- Web → Redis
- MCP-Clients → Scanner
- Apps → beliebige Zieladressen
- Remote-MCP-Server → beliebige interne Dienste

ASGs oder andere CF-Egress-Regeln müssen diese Richtungen auf Organisation-/Space-Ebene
ergänzen.

## Deployment-Ablauf

1. Cloud-Foundry-Ziel wählen.
2. Images in der internen Registry spiegeln.
3. Image-Digests in geschützten GitLab-Variablen festlegen.
4. Managed Services provisionieren.
5. Scanner, Backend, Web und MCPHub deployen.
6. Interne Routen und C2C-Policies setzen.
7. Egress-/ASG-Regeln prüfen.
8. Healthcheck und Smoke-Test ohne Internet ausführen.
9. OIDC mit internem IdP testen.

## Abnahmekriterien

- Der gesamte Initial-Start benötigt keinen öffentlichen Registry-Zugriff.
- Keine Runtime-Abhängigkeit lädt npm-, Maven-, Python- oder OS-Pakete nach.
- Keine GitHub-/GHCR-/Docker-Hub-Adresse steht in produktiven Deployments.
- Keine externe LLM-/OAuth-Abhängigkeit ist unkontrolliert aktiviert.
- Nicht autorisierte interne Egress-/C2C-Aufrufe werden abgewiesen.
- Backups und Restore funktionieren vollständig innerhalb des genehmigten Netzwerks.
