FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

# Minimal native libraries for psycopg and Pillow + curl for healthcheck
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq5 \
    libjpeg62-turbo \
    zlib1g \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Install CPU-only PyTorch wheels to stay lean on GCP e2-medium (2 vCPU, 4 GB RAM)
RUN pip install --index-url https://download.pytorch.org/whl/cpu \
    torch==2.6.0 \
    torchvision==0.21.0

COPY requirements.txt .
RUN pip install -r requirements.txt

COPY app ./app
COPY db ./db

# Run as non-root user
RUN useradd -m -u 1000 appuser && chown -R appuser:appuser /app
USER appuser

EXPOSE 8000

# Single worker ensures EfficientNet-B1 weights load once within 4 GB RAM
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "1", "--proxy-headers", "--forwarded-allow-ips=*"]
