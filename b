#!/bin/bash
# Runs the Blood compiler that lives next to this checkout: ./b test, ./b check, ./b build -o build/writer
cd "$(dirname "$0")" || exit 1
tools="$(cd ../blood-toolchain && pwd)"
export PATH="$tools/bin:$PATH" BLOOD_CACHE_DIR="$tools/cache"
exec blood "$@"
