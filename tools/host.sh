# Shared build helpers.
case "$(uname -s 2>/dev/null)" in
  Linux) HOST=linux ;;
  *) HOST=mac ;;
esac

# processors, for make -j
host_ncpu() {
  if [ "$HOST" = linux ]; then nproc; else sysctl -n hw.ncpu; fi
}

# vm_run COMMAND [ARG...]: runs a command where the Linux build tools are:
# in the Lima VM named $VM on a Mac; on Linux on this computer, with the
# kernel trees in $IA_BUILD (default ~/.cache/iphone-android) instead of
# the home directory
vm_run() {
  if [ "$HOST" = linux ]; then
    IA_BUILD=${IA_BUILD:-${XDG_CACHE_HOME:-$HOME/.cache}/iphone-android}
    mkdir -p "$IA_BUILD"
    IA_BUILD=$IA_BUILD "$@"
  else
    limactl shell "${VM:-iphone-android}" "$@"
  fi
}

vm_start() {
  [ "$HOST" = linux ] && return 0
  limactl start "${VM:-iphone-android}"
}
