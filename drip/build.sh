#!/bin/sh
# Rebuilds `drip_wasm.blood` after a change in this folder. Needs `wasm-ld` (or $BLOOD_WASM_LD).
set -eu
cd "$(dirname "$0")"
blood build drip --target wasm32-unknown-unknown --emit cdylib --opt s -o drip.wasm
{
  printf 'namespace bloodline\n\n/// `drip/` as WebAssembly in base64. Written by `drip/build.sh`; do not edit.\n'
  printf 'pub const DRIP: str = "%s"\n' "$(base64 < drip.wasm | tr -d '\r\n')"
} > ../drip_wasm.blood
rm drip.wasm
