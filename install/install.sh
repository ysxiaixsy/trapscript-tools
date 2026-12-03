#!/usr/bin/env bash
# installs trapscript for the current user, into ~/.local/bin by default (PREFIX=... to change it)
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
from="${1:-$root/dist/trapscript}"
prefix="${PREFIX:-$HOME/.local}"
if [ ! -f "$from" ]; then
  echo "no trapscript at $from; build it first with ./scripts/build.sh" >&2
  exit 1
fi
mkdir -p "$prefix/bin"
cp "$from" "$prefix/bin/trapscript"
chmod +x "$prefix/bin/trapscript"
echo "installed trapscript to $prefix/bin"
case ":$PATH:" in
  *":$prefix/bin:"*) echo "run: trapscript your-program.trap" ;;
  *) echo "$prefix/bin is not on your PATH; add this line to your shell profile:"
     echo "  export PATH=\"$prefix/bin:\$PATH\"" ;;
esac
