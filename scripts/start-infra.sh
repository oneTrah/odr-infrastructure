#!/usr/bin/env bash
# Start only infrastructure services (DB, cache, gateway)
# Use this when developing services locally outside Docker.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR/.."

if [ ! -f .env ]; then
    echo "No .env file found. Copying from .env.example..."
    cp .env.example .env
    echo "Please edit .env with your values and re-run."
    exit 1
fi

echo "Starting PostgreSQL, Redis, and Nginx..."
docker compose up -d postgres redis nginx

echo ""
echo "Infrastructure is up:"
echo "  PostgreSQL : localhost:${POSTGRES_PORT:-5432}"
echo "  Redis      : localhost:${REDIS_PORT:-6379}"
echo "  Gateway    : localhost:${GATEWAY_PORT:-80}"
echo ""
echo "Run services locally or use 'docker compose up' to start everything."
