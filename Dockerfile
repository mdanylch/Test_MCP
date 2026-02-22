# Minimal Python image; pin digest in production for supply-chain security.
FROM python:3.12-slim

# Run as non-root (DevOps/containers rule).
RUN groupadd --gid 1000 apprunner && \
    useradd --uid 1000 --gid apprunner --shell /bin/false --create-home apprunner

WORKDIR /app

# Install dependencies first for better layer caching.
COPY requirements.txt .
RUN pip install --no-cache-dir --disable-pip-version-check -r requirements.txt

# Application code.
COPY app.py .

# Drop to non-root user.
USER apprunner

# App Runner sets PORT; default 8080.
ENV PORT=8080
EXPOSE 8080

# Gunicorn: bind to 0.0.0.0, use PORT from environment (App Runner).
CMD ["sh", "-c", "gunicorn --bind 0.0.0.0:${PORT:-8080} --workers 1 --threads 2 app:app"]

# Healthcheck for container orchestration.
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=2 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health')" || exit 1
