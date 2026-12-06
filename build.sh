#!/usr/bin/env bash
# Uso:
#   ./build.sh            -> compila dentro de um container Debian 13 (recomendado, funciona no Mint/Ubuntu)
#   ./build.sh --native   -> compila direto (só em Debian 13, com sudo)
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
mkdir -p out

if [[ "${1:-}" == "--native" ]]; then
  [[ $EUID -eq 0 ]] || { echo "Rode com: sudo ./build.sh --native"; exit 1; }
  export HOST_UID=${SUDO_UID:-0} HOST_GID=${SUDO_GID:-0}
  exec ./scripts/build-inner.sh
fi

command -v docker >/dev/null || { echo "Instale o docker: sudo apt install docker.io"; exit 1; }
D=docker
docker info >/dev/null 2>&1 || D="sudo docker"

$D build -t zefiro-builder .
$D run --rm --privileged \
  -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
  -v "$PWD":/work zefiro-builder bash /work/scripts/build-inner.sh
echo; ls -lh out/*.iso
