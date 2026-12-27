#!/usr/bin/env bash
set -euo pipefail
ABI_DIR="${1:?usage: verify-dual-ruby.sh <directory-containing-so-files>}"
READELF="${READELF:-llvm-readelf}"
for f in libruby.so libruby18.so libmkxp-z.so libmkxp-z-ruby18.so; do
  test -s "$ABI_DIR/$f" || { echo "Missing $ABI_DIR/$f" >&2; exit 1; }
done
"$READELF" -d "$ABI_DIR/libruby.so" | grep -q 'Library soname: \[libruby.so\]'
"$READELF" -d "$ABI_DIR/libruby18.so" | grep -q 'Library soname: \[libruby18.so\]'
"$READELF" -d "$ABI_DIR/libmkxp-z.so" | grep -q 'Shared library: \[libruby.so\]'
"$READELF" -d "$ABI_DIR/libmkxp-z-ruby18.so" | grep -q 'Shared library: \[libruby18.so\]'
if "$READELF" -d "$ABI_DIR/libmkxp-z-ruby18.so" | grep -q 'Shared library: \[libruby.so\]'; then
  echo 'Ruby 1.8 engine incorrectly links to Ruby 3.1' >&2
  exit 1
fi
echo 'Dual Ruby engine dependency graph: OK'
