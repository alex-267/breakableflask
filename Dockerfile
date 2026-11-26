# --- Étape 1 : Builder ---
FROM python:3.12-alpine AS builder

WORKDIR /build

RUN apk add --no-cache \
    gcc \
    musl-dev \
    libxml2-dev \
    libxslt-dev

COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# --- Étape 2 : Runtime minimal ---
FROM python:3.12-alpine

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN apk upgrade --no-cache && apk add --no-cache \
    libxml2 \
    libxslt

RUN adduser -D appuser

WORKDIR /app

COPY --from=builder /install /usr/local
COPY --chown=appuser:appuser . /app

USER appuser

EXPOSE 4000

CMD ["python", "main.py"]
