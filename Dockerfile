# build time
FROM python:3.15.2-slim-bookworm@sha256:46837ed3105db0029b6d656816185c6258e3b39690532fb782428e0a5fd76182 AS buildtime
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
FROM python:3.15.2-slim-bookworm@sha256:46837ed3105db0029b6d656816185c6258e3b39690532fb782428e0a5fd76182 AS runtime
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