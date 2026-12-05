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
- Interne Kommunikation: bevorzugt CF interne Routen und Network Policies.
- Scanner und Datenbanken werden nicht öffentlich geroutet.
- TLS endet am Platform-/Ingress-Layer; interne TLS-Anforderungen pro Managed Service prüfen.

## Skalierung

Der erste PoC läuft mit je einer Instanz. SkillHub Web/API und MCPHub können später separat skaliert werden.
Redis/Storage sowie Datenbankverbindungspools müssen vor horizontaler Skalierung getestet werden.
