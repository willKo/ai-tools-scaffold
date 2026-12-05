# Security und OAuth

## Benutzerzugriff

Im ersten Schritt wird GitLab OIDC für Webzugriff evaluiert.
Vor Produktion ist ein Enterprise-IdP wie Keycloak zu validieren.

Für MCP-Clients gelten getrennte Anforderungen:

- MCP OAuth Discovery und PKCE müssen funktionieren.
- Audience, Scopes und HTTP 401/403 Verhalten sind zu testen.
- Benutzeridentität darf bei Toolaufrufen nicht verloren gehen.
- Technische Accounts erhalten nur minimal notwendige Rechte.

## Rollen

Minimal anzulegen:

- `platform_admin`
- `skill_publisher`
- `skill_reader`
- `mcp_admin`
- `mcp_user`
- `security_reviewer`

Zwei Benutzer mit unterschiedlichen Rollen müssen in jedem Abnahmetest gleiche Ressourcen nicht über Rollen hinweg erhalten.

## SkillHub MCP-Adapter

Der Adapter ist optional. Wenn gebaut:

- Start mit ausschließlichen Read-only-Tools:
  - `search_skills`
  - `get_skill`
  - `list_skill_versions`
- SkillHub bleibt führend für Versionen und Freigabezustand.
- Adapter-Berechtigungen werden mit dem Benutzerkontext oder einem sicher begrenzten Service-Token geprüft.
- Keine vollständige Kopie interner Skill-Inhalte in MCPHub.
