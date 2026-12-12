# Shared build helpers.
case "$(uname -s 2>/dev/null)" in
  Linux) HOST=linux ;;
  *) HOST=mac ;;
esac

# processors, for make -j
host_ncpu() {
  if [ "$HOST" = linux ]; then nproc; else sysctl -n hw.ncpu; fi
}

# The build environment is pre-provisioned separately.
vm_run() {
  if [ "$HOST" = linux ]; then
    "$@"
  else
    limactl shell "${VM:-iphone-android}" "$@"
  fi
}
