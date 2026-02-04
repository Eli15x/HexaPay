#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMPOSE_FILE="${ROOT_DIR}/docker-compose.yml"
INIT_SQL="${ROOT_DIR}/dev/init.sql"

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker nao encontrado. Instale o Docker antes de continuar."
  exit 1
fi

docker compose -f "${COMPOSE_FILE}" up -d postgres

echo "Aguardando Postgres ficar pronto..."
for _ in {1..30}; do
  if docker exec hexapay-postgres pg_isready -U hexapay -d hexapay >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

if ! docker exec hexapay-postgres pg_isready -U hexapay -d hexapay >/dev/null 2>&1; then
  echo "Postgres nao respondeu a tempo."
  exit 1
fi

echo "Aplicando schema..."
docker exec -i hexapay-postgres psql -U hexapay -d hexapay < "${INIT_SQL}"

echo "Pronto. Banco inicializado."
