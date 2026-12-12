#!/bin/sh
# This is deliberately a read-only prerequisite check.
set -eu
missing=
for tool in git python3 make tar unzip rustup ipsw meson ninja clang ld.lld llvm-strip flex bison cpio mkfs.erofs mkfs.ext4; do
  command -v "$tool" >/dev/null 2>&1 || missing="$missing $tool"
done
if [ -n "$missing" ]; then
  echo "Missing external prerequisites:$missing" >&2
  exit 1
fi
echo "Tool presence checked only. No packages installed or versions certified."
