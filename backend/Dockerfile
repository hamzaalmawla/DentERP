# Backend image: the API, the dashboard, the Celery worker and Celery beat.
#   target "prod": runtime libraries and the code only, runs Gunicorn (staging and production).
#                  The last stage, so it is also what a build without --target gives.
#   target "test": the prod image plus the test libraries, to run the test suite in it
#   target "dev":  the build and test tools; docker-compose.yml mounts the source
#
# "builder" and "assets" hold the build tools (uv, gettext); prod copies only their results.

# The iPhone web app. Not here: a release gives its build with
#   docker build --target prod --build-context web-app=mobile/build/web backend
# so the API and the app that calls it are always one version (deploy/README.md).
FROM scratch AS web-app
# Any file: with nothing in this stage Docker reuses the app of the build before from its cache.
COPY pyproject.toml /no-web-app


# The same app, ready for nginx: Brotli copies and a file time that comes from the content.
FROM python:3.13-slim AS web-app-packed
RUN apt-get update \
    && apt-get install -y --no-install-recommends brotli \
    && rm -rf /var/lib/apt/lists/*
COPY pack_web_app.sh /pack_web_app.sh
COPY --from=web-app / /srv/web-app/
RUN sh /pack_web_app.sh /srv/web-app


FROM python:3.13-slim AS base

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH"

RUN useradd --create-home --uid 1000 app
WORKDIR /app


FROM base AS builder

ENV UV_PROJECT_ENVIRONMENT=/opt/venv \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy

# gettext: makemessages and compilemessages for the Arabic translations.
RUN apt-get update \
    && apt-get install -y --no-install-recommends gettext \
    && rm -rf /var/lib/apt/lists/*

COPY --from=ghcr.io/astral-sh/uv:0.11.32 /uv /usr/local/bin/uv

COPY pyproject.toml uv.lock ./
# Slow or flaky connections: wait longer per download and retry more. The cache mount keeps
# finished downloads, so a build that fails part-way resumes instead of starting over.
ENV UV_HTTP_TIMEOUT=300 \
    UV_HTTP_RETRIES=10
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-install-project --no-dev \
    && rm -f /opt/venv/.lock


FROM builder AS dev
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-install-project
USER app
EXPOSE 8000
CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]


# The code with the compiled translations and the collected static files. Both commands are the
# same under every settings file; the development one needs no secret at build time.
FROM builder AS assets
COPY . .
RUN DJANGO_SETTINGS_MODULE=config.settings.dev python manage.py compilemessages \
    && DJANGO_SETTINGS_MODULE=config.settings.dev python manage.py collectstatic --noinput


FROM base AS runtime
COPY --from=builder /opt/venv /opt/venv
# Owned by root: the running process can read the code but not change it.
COPY --from=assets /app /app
# Without this Django falls back to the development settings. The production settings refuse to
# start until every secret is given; staging sets config.settings.staging.
ENV DJANGO_SETTINGS_MODULE=config.settings.prod
USER app
EXPOSE 8000


FROM runtime AS test
USER root
COPY --from=builder /usr/local/bin/uv /usr/local/bin/uv
RUN --mount=type=cache,target=/root/.cache/uv \
    UV_PROJECT_ENVIRONMENT=/opt/venv UV_LINK_MODE=copy UV_HTTP_TIMEOUT=300 UV_HTTP_RETRIES=10 \
    uv sync --locked --no-install-project
ENV DJANGO_SETTINGS_MODULE=config.settings.test
USER app
# The code is read-only for this user, so pytest keeps no cache folder in it.
CMD ["pytest", "-p", "no:cacheprovider"]


FROM runtime AS prod
# Published for nginx by deploy/nginx/release.sh.
COPY --from=web-app-packed /srv/web-app/ /srv/web-app/
# The number of Gunicorn workers (processes); docker-compose.prod.yml sets it for each service.
ENV WEB_CONCURRENCY=3
CMD ["gunicorn", "config.wsgi:application", "--bind", "0.0.0.0:8000", "--access-logfile", "-"]
