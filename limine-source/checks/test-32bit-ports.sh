#!/usr/bin/env bash
set -euo pipefail

source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$source_dir"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

find_llvm_tool() {
    local tool="$1"
    local candidate
    if command -v "llvm-$tool" >/dev/null 2>&1; then
        command -v "llvm-$tool"
        return
    fi
    for candidate in /usr/bin/llvm-"$tool"-*; do
        if [[ -x "$candidate" ]]; then
            printf '%s\n' "$candidate"
            return
        fi
    done
    return 1
}

./bootstrap
python3 - <<'PY'
import re
from pathlib import Path

source = Path("common/protos/limine.c").read_text()
memmap_freeze = "struct memmap_entry *mmap = get_memmap(&mmap_entries)"
memmap_freeze_index = source.index(memmap_freeze)
for architecture, spinup_page in (
    ("AArch32", "ALIGN_DOWN((uintptr_t)arm32_spinup, 0x1000)"),
    ("RISC-V32", "ALIGN_DOWN((uintptr_t)riscv32_spinup, 0x1000)"),
):
    page_index = source.find(spinup_page)
    if page_index < 0:
        raise SystemExit(f"{architecture} spinup page mapping is missing")
    block_end = source.index("#endif", page_index)
    mapping_index = source.find(
        "map_page(pagemap, spinup_page, spinup_page", page_index, block_end
    )
    if mapping_index < 0 or mapping_index > memmap_freeze_index:
        raise SystemExit(f"{architecture} spinup page must be mapped before the final memory map")

riscv_spinup_mapping = "map_page(pagemap, spinup_page, spinup_page"
riscv_spinup_page = "ALIGN_DOWN((uintptr_t)riscv32_spinup, 0x1000)"
spinup = Path("common/lib/spinup.asm_riscv32").read_text()
if (
    source.count(riscv_spinup_page) != 1
    or source.count(riscv_spinup_mapping) != 2
    or "unimp" in spinup
):
    raise SystemExit("RISC-V32 spinup must be identity-mapped without an illegal-instruction trap")
if "map_pages(pagemap, 0, 0, VMM_FLAG_WRITE, 0x100000000)" not in source:
    raise SystemExit("RISC-V32 page tables must identity-map MMIO before kernel mappings")

vmm = Path("common/mm/vmm.c").read_text()
required_descriptors = (
    r"#define\s+PT_FLAG_SECTION\s+\(\(uint32_t\)1\s*<<\s*1\)",
    r"#define\s+PT_FLAG_SMALL_XN\s+\(\(uint32_t\)1\s*<<\s*0\)",
    r"#define\s+PT_IS_SECTION\(x\)\s+\(\(\(x\)\s*&\s*3\)\s*==\s*2\)",
    r"#define\s+PT_IS_LARGE\(x\)\s+PT_IS_SECTION\(x\)",
)
if any(re.search(descriptor, vmm) is None for descriptor in required_descriptors):
    raise SystemExit("ARMv7 section/small-page descriptors have invalid type or XN bits")

riscv = Path("common/sys/cpu_riscv.c").read_text()
if not re.search(
    r'#if __riscv_xlen == 32\s+'
    r'if \(strncasecmp\(bsp_hart->isa_string, "rv32i", 5\)\s+'
    r'&& strncasecmp\(bsp_hart->isa_string, "rv32g", 5\)\)',
    riscv,
):
    raise SystemExit("RISC-V32 must accept rv32i and rv32g base ISA strings")
PY
./configure \
    --enable-uefi-arm \
    --enable-uefi-riscv32 \
    --enable-uefi-cd \
    CC=clang \
    LD_FOR_TARGET=ld.lld \
    OBJCOPY_FOR_TARGET="$(find_llvm_tool objcopy)" \
    OBJDUMP_FOR_TARGET="$(find_llvm_tool objdump)" \
    READELF_FOR_TARGET="$(find_llvm_tool readelf)"
make -j"$(nproc)" limine-uefi-arm limine-uefi-riscv32
make -j"$(nproc)" limine-uefi-cd

arm_info="$(file bin/BOOTARM.EFI)"
riscv32_info="$(file bin/BOOTRISCV32.EFI)"
printf '%s\n' "$arm_info" | grep -Eq 'PE32 executable.*ARM'
printf '%s\n' "$riscv32_info" | grep -Eq 'PE32 executable.*RISC-V 32-bit'
mcopy -i bin/limine-uefi-cd.bin ::/EFI/BOOT/BOOTARM.EFI "$tmp_dir/BOOTARM.EFI"
mcopy -i bin/limine-uefi-cd.bin ::/EFI/BOOT/BOOTRISCV32.EFI "$tmp_dir/BOOTRISCV32.EFI"
cmp bin/BOOTARM.EFI "$tmp_dir/BOOTARM.EFI"
cmp bin/BOOTRISCV32.EFI "$tmp_dir/BOOTRISCV32.EFI"
printf '%s\n' "$arm_info"
printf '%s\n' "$riscv32_info"
printf 'Both 32-bit EFI loaders are present in bin/limine-uefi-cd.bin\n'
