# Architektur

## Komponenten

| Komponente | Rolle | Persistenz |
|---|---|---|
| MCPHub | Registrierung und Bündelung von Remote-MCP-Servern | PostgreSQL |
| SkillHub Web/API | Verwaltung, Freigabe und Abruf versionierter Skills | PostgreSQL, Redis, Object Storage |
| SkillHub Scanner | Prüfung von Skill-Paketen | Release-spezifisch |
| Optionaler Skill MCP-Adapter | MCP-Tool-Oberfläche für lesende SkillHub-Funktionen | Keine eigene Persistenz |

Die offiziellen Repositories bestätigen:

- **MCPHub:** Node.js/TypeScript-Backend mit React/Vite-Frontend. Das Docker-Image
  verwendet Node 22, Port 3000 und `node dist/index.js`. Es kann `PORT` als Portvariable lesen.
- **SkillHub:** Java 21/Spring-Boot-Backend mit Maven-Wrapper und `app.jar`, React/TypeScript/Vite-Web
  und einen Python/Uvicorn-Security-Scanner.
- **SkillHub Images:** Backend, Web und Scanner werden offiziell als getrennte
  Docker-Images veröffentlicht.

MCPHub ist für den PoC kein JAR-Projekt. SkillHub kann alternativ aus dem Source-Checkout
mit dem Java-Buildpack gebaut werden, weil Maven und eine ausführbare JAR vorhanden sind.
Der bevorzugte erste Cloud-Foundry-Pfad bleibt bei gepinnte, offiziellen Docker-Releases.

## Datenklassifizierung

Skills können unternehmensinterne Inhalte enthalten. Deshalb gelten:

- Skills und MCP-Konfigurationen werden nicht als unstrukturierte Daten in das GitLab-Repository kopiert.
- Secrets werden ausschließlich durch GitLab protected/masked CI-Variablen oder Cloud Foundry User-provided Services bereitgestellt.
- PostgreSQL-Datenbanken werden getrennt.
- Redis wird nur in der privaten App-Kommunikation genutzt.
- Object Storage wird für Skill-Pakete verwendet.

## Netzwerk

- Öffentliche Routen: MCPHub, SkillHub Web/API.
- Öffentliche API-Routen sind nur soweit erforderlich bereitzustellen.
- Interne Kommunikation: CF interne Routen plus Network Policies.
- Web→Backend: HTTP-Port 8080.
- Backend→Scanner: HTTP-Port 8000.
- Scanner und Datenbanken werden nicht öffentlich geroutet.
- TLS endet am Platform-/Ingress-Layer; interne TLS-Anforderungen pro Managed Service prüfen.

## Skalierung

Der erste PoC läuft mit je einer Instanz. SkillHub Web/API und MCPHub können später separat skaliert werden.
Redis/Storage sowie Datenbankverbindungspools müssen vor horizontaler Skalierung getestet werden.

## CF Network Policies

Die Apps erhalten standardmäßig keine Anwendungsseite-App-to-App-Konnektivität.
Der Deployment-Script setzt daher gezielte Policies:

```text
skillhub-web     -> skillhub-backend:8080
skillhub-backend -> skillhub-scanner:8000
mcphub           -> externe Remote-MCP-Server: freigegebene Zielports
```

Beispiel:

```bash
cf add-network-policy skillhub-backend \
  --destination skillhub-scanner \
  --protocol tcp \
  --port 8000
```

Die internen DNS-Namen werden als `*.apps.internal` geroutet, zum Beispiel:

- `skillhub-backend.apps.internal`
- `skillhub-scanner.apps.internal`

Die exakten Hostnamen werden für Review-Apps mit der Merge-Request-ID erweitert.
PostgreSQL, Redis und Object Storage werden über CF Service Bindings und nicht über
Anwendungsrouten erreicht. Remote-MCP-Server außerhalb der CF-Apps benötigen
standardmäßig outbound Egress-Freigaben oder C2C-Richtlinien nach ASG/Policy-Modell
des Cloud-Foundry-Tenants.
