#!/usr/bin/env bash
# installs trap for the current user, into ~/.local/bin by default (PREFIX=... to change it)
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
from="${1:-$root/dist/trap}"
prefix="${PREFIX:-$HOME/.local}"
if [ ! -f "$from" ]; then
  echo "no trap at $from; build it first with ./scripts/build.sh" >&2
  exit 1
fi
mkdir -p "$prefix/bin"
cp "$from" "$prefix/bin/trap"
chmod +x "$prefix/bin/trap"
echo "installed trap to $prefix/bin"
case ":$PATH:" in
  *":$prefix/bin:"*) echo "run: trap your-program.trap" ;;
  *) echo "$prefix/bin is not on your PATH; add this line to your shell profile:"
     echo "  export PATH=\"$prefix/bin:\$PATH\"" ;;
esac
