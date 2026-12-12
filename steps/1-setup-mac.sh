#!/bin/sh
set -e
cd "$(dirname "$0")/.."
VM=${VM:-iphone-android}
. tools/env.sh
if [ "$PM" = brew ]; then
  brew install lima git python3 make libirecovery llvm@22 lld@22 rustup blacktop/tap/ipsw meson ninja bison
  brew install --cask android-ndk
  [ "$(uname -m)" = arm64 ] || brew install qemu
  rustup default stable
elif [ "$PM" = port ]; then
  V=
  for v in 22 21 20 19 18; do
    if port -q info clang-$v >/dev/null 2>&1 && port -q info lld-$v >/dev/null 2>&1; then V=$v; break; fi
  done
  [ -n "$V" ] || { echo "no clang in MacPorts"; exit 1; }
  sudo port -N install lima libirecovery gmake clang-$V lld-$V meson ninja bison
  [ "$(uname -m)" = arm64 ] || sudo port -N install qemu
  for tool in rustup ipsw; do
    command -v "$tool" >/dev/null || { echo "Missing trusted prerequisite: $tool" >&2; exit 1; }
  done
  . tools/env.sh
else
  echo "install Homebrew or MacPorts first"
  exit 1
fi
rustup target add aarch64-unknown-none-softfloat
mkdir -p out apple
sed "s|PROJECT|$(pwd)|" tools/lima.yaml > out/lima.yaml
if ! limactl list -q | grep -qx "$VM"; then
  limactl create --name="$VM" --tty=false --cpus=$(sysctl -n hw.ncpu) --memory=$(( $(sysctl -n hw.memsize) / 2147483648 )) out/lima.yaml
fi
limactl start "$VM"
limactl shell "$VM" sudo apt-get update
limactl shell "$VM" sudo DEBIAN_FRONTEND=noninteractive apt-get install -y build-essential clang lld llvm flex bison bc libssl-dev libelf-dev cpio lz4 mkbootimg gdisk erofs-utils e2fsprogs file git python3 curl
if [ "$(limactl shell "$VM" uname -m)" != aarch64 ]; then
  limactl shell "$VM" sudo DEBIAN_FRONTEND=noninteractive apt-get install -y gcc-aarch64-linux-gnu binutils-aarch64-linux-gnu
fi
echo "Build prerequisites only. Device installation is disabled."
