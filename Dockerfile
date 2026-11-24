# build time
FROM python:3.16.0a2-slim-trixie@sha256:7bee4fbf8ee96e444034d88e5640245c25a1a9a664388c08cf0edd119789210a AS buildtime
WORKDIR /build

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# create isolated environment
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# install libraries
COPY ./requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# runtime
FROM python:3.16.0a2-slim-trixie@sha256:7bee4fbf8ee96e444034d88e5640245c25a1a9a664388c08cf0edd119789210a AS runtime
WORKDIR /app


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

RUN chown -R 0:10001 /app /opt/venv && \
    chmod -R 750 /app /opt/venv

USER 10001:10001

EXPOSE 5000

HEALTHCHECK --interval=10s --timeout=5s --start-period=10s --retries=3 \
  CMD ["python3", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/', timeout=3)"]

ENTRYPOINT ["python3", "uptime-checker.py"]