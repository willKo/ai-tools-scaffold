# Mitwirken

## Änderungen

- Projektkommunikation auf Deutsch.
- Technische Namen, Code und Variablen können englisch bleiben.
- Keine echten Domains, Secrets, Datenbank-Credentials oder internen URLs einbauen.
- Neue Release-Annahmen mit offizieller Dokumentation oder Commit/Digest belegen.
- Dieses Repository ist ein öffentliches Scaffolding; produktive Werte gehören ins GitLab-Projekt.

## Vor dem Commit

```bash
bash -n scripts/cf-provision.sh scripts/cf-deploy.sh
git diff --check
```
