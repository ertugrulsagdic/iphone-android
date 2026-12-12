#!/bin/sh
set -e
W=$(pwd)
# Never clean or reset an existing checkout, including directories under HOME.
umask 077
case "$W" in *[!a-zA-Z0-9_./-]*) echo "Unsupported checkout path" >&2; exit 1;; esac
H=$(mktemp -d /tmp/iphone-build.XXXXXXXX)
trap 'rm -rf "$H"' EXIT
build_dir=$H
archive="$build_dir/mxml-3.1.tar.gz"
cp -P "$W/out/mxml-3.1.tar.gz" "$archive"
python3 -I "$W/tools/verify_inputs.py" "$archive"
tar xzf "$archive" -C "$build_dir"
K=$H/linux
C=b182e732cf6a2b6771200a205a8675d57df1f3f3
git init -q "$K"
cd "$K"
git fetch --depth 1 https://github.com/OrchardLinux/linux.git "$C"
git checkout -q --detach "$C"
git apply $W/kernel/orchard-linux.patch
git apply $W/kernel/xdroid-gpu-dt.patch
cp $W/kernel/config .config
rm -rf firmware
mkdir firmware
cp -r $W/apple/brcm $W/apple/apple firmware/
make LLVM=1 ARCH=arm64 olddefconfig
make LLVM=1 ARCH=arm64 -j$(nproc) Image.gz dtbs
cp arch/arm64/boot/Image.gz arch/arm64/boot/dts/apple/t8015-d20.dtb arch/arm64/boot/dts/apple/t8015-d201.dtb arch/arm64/boot/dts/apple/t8015-d21.dtb arch/arm64/boot/dts/apple/t8015-d211.dtb arch/arm64/boot/dts/apple/t8015-d22.dtb arch/arm64/boot/dts/apple/t8015-d221.dtb $W/out/
make LLVM=1 ARCH=arm64 -j$(nproc) modules
mkdir $H/ip8cam
cp $W/camera/Kbuild $W/camera/*.c $H/ip8cam/
make LLVM=1 ARCH=arm64 M=$H/ip8cam modules
llvm-strip --strip-debug -o $W/out/ispprobe.ko $H/ip8cam/ispprobe.ko
cp -r $W/gpu/kernel $H/ip8gpu
make LLVM=1 ARCH=arm64 M=$H/ip8gpu modules
llvm-strip --strip-debug -o $W/out/powervr-t8015.ko $H/ip8gpu/powervr-t8015.ko
K4=$H/linux4k
git -C "$K" worktree add --detach "$K4" "$C"
cd "$K4"
git apply $W/kernel/orchard-linux.patch
make LLVM=1 ARCH=arm64 orchard_apple4k_defconfig
make LLVM=1 ARCH=arm64 mod2yesconfig
grep -E '=(y|m)$' .config > ../frag4k
echo 'CONFIG_ARM64_4K_PAGES=y' >> ../frag4k
echo '# CONFIG_ARM64_16K_PAGES is not set' >> ../frag4k
echo '# CONFIG_FW_LOADER_USER_HELPER_FALLBACK is not set' >> ../frag4k
echo "CONFIG_EXTRA_FIRMWARE=\"$(tr '\n' ' ' < $W/apple/fw-4k.txt)\"" >> ../frag4k
cp $W/kernel/config .config
ARCH=arm64 scripts/kconfig/merge_config.sh -m .config ../frag4k
rm -rf firmware
mkdir -p firmware/brcm firmware/apple
cp $W/apple/brcm4k/* firmware/brcm/
cp $W/apple/apple/j96-fwstart.z2fw firmware/apple/
make LLVM=1 ARCH=arm64 olddefconfig
make LLVM=1 ARCH=arm64 -j$(nproc) Image.gz dtbs
cp arch/arm64/boot/Image.gz $W/out/Image-4k.gz
cp arch/arm64/boot/dts/apple/t7000-j96.dtb arch/arm64/boot/dts/apple/t7000-j97.dtb $W/out/
cd $W/touch
if [ "$(uname -m)" = aarch64 ]; then X=; else X=aarch64-linux-gnu-; fi
(cd "$build_dir/mxml-3.1" && ./configure --disable-shared ${X:+--host=aarch64-linux-gnu} >/dev/null && make libmxml.a)
make MXML_DIR="$build_dir/mxml-3.1" CC=${X}gcc AR=${X}ar LDFLAGS="-static -L$build_dir/mxml-3.1 -Lmtfw"
cp hx-touchd $W/out/
