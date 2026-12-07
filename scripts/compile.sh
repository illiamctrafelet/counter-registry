#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.." && pwd)"
SOLC_BIN="${SOLC_BIN:-solc}"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/build}"

mkdir -p "$OUT_DIR"
"$SOLC_BIN" --bin --abi --optimize --output-dir "$OUT_DIR" "$ROOT_DIR/CounterRegistry.sol"
printf 'ABI and bytecode written to %s\n' "$OUT_DIR"
