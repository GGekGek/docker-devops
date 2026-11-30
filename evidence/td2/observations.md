# TD02 - Observations

## Source & build
- Commit built (SHA complete) : <build_sha>
- Deposit : https://github.com/GGekGek/docker-devops
- Local image : delivery-api:<build_sha> (APP_VERSION=0.2.0)

## Cache (build-first.txt vs build-second.txt)
- First build : <étapes exécutées, nombre de CACHED>
- Second build : <étapes en CACHED> ; explication : même contexte, mêmes build args, mêmes couches.

## Inspection de l'image
- User : 10001:10001
- Labels OCI : version, source, revision = <build_sha>
- Healthcheck : <interval / timeout / start-period / retries>
- Port exposé : 8000/tcp ; Cmd : gunicorn ... wsgi:application (exec form)

## Test local (127.0.0.1:8080 -> 8000, sans PostgreSQL)
- /healthz : <code> ; /version : <code>, SHA = <version_sha> ; /readyz : <code> (non prêt attendu)
- Conteneur : uid/gid 10001, état healthy

## Registre GHCR
- Référence observée : <ghcr.io/...@sha256:...>
- /version lancé par digest : SHA = <digest_sha>
- Comparaison : build = label = /version = digest-run : <oui / non>

## Portes BLOCKED
- <aucune> ou <porte concernée + erreur masquée, sans token>

## Nettoyage
- Container td02-api deleted (filter label course.td=TD02) ; local images and evidences kept.