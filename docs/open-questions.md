# Offene Entscheidungen und Fragen

Diese Liste trennt Entscheidungen, die vor dem ersten Deployment getroffen werden
müssen, von späteren Produktivanforderungen. Vorschläge sind Standardwerte für den
PoC und keine bestätigten Produktivvorgaben.

## Empfohlene Vorentscheidung

Für einen ersten PoC wird folgende Struktur vorgeschlagen:

- ein kleiner MVP-Identity-Provider mit GitLab OIDC
- eigene PostgreSQL-Services für MCPHub und SkillHub
- Redis Managed Service für SkillHub
- S3-kompatibles Object Storage für Skills
- Docker-Images als primäres Deploymentformat
- gepinnter Release-Digest statt Floating Tags
- getrennte Apps für MCPHub, SkillHub Web, Backend und Scanner
- interne CF-Verbindungen nur für Web→Backend und Backend→Scanner
- Review-App pro Merge Request
- manuelles Main-/Produktion-Deployment

Diese Entscheidungen halten den PoC klein und isoliert. Sie dürfen erst nach der
CF-, Broker- und Release-Prüfung als final gelten.

## Bereits getroffene Entscheidungen

| Thema | Entscheidung | Offener Punkt |
|---|---|---|
| PostgreSQL | separate Services für MCPHub und SkillHub | Offering-, Plan- und Broker-Credential-Namen |
| Redis | Managed Redis möglich; zunächst optional testen | Wird Redis vom gewählten Release zwingend benötigt? |
| Object Storage | S3-kompatibler CF Managed Service | presigned URLs und VCAP-Credential-Mapping |
| Authentifizierung | bis Release-Prüfung offen | Native OAuth-/OIDC-Unterstützung beider Produkte |
| Rollen | Nutzer, Skill-Publisher, Plattform-Admin, Skill-Autor, Skill-Reviewer | konkrete Gruppen-/Feldmapping |
| MCP-Zugriff | benutzerspezifische Tokens bevorzugen | OAuth Discovery, PKCE, Audience und Scopes |
| Deployment | offizielle gepinnte Docker-Images bevorzugen | Java-Buildpack nur als alternative Validierung |
| Review-Apps | Apps und MR-spezifische Services automatisch löschen | keine parallele Shared-Service-Nutzung |
| Netzwerkmode | air-gapped/internal-first | interne Registry, IdP, LLM und Remote-MCP-Ziele |

## Annahme für den lokalen LLM

Der Scanner verwendet einen internen LLM-Service, nicht einen öffentlichen Provider.
Als Startname wird `llm.apps.internal` mit einem bestätigten Port angenommen.
Der konkrete Pfad ist erst nach LLM-/Scanner-Vertragsprüfung endgültig.

## Noch offene Integrationsentscheidungen

Diese Punkte sind keine bloßen Bestätigungen. Das aktuelle Scaffolding darf dafür
noch nicht als ausführbarer Produktivcode betrachtet werden:

1. Welche konkrete VCAP-Credential-Felder liefert der gewählte PostgreSQL-Broker?
2. Welche Cloud-Foundry-Variablen verwendet MCPHub für PostgreSQL und TLS?
3. Welche Redis-Variablen verwendet die gewählte SkillHub-Release?
4. Welche S3-/Object-Storage-Felder liefert der Broker und unterstützt SkillHub sie?
5. Lauscht jedes Upstream-Image auf `$PORT` oder benötigt es einen Start-Wrapper?
6. Welche OIDC-/OAuth-Fähigkeit unterstützen MCPHub und SkillHub im gewählten Release?
7. Welches CF-Offering und welcher Plan gelten für PostgreSQL, Redis und Storage?
8. Sind `apps.internal` und C2C Network Policies in der Ziel-Organisation freigegeben?
9. Welche Release-Digests, Registries und Image-Spiegelungen werden verbindlich?

## P0 vor dem ersten Deployment

### Cloud Foundry

1. Welche CF API, Organisation und Spaces werden verwendet?
2. Welche öffentlichen Domains stehen für MCPHub, SkillHub Web und die API zur Verfügung?
3. Ist die interne Domain `apps.internal` aktiviert?
4. Sind Docker-Anwendungen erlaubt und welche Registry darf gepullt werden?
5. Sind C2C Network Policies für diese Rolle erlaubt?
6. Welche CF-Rolle oder SSO-Authentifizierung kann die GitLab-Pipeline nutzen?

Vorgeschlagener Wert:

- drei Spaces: `dev`, `review`, `prod`
- private interne Kommunikation über `apps.internal`
- Docker-Images aus einer kontrollierten Registry
- Cloud Foundry-Authentifizierung über kurze CI-Credentials oder Workload-Identity

### Managed Services

1. Welche Offering- und Plan-Namen liefert `cf marketplace` für PostgreSQL?
2. Gibt es getrennte PostgreSQL-Services oder einen gemeinsamen Broker?
3. Welches Redis-Angebot unterstützt Version, Passwort, TLS und gewünschte Region?
4. Welches Object-Storage-Angebot unterstützt S3-kompatible Credentials?
5. Welche Service-Parameter erzeugen JDBC-URLs, Bucketnamen und TLS-Flags?
6. Sind getrennte Benutzer und Datenbanken für MCPHub und SkillHub erforderlich?

Vorgeschlagener Wert:

- getrennte PostgreSQL-Services für MCPHub und SkillHub
- Redis Managed Service
- S3-kompatibles Object Storage
- keine gemeinsam verwendeten Datenbank-Credentials

### Gepinnte Releases

1. Welche MCPHub-Version wird unterstützt?
2. Welche SkillHub-Version liefert `server`, `web` und `scanner` gemeinsam?
3. Ist die Scanner-Kompatibilität für diese SkillHub-Version bestätigt?
4. Welche Image-Digests oder unveränderlichen Tags werden verwendet?
5. Sollen MCPHub und SkillHub aus ihrer offiziellen Registry oder gespiegelt verwendet werden?

Vorgeschlagener Wert:

- ein Release-Digest pro App
- gleiches `SKILLHUB_VERSION` für Server, Web und Scanner
- keine `latest`-Tags

### MCPHub

1. Unterstützt das gewählte Release PostgreSQL direkt oder nur Datei-Persistenz?
2. Welche Datenbankvariablen sind erforderlich?
3. Bleibt die Daten über Redeployments erhalten?
4. Unterstützt MCPHub `PORT`, oder benötigt es einen Start-Wrapper?
5. Wie wird der Encryption Key über Neustarts hinweg gespeichert?
6. Ist Docker-in-Docker eine tatsächliche Release-Notwendigkeit oder nur für die erweiterte Imagevariante?

### SkillHub

1. Welchen festen Port verwendet das Backend nach CF-Routing?
2. Unterstützt das Web den CF-`PORT` oder muss Nginx konfiguriert werden?
3. Unterstützt der Scanner den CF-`PORT` oder läuft er ausschließlich auf 8000?
4. Welche exakt benötigten Storage-Variablen stammen aus `compose.release.yml`?
5. Welche Redis-TLS-, Sentinel- oder Cluster-Variablen sind nötig?
6. Ist `SKILLHUB_PUBLIC_BASE_URL` für getrennte Web-/API-Routen identisch oder gibt es Subpaths?

Vorgeschlagener Wert:

- Backend-Port 8080
- Web-Port 80 mit geprüfter CF-Port-Anpassung
- Scanner-Port 8000
- externe oder Managed-S3-Storage-Konfiguration

## P1 vor Authentifizierung und Benutzerbetrieb

### Identity Provider

1. Wird GitLab OIDC als erster MVP-IdP verwendet?
2. Welche Enterprise-Variante ersetzt oder ergänzt GitLab später?
3. Welche OIDC-Issuer-, Client-ID-, Redirect-, Audience- und Scope-Werte gelten?
4. Unterstützen MCPHub und SkillHub den gewählten IdP native?
5. Wird Direct Auth zusätzlich benötigt?
6. Unterstützt SkillHub Device Authorization und wie wird die Client-ID vergeben?

Vorgeschlagener Start:

- GitLab OIDC nur für einen isolierten PoC
- später Keycloak oder ein bereits genehmigter Enterprise-IdP
- keine reine OAuth-Proxy-Lösung als Ersatz für native Berechtigungsprüfung

### Rollen und Berechtigungen

1. Sind die Rollen `platform_admin`, `skill_publisher`, `skill_reader`, `mcp_admin`,
   `mcp_user` und `security_reviewer` ausreichend?
2. Welche GitLab/Gruppen-/IdP-Gruppen werden auf diese Rollen gemappt?
3. Welche Skills sind öffentlich, intern oder rollenbasiert?
4. Wer darf MCP-Serverkonfigurationen, Credentials und Freigaben ändern?
5. Wer darf eine Skill-Version veröffentlichen, zurückziehen oder löschen?

### Vorgeschlagenes Rollenmodell

Das Rollenmodell wird bewusst klein gehalten und als kombinierbare Unternehmensrollen
modelliert. Die Detailrechte der Upstream-Produkte müssen auf die tatsächlichen
Release-Fähigkeiten abgebildet werden.

| Rolle | Sichtbar für | Darf |
|---|---|---|
| Benutzer | Angemeldeter Mitarbeiter | freigegebene Skills finden und installieren; freigegebene MCP-Funktionen verwenden |
| Skill-Autor | Autorengruppe | eigene Skill-Versionen hochladen und Entwürfe verwalten |
| Skill-Reviewer | Sicherheits-/Fachgruppe | entwürfe prüfen, freigeben oder ablehnen |
| Skill-Publisher | Publishing-Gruppe | veröffentlichte Skills verwalten, zurückziehen oder löschen |
| MCP-Benutzer | Benutzergruppe | autorisierte Remote-MCP-Server und Tools verwenden |
| MCP-Administrator | Plattformgruppe | MCP-Server, Gruppen und Benutzerrechte verwalten |
| Plattform-Administrator | Kleine IT-Betriebsgruppe | Hub, Services, Releases, Secrets und Infrastruktur verwalten |
| Security Reviewer | Security-Gruppe | Scan-Ergebnisse und veröffentlichungsblockierende Befunde prüfen |
| Audit-Viewer | Audit-/Kontrollgruppe | Leserechte auf Audit-Events, ohne Skill- oder Secret-Inhalte zu ändern |

Für den PoC werden nur drei reale Gruppen empfohlen:

- `ai-platform-admin`
- `skillhub-publisher`
- `ai-user`

Optional kann `skillhub-reviewer` als eigene Gruppe hinzugefügt werden. MCPHub kann
seine eigenen lokalen Benutzer zunächst behalten, sollte aber langfristig die
Unternehmensidentität und Gruppenansprüche erhalten.

### Verbotene Kombinationen

Für den PoC sollte keine einzelne Person automatisch alle Rechte erhalten:

- Plattform-Administrator darf keine Skill-Freigabe selbst abnehmen.
- Skill-Reviewer darf keine Plattform-Secrets verändern.
- MCP-Benutzer darf keine Remote-MCP-Konfiguration ändern.
- Skill-Autor darf keine eigene Version veröffentlichen, wenn Vier-Augen-Prüfung gilt.

Die Vier-Augen-Prüfung ist keine Produktvorgabe der PDF, sondern eine empfohlenen
Unternehmenskontrolle für interne oder sicherheitskritische Skills.

## P2 vor produktionsnahem Betrieb

### Betrieb

1. Welche Instanzenanzahlen gelten für MCPHub, SkillHub und den Scanner?
2. Sind Rolling Deployment, Blue/Green oder Canary erforderlich?
3. Welche Service-Level-Ziele gelten für Verfügbarkeit und Wiederherstellung?
4. Wie werden Secrets rotiert?
5. Wie werden Datenbankmigrationen und Rollbacks behandelt?
6. Welche Backup- und Restore-Tests werden wiederholt?
7. Wie werden Logs, Audit-Events und Correlation IDs exportiert?

### Sicherheit und Compliance

1. Dürfen MCP-Server externe Netzziele erreichen?
2. Welche erlaubten MCP-Server und Methoden gelten als Allowlist?
3. Welche technischen Accounts werden benötigt und wie werden deren Rechte begrenzt?
4. Müssen Skill-Pakete auf Viren, Prompt-Injection und Secrets geprüft werden?
5. Ist MCPHub Docker-in-Docker in erweiterter Variante für Produktion erlaubt?
6. Sind personenbezogene Daten oder firmensensitive Daten in MCP-Logs möglich?
7. Welche Aufbewahrungsdauer gilt für Logs und Skill-Artefakte?

### Erweiterungen

1. Ist der SkillHub-MCP-Adapter ein MVP-Baustein oder erst Phase zwei?
2. Welche Tools sollen der Adapter anbieten?
3. Soll der Adapter Benutzeridentität weiterreichen oder mit einem Service-Account arbeiten?
4. Welche weiteren AI-Ressourcen werden relevant: Prompt-Bibliotheken, Modelle,
   Agents, Knowledge Bases, Tools, Workflows oder Evaluations?

## Empfohlenes Entscheidungsformat

Für jede Antwort sollten mindestens festgehalten werden:

- Entscheidung
- Begründung
- verantwortliche Gruppe
- betroffener Release-/Broker-Stand
- Ablaufdatum für Review
- Verweis auf Test/Abnahme
