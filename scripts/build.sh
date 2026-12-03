#!/usr/bin/env bash
# builds the interpreter pinned in interpreter/ and names it trapscript, in dist/
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cargo build --release --manifest-path "$root/interpreter/Cargo.toml"
exe=""
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) exe=".exe" ;; esac
mkdir -p "$root/dist"
cp "$root/interpreter/target/release/cmsc-124-rust$exe" "$root/dist/trapscript$exe"
if [[ -n "$exe" ]]; then powershell -NoProfile -File "$root/scripts/set-icon.ps1"; fi
echo "built $root/dist/trapscript$exe"
