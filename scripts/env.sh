#!/usr/bin/env bash
# Source this to use the project-local Haxe toolchain.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)"
export HAXE_ROOT="$ROOT/.toolchain/haxe-4.3.7"
export NEKO_ROOT="$ROOT/.toolchain/neko"
export HL_ROOT="$ROOT/.toolchain/hashlink"
export HAXE_STD_PATH="$HAXE_ROOT/std"
export NEKOPATH="$NEKO_ROOT"
export HAXELIB_PATH="$ROOT/.haxelib"
export LD_LIBRARY_PATH="$NEKO_ROOT:$HL_ROOT${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PATH="$HAXE_ROOT:$NEKO_ROOT:$HL_ROOT:$PATH"
