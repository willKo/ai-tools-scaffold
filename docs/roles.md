# Rollen- und Nutzerverwaltung

## Zielbild

Die Plattform unterscheidet drei Ebenen:

1. **Unternehmensidentität:** Benutzer wird vom Enterprise-IdP oder im ersten PoC von GitLab identifiziert.
2. **Gruppen und Rollen:** Gruppen werden auf fachliche Plattformrechte abgebildet.
3. **Ressourcenrechte:** Je Skill, Skill-Version und MCP-Server wird der konkrete Zugriff geprüft.

## Für den Start festgelegt

- MCP-Zugriff bevorzugt benutzerspezifische Tokens.
- Die PoC-Rollen sind Nutzer, Skill-Autor, Skill-Reviewer, Skill-Publisher und Plattform-Administrator.
- Technische Accounts erhalten keine persönlichen Berechtigungen.
- Authentifizierung bleibt bis zur Release-Prüfung offen.

Die Anwendung darf nicht allein auf einen OAuth-Proxy vertrauen. MCPHub und SkillHub
müssen Gruppen, Scopes oder Benutzeransprüche selbst prüfen.

## Benutzerrollen aus Nutzersicht

| Rolle | Kann sehen | Kann ausführen | Kann nicht |
|---|---|---|---|
| Standardnutzer | freigegebene Skills; freigegebene MCP-Server | Skills suchen/downloaden; MCP-Tools aufrufen | veröffentlichen; Server administrieren |
| Skill-Autor | eigene und freigegebene Skills | Entwürfe, Versionen und Metadaten verwalten | eigene Version freigeben oder Löschrechte ausüben |
| Skill-Reviewer | geprüfte und wartende Skills | Security-/Inhaltsprüfung; Freigabe oder Ablehnung | Plattform- oder Secret-Konfiguration |
| Skill-Publisher | veröffentlichte Skills | Statuswechsel, Freigabe-/Widerrufsverwaltung | MCP-Server oder Infrastruktur ändern |
| MCP-Benutzer | autorisierte MCP-Gruppen | Tools verwenden; eigenen Benutzertoken übertragen | MCP-Konfiguration oder andere Benutzer verwalten |
| MCP-Administrator | alle MCP-Konfigurationen | Server, Gruppen, Credentials und Regeln verwalten | Plattform-Secrets oder Datenbankzustände ändern |
| Security Reviewer | Scan- und Prüfergebnisse | Scansergebnisse bewerten; Veröffentlichung blockieren | Skill-Inhalte beliebig ändern oder veröffentlichen |
| Plattform-Administrator | Plattformbetrieb | Apps, Services, Releases, Secrets und Richtlinien verwalten | fachliche Freigabe ohne separate Rolle |
| Audit-Viewer | Audit-/Operative Ereignisse | Nachvollziehen und Exportieren | Daten oder Freigaben ändern |

## Empfohlene Gruppen

Für einen kleinen PoC werden drei Hauptgruppen empfohlen:

```text
ai-platform-admin
  - MCP- und Plattformadministration
  - kein automatisches Skill-Publish

skillhub-publisher
  - Skill-Review und Veröffentlichung
  - kein Plattform- oder Secret-Zugriff

ai-user
  - Skills finden und MCP-Tools verwenden
  - kein Schreibzugriff auf Registry oder Serverkonfiguration
```

Optional:

```text
skillhub-author
  - eigene Entwürfe und Versionen verwalten

skillhub-reviewer
  - Vier-Augen-Prüfung

mcp-admin
  - MCPHub-spezifische Administration

security-reviewer
  - Scannerergebnisse prüfen

audit-viewer
  - Leserechte auf operative Audit-Events
```

## Identitätsmapping

Die IdP-Gruppen sollten nicht direkt als lokale Admin-Accounts dupliziert werden.
Empfohlene Zuordnung:

| Identitätsanspruch | Plattformzuordnung |
|---|---|
| `sub` / Benutzer-ID | stabiler Benutzerkey |
| `email` | Anzeige und Einladung |
| `groups` | Plattformrollen |
| `tenant` / Organisation | Namespace oder Mandantengrenze |
| `roles` | keine alleinige, aber ergänzende Berechtigungsquelle |

Der feste Benutzer-ID-Anspruch bleibt maßgeblich. E-Mail-Adressen dürfen sich ändern
und sollen nicht als primärer Benutzerkey verwendet werden.

## PoC-Zugangsfluss

```text
Mitarbeiter
  -> Unternehmens-IdP / GitLab OIDC
  -> Gruppenansprüche
  -> MCPHub-/SkillHub-Rollenzuweisung
  -> Ressourcenfreigabe
  -> MCP-/Skill-Zugriff
```

## Technische Accounts

Technische Accounts sind auf konkrete Maschinenprozesse beschränkt:

- MCPHub darf nur registrierte Remote-MCP-Credentials verwenden.
- SkillHub Backend darf nur PostgreSQL, Redis und Object Storage erreichen.
- SkillHub Scanner darf nur notwendige Scanner-API-/LLM-Ziele erreichen.
- SkillHub Web benötigt keinen Datenbankzugriff.
- Optionaler MCP-Adapter erhält ein eigenes, minimales SkillHub-Service-Token.

Keine technische Identität erhält automatisch Benutzer-, Publishing- oder
Plattformadministrationsrechte.

## Freigabeprozess für Skills

```text
Autor lädt Skill hoch
  -> Scanner prüft Paket
  -> Reviewer prüft Ergebnis und Inhalt
  -> Publisher gibt Version frei
  -> freigegebene Version wird über Registry gefunden
  -> Agent erhält Download
```

Eine Scannergrün-Anzeige ersetzt keine fachliche oder Sicherheitsfreigabe.

## MCP-Berechtigungsfluss

```text
MCP-Benutzer
  -> MCPHub OAuth / Session
  -> MCPHub prüft Benutzer/Gruppen
  -> MCP-Server/Tool-Freigabe
  -> Remote-MCP-Aufruf
  -> Remote-Service prüft delegierten oder technischen Zugang
```

Benutzerspezifische Tokens sind gegenüber technischen Service-Accounts vorzuziehen.
