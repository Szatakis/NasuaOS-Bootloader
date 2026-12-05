# NasuaOS-Bootloader

Bootloader template for NasuaOS. It has every component to boot NasuaOS like edk2-bins.

[![Limine EFI ports](https://img.shields.io/github/actions/workflow/status/Szatakis/NasuaOS-Bootloader/limine-32bit.yml?style=flat-square&label=Limine%20EFI)](https://github.com/Szatakis/NasuaOS-Bootloader/actions/workflows/limine-32bit.yml)

## Limine source

The uncompiled Limine source is vendored in [`limine-source/`](limine-source/), from upstream commit
`7166c8600f2aba95b4ea171f4cf4131515f8ea1e`. Limine's original license and copyright notice are
preserved in [`limine-source/COPYING`](limine-source/COPYING); this repository does not relicense it.

The distribution archive includes the IA-32, x86-64, AArch64, AArch32,
RISC-V64, and RISC-V32 EFI applications in both `BOOT*.EFI` form and the
bootable UEFI CD image. The
[`Limine EFI ports` workflow](.github/workflows/limine-32bit.yml) builds and
verifies all six loaders and checks that every loader is embedded in the
UEFI image. The 32-bit ports support the static ELF32 `ET_EXEC` kernels used
by NasuaOS. The RISC-V32 port accepts RV32 base ISA strings, while the
RISC-V64 port keeps its RV64 checks.

`bootstrap` applies small, isolated patches for 32-bit protocol definitions,
ARMv7 page-table descriptors, the AArch32 transition-page mapping, and
RISC-V32 ISA validation and paging handoff. The original source license
remains in force.

## Automatic NasuaOS image rebuild

When an updated `limine-binary.tar.gz` is pushed to `main`, the EFI workflow
runs its checks and then dispatches the NasuaOS build workflow. Add a
`NASUAOS_DISPATCH_TOKEN` Actions secret to this repository. It must be a
fine-grained token scoped to `Szatakis/NasuaOS` with the **Contents: read and
write** permission so GitHub can send the repository dispatch event.

## Prebuilt QEMU firmware

[`edk2-bins.tar.gz`](edk2-bins.tar.gz) includes the prebuilt AArch32 EDK2
firmware and patched RISC-V32 U-Boot used by the NasuaOS QEMU run targets.
Their pinned source revisions, build details, and license notices are
documented in [`Firmware-SOURCES.md`](Firmware-SOURCES.md); the archive
contains the source notice and licenses as well.
