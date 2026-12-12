#!/bin/sh
set -e
cd "$(dirname "$0")/.."
. tools/env.sh
W=$(pwd)
C=5a6bb76986d2d111599baf18e1dcd20b5ffd02c4
API=34
# Require an externally verified toolchain instead of mounting downloaded disk images.
: "${ANDROID_NDK:?Supply an independently verified Android NDK}"
[ -d "$ANDROID_NDK/toolchains" ] || { echo "Android NDK not found. Get r30 from https://developer.android.com/ndk/downloads and set ANDROID_NDK to its folder"; exit 1; }
TC=$(ls -d "$ANDROID_NDK"/toolchains/llvm/prebuilt/*/bin | head -1)
[ "$PM" = brew ] && PATH=$(brew --prefix)/opt/bison/bin:$PATH
[ "$PM" = port ] && PATH=/opt/local/bin:$PATH
umask 077
work=$(mktemp -d /tmp/iphone-mesa.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
mkdir -p out/mesa
cd "$work"
git init -q mesa/src
git -C mesa/src fetch -q --depth 1 https://github.com/LineageOS/android_external_mesa "$C"
git -C mesa/src checkout -q --detach "$C"
git -C mesa/src apply "$W"/gpu/mesa/*.patch
git -C mesa/src apply "$W"/gpu/mesa-ip8.patch
# Meson and its Python dependencies must come from the reviewed build environment.
cat > mesa/cross.txt <<EOF
[binaries]
c = '$TC/aarch64-linux-android$API-clang'
cpp = '$TC/aarch64-linux-android$API-clang++'
ar = '$TC/llvm-ar'
strip = '$TC/llvm-strip'
[built-in options]
c_link_args = ['-static-libstdc++']
cpp_link_args = ['-static-libstdc++']
[host_machine]
system = 'android'
cpu_family = 'aarch64'
cpu = 'armv8'
endian = 'little'
EOF
if [ ! -f mesa/build/build.ninja ]; then
  meson setup --wrap-mode=nodownload mesa/build mesa/src --cross-file mesa/cross.txt \
    -Dplatforms=android -Dandroid-stub=true -Dplatform-sdk-version=$API \
    -Dgallium-drivers=xdroid -Dvulkan-drivers= -Dtools= \
    -Degl=enabled -Dgles1=enabled -Dgles2=enabled -Dopengl=true -Dglx=disabled -Dgbm=disabled \
    -Degl-lib-suffix=_mesa -Dgles-lib-suffix=_mesa \
    -Dllvm=disabled -Dvalgrind=disabled -Dlibunwind=disabled -Dlmsensors=disabled \
    -Dandroid-libbacktrace=disabled -Dxmlconfig=disabled -Dzstd=disabled -Dexpat=disabled \
    -Dcpp_rtti=false -Dbuildtype=release -Db_ndebug=true \
    -Dallow-fallback-for=libdrm -Dforce_fallback_for=libdrm -Dlibdrm:default_library=static
fi
ninja -C mesa/build
cp mesa/build/src/egl/libEGL_mesa.so mesa/build/src/mesa/glapi/es1api/libGLESv1_CM_mesa.so mesa/build/src/mesa/glapi/es2api/libGLESv2_mesa.so mesa/build/src/gallium/targets/dri/libgallium_dri.so "$W/out/mesa/"
ls -l "$W/out/mesa"
