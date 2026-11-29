#!/bin/sh
# 用法: ./build.sh [安装前缀]（默认 /usr/local）
set -e
PREFIX=${1:-/usr/local}
ROOT=${ROOT:-/tmp/sm7150-tools-root}
DIR=$(cd "$(dirname "$0")/.." && pwd)
CC=aarch64-linux-gnu-gcc
mkdir -p "$ROOT"

# qrtr
cp -a "$DIR/src/qrtr" /tmp/qrtr-build
cd /tmp/qrtr-build
rm -rf build
cat > /tmp/aarch64-cross.txt <<CROSS
[binaries]
c = '$CC'
ar = 'aarch64-linux-gnu-ar'
strip = 'aarch64-linux-gnu-strip'
pkgconfig = 'pkg-config'
[host_machine]
system = 'linux'
cpu_family = 'aarch64'
cpu = 'aarch64'
endian = 'little'
CROSS
meson setup build --cross-file /tmp/aarch64-cross.txt --prefix="$PREFIX"
ninja -C build
DESTDIR="$ROOT" ninja -C build install

# rmtfs
cp -a "$DIR/src/rmtfs" /tmp/rmtfs-build
cd /tmp/rmtfs-build
make CC=$CC CFLAGS="-I$ROOT$PREFIX/include -O2 -Wall" \
     LDFLAGS="-L$ROOT$PREFIX/lib -lqrtr -lpthread"

# tqftpserv
cp -a "$DIR/src/tqftpserv" /tmp/tqftpserv-build
cd /tmp/tqftpserv-build
rm -rf build
PKG_CONFIG_LIBDIR="$ROOT$PREFIX/lib/pkgconfig" PKG_CONFIG_SYSROOT_DIR="$ROOT" \
  meson setup build --cross-file /tmp/aarch64-cross.txt --prefix="$PREFIX"
PKG_CONFIG_LIBDIR="$ROOT$PREFIX/lib/pkgconfig" PKG_CONFIG_SYSROOT_DIR="$ROOT" \
  ninja -C build

# pd-mapper
cp -a "$DIR/src/pd-mapper" /tmp/pd-mapper-build
cd /tmp/pd-mapper-build
make CC=$CC CFLAGS="-I$ROOT$PREFIX/include -O2 -Wall" \
     LDFLAGS="-L$ROOT$PREFIX/lib -lqrtr"

echo "built:"
ls -l /tmp/rmtfs-build/rmtfs /tmp/tqftpserv-build/build/tqftpserv /tmp/pd-mapper-build/pd-mapper
