#!/bin/bash
# Compila Ruby 1.8.7 + zlib para Android ARM64.
set -euo pipefail
cd "$(dirname "$0")"
: "${ANDROID_NDK_HOME:?Define ANDROID_NDK_HOME}"
HOST_TAG="${HOST_TAG:-linux-x86_64}"
B="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/$HOST_TAG/bin"
CC="$B/aarch64-linux-android24-clang"
OUT="$PWD/build-arm64-v8a"
mkdir -p "$OUT/lib"
rm -rf ruby-1.8.7-p374
curl -fsSLO https://cache.ruby-lang.org/pub/ruby/1.8/ruby-1.8.7-p374.tar.gz
tar xzf ruby-1.8.7-p374.tar.gz
cd ruby-1.8.7-p374
for f in config.sub config.guess; do
  src=$(ls /usr/share/misc/$f /usr/share/automake-*/$f 2>/dev/null | head -n1 || true)
  [ -n "$src" ] || { echo "Falta $f: instala autotools-dev" >&2; exit 1; }
  cp "$src" "$f"
done
CF="-O2 -fPIC -std=gnu89 -fno-strict-aliasing -fcommon -Wno-error=implicit-function-declaration -Wno-error=int-conversion"
CC="$CC" AR="$B/llvm-ar" RANLIB="$B/llvm-ranlib" CFLAGS="$CF" \
ac_cv_func_getpgrp_void=yes ac_cv_func_setpgrp_void=yes \
./configure --host=aarch64-linux-android --build=x86_64-linux-gnu --disable-pthread --disable-shared
make libruby-static.a
cat > android_compat.c <<'C'
#include <stddef.h>
#include <wchar.h>
void endpwent(void) {}
int mblen(const char *s, size_t n) {
  mbstate_t st = {0};
  return s ? (int)mbrtowc(NULL, s, n, &st) : 0;
}
C
"$CC" -O2 -fPIC -c android_compat.c
"$CC" $CF -I. -DHAVE_CRC32 -DHAVE_ADLER32 -c ext/zlib/zlib.c -o zlib_ext.o
# Si el enlace falla por un símbolo ausente, añade su stub en android_compat.c
"$CC" -shared -o libruby.so -Wl,-soname,libruby.so -Wl,-z,max-page-size=16384 -Wl,--no-undefined \
  -Wl,--whole-archive libruby-static.a -Wl,--no-whole-archive android_compat.o zlib_ext.o -lz -ldl -lm
cp libruby.so "$OUT/lib/libruby.so"
mkdir -p "$OUT/include/ruby18"
cp ruby.h config.h defines.h intern.h missing.h st.h util.h version.h rubyio.h rubysig.h "$OUT/include/ruby18/"
