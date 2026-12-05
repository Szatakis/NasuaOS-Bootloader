# Prebuilt QEMU firmware

`edk2-bins.tar.gz` includes prebuilt 32-bit firmware used by NasuaOS:

- `edk2-bins/aarch32/QEMU_EFI.fd` is built from Tianocore EDK2
  `edk2-stable202508`, commit
  `d46aa46c8361194521391aa581593e556c707c6e`.
- `edk2-bins/riscv32/u-boot.bin` is built from U-Boot v2025.10, commit
  `e50b1e8715011def8aff1588081a2649a2c6cd47`, using
  `qemu-riscv32_smode_defconfig`.

The corresponding EDK2 source is available at
<https://github.com/tianocore/edk2/tree/d46aa46c8361194521391aa581593e556c707c6e>.
The corresponding U-Boot source is available at
<https://github.com/u-boot/u-boot/tree/e50b1e8715011def8aff1588081a2649a2c6cd47>.
The U-Boot build includes the RAMFB patch and reproducible build script in
[`Szatakis/NasuaOS`](https://github.com/Szatakis/NasuaOS):
[`riscv32-ramfb.patch`](https://github.com/Szatakis/NasuaOS/blob/main/tools/patches/riscv32-ramfb.patch)
and
[`build-riscv32-uefi-firmware.sh`](https://github.com/Szatakis/NasuaOS/blob/main/tools/build-riscv32-uefi-firmware.sh).

The EDK2 BSD-2-Clause-Patent notice is in [`Edk2-bins-license`](Edk2-bins-license).
U-Boot is distributed under GPL-2.0+; its license text is in
[`U-Boot-GPL-2.0.txt`](U-Boot-GPL-2.0.txt). The archive also carries these
notices and this source information alongside the firmware.
