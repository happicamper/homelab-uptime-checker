# build time
FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0 AS buildtime
WORKDIR /build

# hadolint ignore=DL3008
# Use current Debian package versions to pick up security updates.
RUN apt-get update && \
    apt-get install -y --no-install-recommends python3 python3-venv && \
    rm -rf /var/lib/apt/lists/*

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# create isolated environment
RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# install libraries
COPY ./requirements.txt .
RUN python -m pip install --no-cache-dir --upgrade pip setuptools && \
    python -m pip install --no-cache-dir -r requirements.txt && \
    python -m pip uninstall -y pip setuptools

# runtime
FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0 AS runtime
WORKDIR /app

# hadolint ignore=DL3008
# Use current Debian package versions to pick up security updates.
RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends python3 && \
    rm -rf /var/lib/apt/lists/*

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH" \
    REDIS_HOST=localhost \
    REDIS_PORT=6379 \
    HOST_IP=127.0.0.1\
    HOST_PORT=5000

# COPY app
COPY ./app ./

RUN groupadd --system --gid 10001 uptime && \
    useradd --system --uid 10001 --gid 10001 --no-create-home --shell /usr/sbin/nologin uptime

COPY --from=buildtime /opt/venv /opt/venv

RUN chown -R 0:10001 /app && \
    chmod -R 750 /app

USER 10001:10001

EXPOSE 5000

HEALTHCHECK --interval=10s --timeout=5s --start-period=10s --retries=3 \
  CMD ["python3", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/', timeout=3)"]

ENTRYPOINT ["python3", "uptime-checker.py"]