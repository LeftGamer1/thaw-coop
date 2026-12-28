#!/bin/bash
# Builds out/dinput8.dll: qb/coop.q -> a C header, then MinGW (i686) in Docker.
set -e
cd "$(dirname "$0")"; mkdir -p out
python3 tools/qbc.py qb/coop.q out/coop.qb
python3 - <<'P'
d = open('out/coop.qb', 'rb').read()
open('out/coop_qb.h', 'w').write('alignas(4) static const unsigned char kCoopQb[] = {' + ','.join(map(str, d)) + '};\n')
P
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD":/w -w /w "${COOP_IMAGE:-thug2coop-mingw:1}" \
  i686-w64-mingw32-g++-posix -std=c++17 -O2 -Wall -Wno-cast-function-type -Iout -shared -static -static-libgcc -static-libstdc++ \
  -o out/dinput8.dll src/main.cpp src/patch.cpp src/link.cpp src/gamepad.cpp src/dinput8.def -lws2_32 -Wl,--enable-stdcall-fixup
echo built out/dinput8.dll
