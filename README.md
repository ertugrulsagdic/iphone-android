# iPhone Android security fork

**Research only. Installation and device access are disabled.** No release of
this fork has been booted or verified on a phone. Do not use upstream install
instructions or reuse old images with this tree.

See [SECURITY.md](SECURITY.md) for the changes, remaining risks and checks.
The original project and hardware reports are available in the
[upstream documentation](https://github.com/lkjhgcffo/iphone-android/tree/b1ad86273cd1c1d1b50199833462a700f5ad10e0).

## Credits

- [Orchard Linux](https://github.com/OrchardLinux) for the Linux kernel and m1n1 for Apple A-series chips
- [Hoolock Linux](https://github.com/HoolockLinux) for remote_boot and the recovery ramdisk
- [palera1n](https://github.com/palera1n/palera1n) for checkm8
- [Android Open Source Project](https://source.android.com) for Android
- [x-droid](https://github.com/martepato/x-droid) by martepato for the GPU driver: the kernel driver and the Mesa driver for the A11 GPU
- [Mesa](https://mesa3d.org) and [LineageOS](https://github.com/LineageOS/android_external_mesa) for the Mesa tree the GPU patches go on

## License

The kernel patch and `hx-touchd` are GPL-2.0 like the code they come from. Everything else here is GPL-2.0 too. The files in `gpu/` from x-droid keep their own licenses: the kernel driver is GPL-2.0-only OR MIT and the Mesa patches are MIT. See `gpu/README.md`. Apple firmware is not included.
