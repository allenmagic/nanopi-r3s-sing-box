#!/bin/sh
# 本地构建精简版 sing-box（arm64）
#
# 用法：
#   ./build.sh [version] [tags] [output]
#
# 例：
#   ./build.sh
#   ./build.sh 1.14.4
#   ./build.sh 1.14.4 "with_quic,with_wireguard,with_cloudflared"
set -eu

REPO_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
VERSION="${1:-1.14.9}"
TAGS="${2:-with_gvisor,with_quic,with_wireguard,with_tailscale,with_cloudflared,with_utls}"
OUT="${3:-${REPO_ROOT}/sing-box-router-linux-arm64}"
SRC="${BUILD_DIR:-${REPO_ROOT}/build/sing-box}"

if [ ! -d "${SRC}/.git" ]; then
    mkdir -p "$(dirname "${SRC}")"
    git clone --depth=1 --branch "v${VERSION}" \
        https://github.com/SagerNet/sing-box.git "${SRC}"
fi

(
    cd "${SRC}"
    CGO_ENABLED=0 GOOS=linux GOARCH=arm64 \
        go build -trimpath \
        -tags "${TAGS}" \
        -ldflags "-s -w -X github.com/sagernet/sing-box/constant.Version=${VERSION}" \
        -o "${OUT}" ./cmd/sing-box
)

echo "=== artifact ==="
file "${OUT}"
sha256sum "${OUT}" > "${OUT}.sha256"
cat "${OUT}.sha256"
