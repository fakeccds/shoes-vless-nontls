#!/bin/sh
set -eu

default_config="/etc/shoes/config.yaml"
rendered_config="/tmp/shoes-config.yaml"
listen_port="${PORT:-8843}"

case "${listen_port}" in
  ""|*[!0-9]*)
    echo "PORT must be a numeric TCP port, got: ${listen_port}" >&2
    exit 1
    ;;
esac

render_config() {
  source_config="${1:-${default_config}}"
  sed -E "s/address: \"0\\.0\\.0\\.0:[0-9]+\"/address: \"0.0.0.0:${listen_port}\"/" \
    "${source_config}" > "${rendered_config}"
}

if [ "$#" -eq 0 ]; then
  render_config "${default_config}"
  exec /usr/local/bin/shoes "${rendered_config}"
fi

if [ "$1" = "-d" ]; then
  if [ "$#" -lt 2 ]; then
    exec /usr/local/bin/shoes "$@"
  fi

  config_path="$2"
  shift 2
  render_config "${config_path}"
  exec /usr/local/bin/shoes -d "${rendered_config}" "$@"
fi

case "$1" in
  *.yaml|*.yml|/*/config.yaml)
    config_path="$1"
    shift
    render_config "${config_path}"
    exec /usr/local/bin/shoes "${rendered_config}" "$@"
    ;;
esac

exec /usr/local/bin/shoes "$@"
