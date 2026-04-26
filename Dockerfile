# syntax=docker/dockerfile:1

ARG SHOES_VERSION=v0.2.7
ARG CONFIG_TYPE=ws

FROM alpine:3.20 AS downloader

ARG TARGETARCH=amd64
ARG SHOES_VERSION

RUN apk add --no-cache ca-certificates curl tar

RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64) target="x86_64-unknown-linux-musl" ;; \
      arm64) target="aarch64-unknown-linux-musl" ;; \
      *) echo "unsupported TARGETARCH=${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    url="https://github.com/cfal/shoes/releases/download/${SHOES_VERSION}/shoes-${target}.tar.gz"; \
    curl -fsSL "${url}" -o /tmp/shoes.tar.gz; \
    tar -xzf /tmp/shoes.tar.gz -C /tmp; \
    install -m 0755 /tmp/shoes /usr/local/bin/shoes

FROM alpine:3.20

ARG CONFIG_TYPE

RUN apk add --no-cache ca-certificates

COPY --from=downloader /usr/local/bin/shoes /usr/local/bin/shoes
COPY config-${CONFIG_TYPE}.yaml /etc/shoes/config.yaml
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod 0755 /usr/local/bin/docker-entrypoint.sh

EXPOSE 8843

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["/etc/shoes/config.yaml"]
