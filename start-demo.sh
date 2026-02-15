#!/usr/bin/env bash
set -euo pipefail

IMAGE="${IMAGE:-demo-plone:codex-fixed}"
CONTAINER_NAME="${CONTAINER_NAME:-demo-plone}"
DATA_VOLUME="${DATA_VOLUME:-plone-data}"
BACKEND_PORT="${BACKEND_PORT:-8080}"
FRONTEND_PORT="${FRONTEND_PORT:-3000}"
SITE_ID="${SITE_ID:-Plone}"
SITE_TYPE="${SITE_TYPE:-volto}"
CREATE_SITE="${CREATE_SITE:-1}"
CORS_ENABLED="${CORS_ENABLED:-1}"
CORS_ALLOW_ORIGIN="${CORS_ALLOW_ORIGIN:-http://localhost:${FRONTEND_PORT},http://127.0.0.1:${FRONTEND_PORT}}"

if ! command -v docker >/dev/null 2>&1; then
  echo "docker is required but not found in PATH" >&2
  exit 1
fi

if docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
  echo "Container '$CONTAINER_NAME' already exists." >&2
  echo "Remove it first (docker rm -f $CONTAINER_NAME) or set CONTAINER_NAME." >&2
  exit 1
fi

docker_args=(
  run
  --rm
  --name "$CONTAINER_NAME"
  -p "${BACKEND_PORT}:8080"
  -p "${FRONTEND_PORT}:3000"
  -v "${DATA_VOLUME}:/data"
)

if [[ "$CREATE_SITE" == "1" ]]; then
  docker_args+=(
    -e "SITE=${SITE_ID}"
    -e "TYPE=${SITE_TYPE}"
  )
fi

if [[ "$SITE_ID" != "Plone" ]]; then
  docker_args+=(-e "RAZZLE_API_PATH=http://localhost:${BACKEND_PORT}/${SITE_ID}")
fi

if [[ "$CORS_ENABLED" == "1" ]]; then
  docker_args+=(-e "CORS_ALLOW_ORIGIN=${CORS_ALLOW_ORIGIN}")
fi

docker_args+=("$IMAGE")

echo "Starting ${IMAGE} as container '${CONTAINER_NAME}'..."
exec docker "${docker_args[@]}"
