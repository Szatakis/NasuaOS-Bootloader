# NasuaOS-Bootloader

Bootloader template for NasuaOS. It has every component to boot NasuaOS like edk2-bins.

[![32-bit EFI ports](https://img.shields.io/github/actions/workflow/status/Szatakis/NasuaOS-Bootloader/limine-32bit.yml?style=flat-square&label=32-bit%20EFI)](https://github.com/Szatakis/NasuaOS-Bootloader/actions/workflows/limine-32bit.yml)

## Limine source

The uncompiled Limine source is vendored in [`limine-source/`](limine-source/), from upstream commit
`7166c8600f2aba95b4ea171f4cf4131515f8ea1e`. Limine's original license and copyright notice are
preserved in [`limine-source/COPYING`](limine-source/COPYING); this repository does not relicense it.

The distribution archive includes the AArch32 and RISC-V32 EFI applications
in both `BOOT*.EFI` form and the bootable UEFI CD image. These ports are built
and architecture-checked by the
[`Limine 32-bit EFI ports` workflow](.github/workflows/limine-32bit.yml).
They currently support the static ELF32 `ET_EXEC` kernels used by NasuaOS.

`bootstrap` applies small, isolated patches for 32-bit protocol definitions,
ARMv7 page-table descriptors, and ensuring the AArch32 transition page is
mapped before Limine freezes its final memory map. The original source license
remains in force.
