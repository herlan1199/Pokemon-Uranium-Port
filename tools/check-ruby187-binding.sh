#!/bin/bash
# Diagnóstico: compila (solo sintaxis) el binding de mkxp-z contra Ruby 1.8.7.
# Uso: check-ruby187-binding.sh <carpeta de ruby-1.8.7 ya configurada>
set -eu
RB=$(cd "$1" && pwd)
cd "$(dirname "$0")/../app/jni"
bash get_deps.sh
(cd mkxp-z && sh make_xxd.sh)
mkdir -p /tmp/inc && cp -r /usr/include/pixman-1/. /tmp/inc/
# API 28 declara iconv; aquí solo se revisa la sintaxis
CXX="$ANDROID_HOME/ndk/25.2.9519653/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android28-clang++"
INC="-idirafter $RB -I/tmp/inc -Imkxp-z"
for d in mkxp-z/xxd/assets mkxp-z/xxd/shader mkxp-z/binding $(find mkxp-z/src -type d) \
  SDL2/include SDL2_ttf SDL2_image/include SDL2_sound/src openal/include openal/include/AL \
  physfs/src libogg/include libvorbis/include libtheora/include openssl/include libiconv/include uchardet/src; do
  INC="$INC -I$d"
done
: > /tmp/binding187.log
ok=0; fail=0
for f in mkxp-z/binding/*.cpp; do
  if "$CXX" -fsyntax-only -std=c++14 -ferror-limit=0 -DMKXPZ_LEGACY_RUBY -DGLES2_HEADER \
      -DMKXPZ_BUILD_ANDROID '-DMKXPZ_VERSION="2.4"' -DMKXPZ_INIT_GL_LATER \
      -DMKXPZ_ALCDEVICE=ALCdevice -DMKXPZ_SSL -DMKXPZ_MINIFFI $INC "$f" >>/tmp/binding187.log 2>&1
  then ok=$((ok+1)); else fail=$((fail+1)); echo "FALLA: $f"; fi
done
echo "Correctos: $ok  Con errores: $fail" | tee -a /tmp/binding187.log
[ "$fail" -eq 0 ]
