#!/usr/bin/env bash
# removes the trapscript that install.sh put in place
set -euo pipefail
prefix="${PREFIX:-$HOME/.local}"
if [ -f "$prefix/bin/trapscript" ]; then
  rm "$prefix/bin/trapscript"
  echo "removed $prefix/bin/trapscript"
else
  echo "nothing installed at $prefix/bin/trapscript"
fi
