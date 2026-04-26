# shoes VLESS without TLS

This repository builds a small Docker image that runs the upstream `shoes`
release binary with a bundled no-TLS VLESS-over-WebSocket config.

It does not build Xray and it does not compile shoes from source. The Dockerfile
downloads the prebuilt `cfal/shoes` GitHub Release binary and copies in the
selected config.

## Supported

- VLESS over WebSocket, no TLS
- Listen address: `0.0.0.0:8843`
- WebSocket path: `/vless`
- UUID: `885e8229-14bd-4e53-985c-33f96015ca43`

`shoes` does not currently implement Xray's gRPC transport, so gRPC+VLESS is not
included here.

## Build

```bash
docker build \
  --build-arg SHOES_VERSION=v0.2.7 \
  --build-arg CONFIG_TYPE=ws \
  -t shoes-vless-nontls:ws \
  .
```

## Run

```bash
docker run -d --name shoes-vless-ws -p 8843:8843 shoes-vless-nontls:ws
```

## Client

```text
vless://885e8229-14bd-4e53-985c-33f96015ca43@example.com:8843?encryption=none&security=none&type=ws&path=%2Fvless#shoes-vless-ws-none
```

## CI

Pushing to `main` builds and tests the image in GitHub Actions, then publishes:

```text
ghcr.io/<owner>/<repo>:ws
```

The test step runs:

```bash
shoes -d /etc/shoes/config.yaml
```
