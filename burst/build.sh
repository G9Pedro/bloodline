#!/bin/sh
# Rebuilds `burst_wasm.blood` after a change in this folder. Needs `wasm-ld` (or $BLOOD_WASM_LD).
set -eu
cd "$(dirname "$0")"
blood build burst --target wasm32-unknown-unknown --emit cdylib --opt 3 -o burst.wasm
{
  printf 'namespace bloodline\n\n/// `burst/` as WebAssembly in base64. Written by `burst/build.sh`; do not edit.\n'
  printf 'pub const BURST: str = "%s"\n' "$(base64 < burst.wasm | tr -d '\r\n')"
} > ../burst_wasm.blood
rm burst.wasm
