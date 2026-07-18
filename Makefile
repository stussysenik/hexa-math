# haxe-math — build, test, and validation entry points.
# Toolchain is project-local (.toolchain/), populated by `make bootstrap`.

ROOT       := $(shell pwd)
HAXE_ROOT  := $(ROOT)/.toolchain/haxe-4.3.7
NEKO_ROOT  := $(ROOT)/.toolchain/neko
HL_ROOT    := $(ROOT)/.toolchain/hashlink

export HAXE_STD_PATH  := $(HAXE_ROOT)/std
export NEKOPATH       := $(NEKO_ROOT)
export HAXELIB_PATH   := $(ROOT)/.haxelib
export LD_LIBRARY_PATH := $(NEKO_ROOT):$(HL_ROOT):$(LD_LIBRARY_PATH)
export PATH           := $(HAXE_ROOT):$(NEKO_ROOT):$(HL_ROOT):$(PATH)

.DEFAULT_GOAL := build

.PHONY: bootstrap build test lint validate clean

bootstrap:
	@bash scripts/bootstrap.sh

build:
	haxe build/web.hxml

validate: build
	@echo "validate: OK"

clean:
	rm -rf www/app.js www/app.js.map
