# Demo Plone Single-Container Setup

This repo builds a single demo container that runs:

- Plone backend (`plone/plone-backend`)
- Volto frontend (`plone/plone-frontend`)

The image reuses official images and merges them for local demo/development use.

## Build

```bash
docker build -t demo-plone:latest .
```

`volto-demo` includes `@kitconcept/volto-light-theme` by default.

Build with additional Volto addons from npm (example):

```bash
docker build \
  --build-arg VOLTO_EXTRA_ADDONS='@kitconcept/volto-button-block' \
  -t demo-plone:latest .
```

The local monorepo frontend addon lives at `frontend/addons/volto-demo` and is
always installed into the frontend image.

## Make shortcuts

```bash
make rebuild
```

`make rebuild` stops/removes the `demo-plone` container, removes the local
`demo-plone:latest` image, then rebuilds it.

```bash
make start
```

`make start` runs the container in the foreground via `start-demo.sh`.

## Start (foreground)

```bash
./start-demo.sh
```

What the script does:

- Starts backend on `http://localhost:8080`
- Starts frontend on `http://localhost:3000`
- Uses named volume `demo-plone-data` for persistent backend data
- Runs in the foreground
- Uses `docker run --rm`, so interrupting (`Ctrl+C`) stops and removes the container automatically

`demo-plone-data` is not removed on stop.

## Stop

- If running in the terminal: press `Ctrl+C`
- If started elsewhere:

```bash
docker stop demo-plone
```

## Useful overrides

```bash
SITE_ID=Demo ./start-demo.sh
```

```bash
CREATE_SITE=0 ./start-demo.sh
```

```bash
BACKEND_PORT=18080 FRONTEND_PORT=13000 ./start-demo.sh
```

## Remove persisted data (optional)

```bash
docker volume rm demo-plone-data
```
