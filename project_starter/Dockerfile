# syntax=docker/dockerfile:1.7

# Frozen by the semester version manifest. Students may override this build
# argument only with another instructor-approved digest.
ARG PYTHON_IMAGE=python:3.12-slim@sha256:44ff437bba879d4941b710a369a8f19266aea34b29002807f0c487fabc9eec9b

FROM ${PYTHON_IMAGE} AS builder
ENV PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    PYTHONDONTWRITEBYTECODE=1
WORKDIR /build
COPY requirements.txt ./

# STUDENT-TASK(TD02): install the hash-locked dependencies into an artifact
# that can be copied into a minimal runtime stage. Do not copy application
# source before this dependency step.

# STUDENT-TASK(TD02): add a separate runtime stage that:
# - consumes the same locked PYTHON_IMAGE argument;
# - accepts APP_VERSION, GIT_SHA and SOURCE_URL build arguments;
# - records OCI version, source and full Git revision labels;
# - copies only the dependency artifact and required application files;
# - creates and selects UID/GID 10001;
# - exposes port 8000 and documents SIGTERM behavior;
# - starts Gunicorn as the exec-form PID 1 command;
# - implements a bounded liveness health check.

# This builder-only scaffold is intentionally not a runnable submission.
RUN python -m venv /opt/venv \
 && /opt/venv/bin/pip install --no-cache-dir --require-hashes --no-deps -r requirements.txt

# ---------- Stage 2 : runtime ----------
FROM ${PYTHON_IMAGE} AS runtime


# TD06 release gate: install the fixed Debian packages named by the scan. The pinned base is kept;
# exact versions make the build fail visibly if a fix is not available.
RUN apt-get update \
 && apt-get install -y --no-install-recommends --only-upgrade \
      apt=3.0.4 libapt-pkg7.0=3.0.4 libpcre2-8-0=10.46-1~deb13u3 \
      libssl3t64=3.5.7-1~deb13u3 openssl=3.5.7-1~deb13u3 openssl-provider-legacy=3.5.7-1~deb13u3 \
      libzstd1=1.5.7+dfsg-1+deb13u1 zlib1g=1:1.3.dfsg+really1.3.1-1+deb13u1 \
 && rm -rf /var/lib/apt/lists/*

ARG APP_VERSION
ARG GIT_SHA
ARG SOURCE_URL

ENV APP_VERSION=${APP_VERSION} GIT_SHA=${GIT_SHA}

LABEL org.opencontainers.image.version="${APP_VERSION}" \
      org.opencontainers.image.source="${SOURCE_URL}" \
      org.opencontainers.image.revision="${GIT_SHA}"

ENV PATH="/opt/venv/bin:${PATH}" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

# UID/GID 10001 (image Debian/slim ; sur Alpine : addgroup -g 10001 app && adduser -S -u 10001 -G app app)
RUN groupadd --gid 10001 app \
 && useradd --uid 10001 --gid 10001 --no-create-home --shell /usr/sbin/nologin app

WORKDIR /app

# Uniquement l'artefact de dépendances + les fichiers de l'API
COPY --from=builder /opt/venv /opt/venv
COPY --chown=10001:10001 wsgi.py ./
COPY --chown=10001:10001 app/ ./app/
# + les autres fichiers fournis de l'API (ex. COPY --chown=10001:10001 app/ ./app/)

USER 10001:10001

EXPOSE 8000

# Gunicorn gère SIGTERM : arrêt gracieux (fin des requêtes en cours puis sortie).
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD ["python", "-c", "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/healthz', timeout=2).status == 200 else 1)"]

# Exec form : Gunicorn est le PID 1 et reçoit directement les signaux
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "--graceful-timeout", "20", "--timeout", "30", "wsgi:application"]
# CI trigger: verify pinned apt upgrades against the gate
