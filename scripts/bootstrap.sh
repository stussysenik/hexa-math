#!/usr/bin/env bash
set -euo pipefail

HAXE_VERSION=4.3.7
NEKO_VERSION=2.4.1
NEKO_TAG=v2-4-1
HL_VERSION=1.14

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TC="$ROOT/.toolchain"
mkdir -p "$TC"

need() { command -v "$1" >/dev/null 2>&1 || { echo "ERROR: '$1' required" >&2; exit 1; }; }
need curl; need tar; need make; need cc

if [ ! -x "$TC/haxe-$HAXE_VERSION/haxe" ]; then
  echo ">> Haxe $HAXE_VERSION"
  curl -sSL -o "$TC/haxe.tar.gz" \
    "https://github.com/HaxeFoundation/haxe/releases/download/$HAXE_VERSION/haxe-$HAXE_VERSION-linux64.tar.gz"
  tar xzf "$TC/haxe.tar.gz" -C "$TC"
  rm -f "$TC/haxe.tar.gz"
  mv "$TC"/haxe_*/ "$TC/haxe-$HAXE_VERSION" 2>/dev/null || true
else
  echo ">> Haxe $HAXE_VERSION present"
fi

if [ ! -f "$TC/neko/libneko.so.2" ]; then
  echo ">> Neko $NEKO_VERSION"
  curl -sSL -o "$TC/neko.tar.gz" \
    "https://github.com/HaxeFoundation/neko/releases/download/$NEKO_TAG/neko-$NEKO_VERSION-linux64.tar.gz"
  tar xzf "$TC/neko.tar.gz" -C "$TC"
  rm -f "$TC/neko.tar.gz"
  rm -rf "$TC/neko"
  mv "$TC"/neko-*-linux64 "$TC/neko"
else
  echo ">> Neko $NEKO_VERSION present"
fi

if [ ! -x "$TC/hashlink/hl" ]; then
  echo ">> HashLink $HL_VERSION (source build)"
  curl -sSL -o "$TC/hl.tar.gz" \
    "https://github.com/HaxeFoundation/hashlink/archive/refs/tags/$HL_VERSION.tar.gz"
  tar xzf "$TC/hl.tar.gz" -C "$TC"
  rm -f "$TC/hl.tar.gz"
  make -C "$TC/hashlink-$HL_VERSION" libhl hl -j"$(nproc)" 2>/dev/null || true
  mkdir -p "$TC/hashlink"
  cp "$TC/hashlink-$HL_VERSION/hl" "$TC/hashlink-$HL_VERSION/libhl.so" "$TC/hashlink/" 2>/dev/null || true
  rm -rf "$TC/hashlink-$HL_VERSION"
else
  echo ">> HashLink $HL_VERSION present"
fi

echo "OK: toolchain ready"
