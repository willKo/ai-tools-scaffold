# Deployment-Modell

## Bestätigte Technologie

Die offiziellen Repositories legen die Laufzeitfestlegung fest:

- MCPHub: Node.js 22, TypeScript, pnpm, Docker-Start mit `node dist/index.js`, Standard-Port 3000.
- SkillHub Server: Java 21, Spring Boot 3, Maven, ausführbare JAR `app.jar`, Docker-Port 8080.
- SkillHub Web: Node 22 als Buildzeit, Nginx-Laufzeit, Docker-Port 80.
- SkillHub Scanner: Python 3.11, FastAPI/Uvicorn, Docker-Port 8000.

Quellen:

- [MCPHub Repository](https://github.com/samanhappy/mcphub)
- [MCPHub Dockerfile](https://github.com/samanhappy/mcphub/blob/main/Dockerfile)
- [SkillHub Repository](https://github.com/iflytek/skillhub)
- [SkillHub Release-Compose](https://github.com/iflytek/skillhub/blob/main/compose.release.yml)
- [SkillHub Server-Dockerfile](https://github.com/iflytek/skillhub/blob/main/server/Dockerfile)

## Cloud Foundry ist vom Paketformat unabhängig

Cloud Foundry kann Anwendungen über drei Hauptpfade bereitstellen:

| Pfad | Geeignet für | Voraussetzung |
|---|---|---|
| Docker-Image | Gepinnte MCPHub-/SkillHub-Releases, die nur als Container angeboten werden | CF-Docker-Hosting erlaubt und Image im Registry erreichbar |
| Cloud Foundry Buildpack | Quellcode oder unterstützte Laufzeitartefakte | Passendes Buildpack, Startkommando und `VCAP_SERVICES`/Bindings unterstützt |
| Executable/JAR-Artefakt | Java-Anwendung mit ausführbarer JAR oder Binärartefakt | Java-Buildpack oder Multi-Buildpack-Konfiguration und der Release-Artefakt verfügbar |

Nicht jeder Docker-Container hat ein direkt verfügbares JAR oder ausführbares Quellprojekt.
Bei MCPHub und SkillHub ist deshalb zuerst das gewählte Release zu prüfen.

## MCPHub: JAR ist kein Standard

MCPHub wird in der Anleitung als Docker-Anwendung beschrieben. Ob MCPHub zusätzlich als
JAR deploybar ist, wird durch das aktuelle Repository nicht bestätigt. Als Quellprojekt
kann MCPHub mit Node.js/pnpm gebaut werden. Ein Node.js-Buildpack kann daher geprüft,
aber nicht als Garant aufgeführt werden.

Der JAR-Pfad darf nur gewählt werden, wenn:

- ein offiziell erzeugter oder aus dem Release reproduzierbar erzeugbarer MCPHub-Artefakt existiert;
- Node-Laufzeit, `pnpm build`, `pnpm backend:build` und `node dist/index.js` dokumentiert sind;
- der Buildpack-Support des Releases bestätigt ist;
- PostgreSQL-Bindings über Umgebungsvariablen oder `VCAP_SERVICES` unterstützt werden.

Ohne diese Nachweise bleibt das gepinnte Docker-Image der sichere PoC-Startpunkt.

## SkillHub Backend: Java JAR möglich

Die PDF weist auf eine Spring-Boot-Konfiguration hin. Wenn das gewählte SkillHub-Release
eine ausführbare Spring-Boot-JAR bereitstellt, kann sie grundsätzlich mit dem
Java-Buildpack deployt werden:

```bash
cf push skillhub-backend \
  -p build/libs/skillhub-backend-<release>.jar \
  -b java_buildpack
```

Die `-p`-, `-b`- und Startparameter müssen erst anhand des tatsächlichen Release-Artefakts
gesetzt werden. Das Konstrukt ist nur gültig, wenn das JAR keinen eingebetteten
Docker-/Betriebsprozess voraussetzt.

SkillHub Web und Scanner werden separat geprüft:

- das Web-Artefakt kann ein statischer Build oder ein Node-/Docker-Artefakt sein;
- der Scanner ist nur mit einem bestätigten ausführbaren Artefakt oder einem gepinnten Docker-Image anzubieten.

## Buildpack-Beispiele

Java-JAR:

```bash
cf push skillhub-backend \
  -p skillhub-backend-<release>.jar \
  -b java_buildpack
```

Quellcode mit dem passenden Buildpack:

```bash
cf push mcphub -p ./mcphub-release -b nodejs_buildpack
```

Das Node-Buildpack-Beispiel ist nur gültig, wenn MCPHub tatsächlich als Node-Quellrelease
vorliegt und ein geeigneter Paket-/Startmanifest vorhanden ist.

Docker-Image:

```bash
cf push mcphub \
  --docker-image registry.example/mcphub:<pinned-release>

cf push skillhub-backend \
  --docker-image registry.example/skillhub-backend:<pinned-release>
```

Docker ist der bevorzugte Startpunkt für den PoC, wenn offizielle gepinnte Images ohne
zusätzliche Quellbauprozesse verfügbar sind. Es wird kein Git-Dockerfile benötigt.

Für CF muss jedes Docker-Image auf dem von der Plattform bereitgestellten `PORT`
lauschen. Vor dem ersten Push müssen MCPHub, SkillHub Backend, Web und Scanner einzeln
mit dem CF-Portverhalten geprüft werden. Ein Compose-Port oder Docker-`EXPOSE` allein
ist kein Nachweis dafür, dass die Anwendung den CF-Port verwendet.

Aktuelle CF-Dockerruntime-Prüfung:

- MCPHub liest `PORT` und kann zusätzlich `MCPHUB_HOST=0.0.0.0` erhalten.
- Spring-Boot-SkillHub muss mit dem CF-`PORT` beziehungsweise mit `SERVER_PORT`
  des Release-Starts kompatibel sein.
- SkillHub Web ist als Nginx auf Port 80 gedacht und benötigt eine bewusste
  CF-Port-/Runtime-Konfiguration.
- SkillHub Scanner läuft im offiziellen Dockerfile auf Port 8000 und benötigt eine
  bestätigte CF-Portzuordnung oder einen kleinen Start-Wrapper.

Für einen lokalen LLM wird ein eigener interner Service angenommen, zum Beispiel
`http://llm.apps.internal:<port>`. Der Pfad `localhost` darf nicht als CF-Service-
Hostname verwendet werden. Die OpenAI- oder Scanner-spezifische API-Kompatibilität
ist vor dem Deployment zu bestätigen.

Der Pin erfolgt bei JARs über Release-Version plus reproduzierbaren Build und bei Docker
über einen unveränderlichen Tag oder Digest. Das deployte App-Artefakt muss auf den von
Cloud Foundry bereitgestellten Port lauschen.

## Nicht aus dem Scaffold schließen

Vor dem ersten echten Deployment muss für jedes Image einzeln geprüft werden:

- Image-Architektur und verfügbarer Digest
- erwarteter CF-`PORT`
- persistentes Datenverzeichnis oder externes Object Storage
- notwendige Umgebungsvariablen
- Docker-in-Docker- oder privilegierter Containerbetrieb
- Healthcheck-Endpunkt
- Unterstützung von `VCAP_SERVICES` beziehungsweise Übersetzungsbedarf

## Optionaler Wrapper

Ein eigener Dockerfile wird nur dann gebaut, wenn mindestens eine dieser Änderungen
nötig ist:

- `VCAP_SERVICES` muss vor dem Start in Release-spezifische Variablen übersetzt werden.
- Das Upstream-Entrypoint startet einen falschen Prozess oder keine erwartete Shell.
- Die Applikation benötigt einen kleinen Vorbereitungsprozess.

Der Wrapper darf das Upstream-Image referenzieren und nur seine ursprüngliche
Startkonfiguration ersetzen:

```text
FROM <gepinnter-upstream-image>
COPY entrypoint.sh /opt/enterprise-ai/entrypoint.sh
ENTRYPOINT ["/opt/enterprise-ai/entrypoint.sh"]
```

Der Wrapper darf Startbefehle nicht von Annahmen ableiten. Nach Auswahl des Releases
muss das originale Entrypoint/Command dokumentiert und aufrufbar sein.

## Nicht als Dockerfile erforderlich

MCPHub oder SkillHub werden nicht aus lokalen Quellverzeichnissen kompiliert, wenn
offizielle Release-Images verfügbar sind. Cloud Foundry Buildpacks sind ebenfalls
nicht der Standardansatz, solange kein Quellrepository oder ausführbares Release-Artefakt
für die gewählte Anwendung vorhanden ist.
