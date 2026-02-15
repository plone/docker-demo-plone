# Demo Plone Single-Container Setup

This repo builds a single demo container that runs:

- Plone backend (`plone/plone-backend`)
- Volto frontend (`plone/plone-frontend`)

The image reuses official images and merges them for local demo/development use.

## Build

```bash
docker build -t demo-plone:codex-fixed .
```

## Start (foreground)

```bash
./start-demo.sh
```

What the script does:

- Starts backend on `http://localhost:8080`
- Starts frontend on `http://localhost:3000`
- Uses named volume `plone-data` for persistent backend data
- Runs in the foreground
- Uses `docker run --rm`, so interrupting (`Ctrl+C`) stops and removes the container automatically

`plone-data` is not removed on stop.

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
docker volume rm plone-data
```
