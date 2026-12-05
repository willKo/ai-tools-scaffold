# PoC-Abnahmekriterien

## Startfähigkeit

- [ ] MCPHub startet mit `mcphub-db`.
- [ ] SkillHub Backend startet mit PostgreSQL, Redis und Object Storage.
- [ ] SkillHub Web startet und erreicht das Backend.
- [ ] Scanner startet und ist nur intern erreichbar.

## Persistenz

- [ ] MCP-Server-Konfiguration überlebt Restart und Redeployment.
- [ ] Skill-Metadaten und Skill-Pakete überleben Restart und Redeployment.
- [ ] MCPHub Encryption Key bleibt über Redeployments gleich.
- [ ] Backup und Restore werden mit dokumentiertem Restore-Punkt getestet.

## Agent-Zugriff

- [ ] Agent ruft einen Remote-MCP-Server über MCPHub auf.
- [ ] Agent findet einen freigegebenen Skill.
- [ ] Agent kann einen freigegebenen Skill über den dokumentierten Downloadpfad beziehen.
- [ ] Ein Skill wird nicht implizit in jedem Agenten aktiviert.

## Authorization

- [ ] Zwei Benutzer erhalten unterschiedliche Rollen.
- [ ] Nicht autorisierte MCP-Aufrufe werden mit 401/403 abgelehnt.
- [ ] Nicht veröffentlichte Skills sind für Reader unsichtbar.
- [ ] Keine Access-, Refresh- oder Encryption-Tokens erscheinen in Logs oder GitLab-Artefakten.

## Delivery

- [ ] Merge Request erstellt eine eigene Review-App.
- [ ] Feature-Branch ohne MR bleibt ohne CF-Deployment.
- [ ] `dev` deployt automatisch.
- [ ] `main` deployt nur manuell.
- [ ] Gepinnte Images werden als Release-Artefakte verwendet.
- [ ] Jede Docker-App lauscht auf dem CF-Port und nicht nur auf einem Compose-Port.
- [ ] Backend→Scanner ist über interne Route und Network Policy erreichbar.
- [ ] Web→Backend ist über interne Route und Network Policy erreichbar.
- [ ] Alle Images stammen aus der freigegebenen internen Registry.
- [ ] Deployment gelingt ohne öffentlichen Internetzugriff.
- [ ] Externe GitHub-Synchronisation ist deaktiviert oder auf einen internen Mirror beschränkt.
- [ ] Scanner ohne externen LLM bleibt funktionsfähig oder zeigt einen klar dokumentierten Deaktivierungszustand.
