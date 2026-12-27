#!/bin/bash
# Sustituye libruby.so (3.1) por Ruby 1.8.7 + zlib, ARM64.
set -euo pipefail
cd "$(dirname "$0")"

if [ -n "${ANDROID_NDK_HOME:-}" ]; then
  NDK="$ANDROID_NDK_HOME"
elif [ -n "${ANDROID_HOME:-}" ]; then
  NDK=$(ls -d "$ANDROID_HOME"/ndk/* 2>/dev/null | sort -V | tail -1)
else
  echo "ANDROID_NDK_HOME o ANDROID_HOME deben apuntar al Android NDK" >&2
  exit 1
fi

B="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin"
if [ ! -x "$B/aarch64-linux-android24-clang" ]; then
  echo "NDK Linux ARM64 no encontrado en $B" >&2
  exit 1
fi
CC="$B/aarch64-linux-android24-clang"
OUT="$PWD/build-arm64-v8a"
mkdir -p "$OUT/lib" "$OUT/include"

if [ ! -f ruby-1.8.7-p374.tar.gz ]; then
  curl -fsSLO https://cache.ruby-lang.org/pub/ruby/1.8/ruby-1.8.7-p374.tar.gz
fi
if [ ! -d ruby-1.8.7-p374 ]; then
  tar xzf ruby-1.8.7-p374.tar.gz
fi
cd ruby-1.8.7-p374

if [ -f /usr/share/misc/config.sub ]; then
  cp /usr/share/misc/config.{sub,guess} .
fi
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
"$CC" -shared -o libruby.so -Wl,-soname,libruby.so -Wl,-z,max-page-size=16384 -Wl,--no-undefined \
  -Wl,--whole-archive libruby-static.a -Wl,--no-whole-archive android_compat.o zlib_ext.o -lz -ldl -lm
cp libruby.so "$OUT/lib/libruby.so"
mkdir -p "$OUT/include/ruby18"
cp ruby.h config.h defines.h intern.h missing.h st.h util.h version.h rubyio.h rubysig.h "$OUT/include/ruby18/"
