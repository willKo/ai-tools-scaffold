# Security

Dieses Repository enthält keine echten Deployment-Geheimnisse. Diese Werte gehören in
geschützte GitLab-CI-Variablen, einen Secret Store oder einen Cloud Foundry
User-provided Service:

- Cloud Foundry Credentials
- Container-Registry-Credentials
- MCPHub Encryption Key
- PostgreSQL-, Redis- und Storage-Credentials
- OAuth-/OIDC-Client-Secrets
- SkillHub Download-/Admin-Secrets

Sicherheitsmeldungen dürfen keine Secrets, Produktivlogs oder Benutzerdaten enthalten.
