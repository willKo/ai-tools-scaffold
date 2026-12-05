# Struktur- und Zusammenspiellreview

## Review-Ziel

Dieses Dokument bewertet den scaffoldierten PoC und trennt
**bereitstellbaren Plan** von **noch zu bestätigender Release-Integration**.

## Strukturbewertung

### Stärken

- MCPHub und SkillHub werden als getrennte Komponenten und Apps dargestellt.
- SkillHub zerlegt Backend, Web und Scanner statt eines undurchsichtigen Monolithen.
- PostgreSQL wird für MCPHub und SkillHub getrennt vorgesehen.
- Skill-Dateien werden nicht als Container-Dateisystem-Persistenz geführt.
- GitLab CI ist für MR, `dev` und `main` vorbereitet.
- Public GitHub-Projekt enthält keine produktiven Parameter.
- arc42-orientierter Leitfaden ergänzt technische Dateien.
- Cloud-Foundry-Variablen werden über Umgebungswerte und nicht durch feste Secrets verteilt.

### Schwachstellen

1. Release-Digests und Registrynamen sind Platzhalter.
2. Broker-Felder aus `VCAP_SERVICES` sind nicht implementiert.
3. CF-Ports der Upstream-Images müssen noch bestätigt werden.
4. OIDC ist in MCPHub und SkillHub noch nicht praktisch validiert.
5. Review-Apps benötigen sauberes Cleanup.
6. Backup und Restore sind nicht automatisiert.
7. Main-Deployment muss vor Produktion um echte Genehmigungs- und Security-Regeln ergänzt werden.
8. Der CF-Port der offiziellen Docker-Images ist release- und Startmodusabhängig.
9. `VCAP_SERVICES` wird noch nicht in produktive MCPHub-/SkillHub-Variablen übersetzt.
10. Redis ist optional geplant, aber der gewählte Release-Start kann Redis als Pflichtabhängigkeit lesen.
11. Öffentlich gespannte Upstream-Images ersetzen keine kontrollierte interne Registry.
12. Externe GitHub-, LLM- und IdP-Funktionen müssen für den air-gapped Betrieb separat freigegeben sein.

## Zusammenspiel

```text
Mitarbeiter / IDE
  |
  +--> MCPHub öffentliche Route
  |      |
  |      +--> MCPHub PostgreSQL
  |      +--> Remote-MCP-Server
  |
  +--> SkillHub Web öffentliche Route
         |
         +--> interne Route -> SkillHub Backend
                                |
                                +--> PostgreSQL
                                +--> Redis
                                +--> Object Storage
                                +--> interne Route -> Scanner
```

## Datenfluss

### MCP-Aufruf

1. Nutzer meldet sich beim MCPHub an.
2. MCPHub prüft Identität und Berechtigung.
3. MCPHub wählt den Remote-MCP-Server und dessen Tool.
4. Der Aufruf erfolgt mit benutzerspezifischem oder technisch begrenztem Credential.
5. MCPHub protokolliert Server, Tool und Korrelation; keine Tokens in Logs.

### Skill-Veröffentlichung

1. Autor lädt eine Skill-Version hoch.
2. Backend speichert Metadaten in PostgreSQL.
3. Skill-Paket wird in Object Storage gespeichert.
4. Scanner prüft das Paket.
5. Reviewer/Publisher gibt die Version frei.
6. Download wird über Backend/Web angeboten.

### Skill-Installation

1. Nutzer sucht einen freigegebenen Skill.
2. Backend prüft Sichtbarkeit und Berechtigung.
3. Backend bereitet einen Download vor.
4. Der Agent erhält das Paket.
5. Der Agent entscheidet bzw. der Nutzer bestätigt die lokale Aktivierung.

## Deployment-Reihenfolge

```text
1. CF-API, Org und Ziel-Space wählen
2. PostgreSQL, Redis und Object Storage provisionieren
3. SkillHub Scanner starten
4. SkillHub Backend starten und Services binden
5. SkillHub Web starten
6. MCPHub starten und PostgreSQL binden
7. interne Network Policies setzen
8. Healthchecks und Smoke-Tests ausführen
```

Die interne Scanner-/Backend-Verbindung wird erst freigegeben, wenn beide Apps
existieren. Der Bootstrap sollte deshalb Apps im Skript, nicht nur über das Manifest,
in dieser Reihenfolge erstellen.

## Netzwerkkorrekturpunkte

- MCPHub benötigt nur genehmigten Egress zu registrierten Remote-MCP-Servern.
- SkillHub Web darf nur mit Backend kommunizieren.
- SkillHub Backend darf nur mit PostgreSQL, Redis, Storage, Scanner und genehmigten externen Diensten kommunizieren.
- SkillHub Scanner sollte weder öffentlich geroutet noch unbegrenzt mit externem Internet verbunden sein.
- PostgreSQL, Redis und Object Storage werden über Bindings beziehungsweise Broker erreicht.
- Internal Routes müssen als `apps.internal` verwendet werden.

## Sicherheitskritische Schnittstellen

| Schnittstelle | Mindestkontrolle |
|---|---|
| Nutzer→MCPHub | OIDC/OAuth, MFA am IdP, Scope-/Gruppenprüfung |
| Nutzer→SkillHub | OIDC/OAuth, Rollen, Freigabestatus |
| Backend→Scanner | interne C2C Policy, kein öffentlicher Scannerport |
| Web→Backend | interne C2C Policy, SSL/TLS am öffentlichen Ingress |
| Backend→PostgreSQL | separate Credentials, TLS nach Broker |
| Backend→Redis | Passwort/TLS, kein öffentlicher Route |
| Backend→Storage | Bucket-/Key-Isolation, least privilege |
| MCPHub→Remote-MCP | Allowlist, Benutzertoken oder begrenzter Service-Account |

## Fehlende Produktentscheidungen

Vor dem Deployment sind offen:

- `MCPHub` DB-Modus und Environment-Variablen
- `SkillHub` VCAP-/Broker-Mapping
- `SkillHub` OAuth-/Device-Flow-Konfiguration
- reale Registry-/Release-Digests
- CF-Internal-Routen und Network Policies
- Object-Storage-Credential-Feldnamen
- Rollenmapping und tatsächliche Upstream-Rollen
- Remote-MCP-Allowlist
- Backup, Restore und Upgrade

## Empfohlenes nächstes Vorgehen

1. CF-Tenant- und Marketplace-Fakten bestätigen.
2. MCPHub in einer isolierten Dev-App deployen.
3. MCPHub PostgreSQL und Persistenz testen.
4. SkillHub Container einzeln mit CF-Porten testen.
5. Managed PostgreSQL, Redis und Storage anbinden.
6. Scanner und Backend intern verbinden.
7. GitLab OIDC in einer isolierten Testgruppe prüfen.
8. Vier Benutzerrollen testen.
9. Skill-Download und Scannerfreigabe testen.
10. MCP-Aufruf und nicht autorisierten Aufruf testen.
