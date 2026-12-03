#!/usr/bin/env bash
# removes the trap that install.sh put in place
set -euo pipefail
prefix="${PREFIX:-$HOME/.local}"
if [ -f "$prefix/bin/trap" ]; then
  rm "$prefix/bin/trap"
  echo "removed $prefix/bin/trap"
else
  echo "nothing installed at $prefix/bin/trap"
fi
