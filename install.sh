#!/bin/sh
set -eu

repo="red-bat"
binary="red-bat"
dest="${BINDIR:-$HOME/.local/bin}"

os="$(uname -s)"
arch="$(uname -m)"
case "$os:$arch" in
  Linux:x86_64|Linux:amd64) suffix="x86_64-linux-gnu" ;;
  Linux:aarch64|Linux:arm64) suffix="aarch64-linux-gnu" ;;
  Darwin:arm64) suffix="aarch64-macos" ;;
  Darwin:x86_64) suffix="x86_64-macos" ;;
  *) echo "Unsupported platform: $os $arch" >&2; exit 1 ;;
esac

url_base="https://github.com/hakergeniusz/${repo}/releases"
if [ "${VERSION:-latest}" = "latest" ]; then
  page="$(curl -fsSL -o /dev/null -w '%{url_effective}' "${url_base}/latest")"
  tag="${page##*/}"
else
  case "${VERSION}" in
    v*) tag="${VERSION}" ;;
    *) tag="v${VERSION}" ;;
  esac
fi
ver="${tag#v}"
asset="${binary}-${ver}-${suffix}.tar.gz"
asset_url="${url_base}/download/${tag}/${asset}"

tmp="$(mktemp -d)"
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT
echo "Downloading $asset..."
curl -fsSL -o "$tmp/$asset" "$asset_url"
curl -fsSL -o "$tmp/$asset.sha256" "${asset_url}.sha256"
(
  cd "$tmp"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -c "$asset.sha256"
  else
    shasum -a 256 -c "$asset.sha256"
  fi
)
tar -xzf "$tmp/$asset" -C "$tmp"
mkdir -p "$dest"
install -m 755 "$tmp/${binary}-${ver}/${binary}" "$dest/${binary}"
echo "Installed ${binary} ${ver} to $dest/${binary}"
case ":$PATH:" in
  *":$dest:"*) ;;
  *) echo "Note: $dest is not in PATH; add it with: export PATH=\"$dest:$PATH\"" ;;
esac
