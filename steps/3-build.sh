#!/bin/sh
set -e
cd "$(dirname "$0")/.."
VM=${VM:-iphone-android}
. tools/env.sh
. tools/host.sh
[ ! -L out ] || { echo "Refusing linked output directory" >&2; exit 1; }
mkdir -p out
vm_run sh tools/vm-build.sh
W=$(pwd)
umask 077
work=$(mktemp -d /tmp/iphone-build.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
cd "$work"
git init -q
C=77d828dadeab3c5083a83fa0f70a5bdb02e663ea
git fetch --depth 1 https://github.com/OrchardLinux/m1n1.git "$C"
git checkout -q --detach "$C"
git -c protocol.allow=never -c protocol.https.allow=always submodule update --init
git apply "$W/boot/m1n1.patch"
make -j$(host_ncpu) CHAINLOADING=1 USE_CLANG=1 ARCH=aarch64-none-elf TOOLCHAIN=$LLVM LLDDIR=$LLD build/m1n1-idevice.macho build/monitor-stub.macho
cp build/m1n1-idevice.macho build/monitor-stub.macho "$W/out/"
cd "$W"
sh tools/build-mesa.sh
ls -l out/Image.gz out/t8015-d201.dtb out/ispprobe.ko out/powervr-t8015.ko out/mesa/libgallium_dri.so out/hx-touchd out/m1n1-idevice.macho out/monitor-stub.macho
echo "build done"
