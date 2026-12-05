# Konfiguration

## Cloud Foundry

Vor dem Deployment müssen folgende Werte gesetzt werden:

```text
CF_API=https://api.<company>.example
CF_ORG=TODO
CF_DEV_SPACE=dev
CF_PROD_SPACE=prod
CF_REVIEW_SPACE=review
CF_APPS_DOMAIN=TODO
```

GitLab protected/masked Variablen:

- `CF_USERNAME`
- `CF_PASSWORD`
- `MCPHUB_CREDENTIAL_ENCRYPTION_KEY`
- `MCPHUB_IMAGE`
- `SKILLHUB_BACKEND_IMAGE`
- `SKILLHUB_WEB_IMAGE`
- `SKILLHUB_SCANNER_IMAGE`
- `INTERNAL_REGISTRY`
- `ENTERPRISE_IDP_ISSUER`
- Optional: `SKILL_SCANNER_LLM_BASE_URL`
- Optional: `SKILL_SCANNER_LLM_HOST`
- Optional: `SKILL_SCANNER_LLM_PORT`
- Optional: `SKILL_SCANNER_LLM_BASE_PATH`
- Optional: `SKILL_SCANNER_LLM_API_KEY`
- Optional: `SKILL_SCANNER_LLM_MODEL`

## Managed Services

Exakte Offering- und Plan-Namen aus `cf marketplace` übernehmen.

```bash
cf marketplace
```

TODO-Services:

- `mcphub-db`: PostgreSQL
- `skillhub-db`: PostgreSQL
- `skillhub-redis`: Redis
- `skillhub-storage`: Object Storage

Getrennte Datenbanken und Benutzer werden empfohlen. Gemeinsam genutzte DB-Server sind nur zulässig,
wenn Datenbank-, Benutzer- und Brokergrenzen dies sicher ermöglichen.

## VCAP_SERVICES

Cloud Foundry stellt gebundene Services als `VCAP_SERVICES` bereit. Das gilt auch für
direkte Docker-Images.

Ein eigener Dockerfile ist zunächst nicht erforderlich, wenn das gewählte Upstream-Release
die Daten aus Umgebungsvariablen oder VCAP-Bindings selbst verarbeitet. Ein eigener
Start-Wrapper in `docker/` ist nur erforderlich, wenn Broker-Felder zuerst in
Release-spezifische Variablen übersetzt werden müssen.

Der Veröffentlichungsscaffold enthält bewusst keinen VCAP-Wrapper, weil die
Broker-Felder und Release-Startkommandos noch nicht bestätigt sind. Ein späterer
Wrapper darf nur allgemein bekannte Felder setzen. Broker-spezifische Felder müssen
nach dem Service-Angebot ergänzt werden. Die Startkommandos und Varianten des
Upstream-Entrypoints sind releaseabhängig und dürfen nicht geraten werden.

Release-spezifische Service-Felder wie JDBC URI, TLS, Redis Password/TLS oder S3 Endpoint/Bucket
dürfen nicht geraten werden; sie werden aus dem gewählten Compose-Release übernommen.
