#!/usr/bin/env bash

set -euo pipefail

image_prefix=${1:-shoes-vless-nontls}
shoes_version=${SHOES_VERSION:-v0.2.7}

docker build \
  --build-arg SHOES_VERSION="${shoes_version}" \
  --build-arg CONFIG_TYPE=ws \
  -t "${image_prefix}:ws" \
  .
