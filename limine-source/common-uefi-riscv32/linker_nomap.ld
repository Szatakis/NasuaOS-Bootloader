

OUTPUT_FORMAT(elf32-littleriscv)
ENTRY(_start)
PHDRS
{
    text PT_LOAD FLAGS(0x05);
    rodata PT_LOAD FLAGS(0x04);
    data PT_LOAD FLAGS(0x06);
    dynamic PT_DYNAMIC FLAGS(0x06);
}
SECTIONS
{
    . = 0;
    picoefi_image_base = ABSOLUTE(.);
    picoefi_image_size = ABSOLUTE(picoefi_image_end - picoefi_image_base);
    .text : {
        KEEP(*(.pe_header))
        . = ALIGN(0x1000);
        picoefi_text_start = ABSOLUTE(.);
        *(.text .text.*)
    } :text
    . = ALIGN(0x1000);
    picoefi_text_end = ABSOLUTE(.);
    picoefi_text_size = ABSOLUTE(picoefi_text_end - picoefi_text_start);
    .rodata : {
        picoefi_reloc_start = ABSOLUTE(.);
        *(.dummy_reloc)
        . = ALIGN(0x1000);
        picoefi_reloc_end = ABSOLUTE(.);
        picoefi_reloc_size = ABSOLUTE(picoefi_reloc_end - picoefi_reloc_start);
        picoefi_rodata_start = ABSOLUTE(.);
        *(.rodata .rodata.*)
        *(.srodata .srodata.*)
        *(.sdata2 .sdata2.*)
   full_map = .;
    } :rodata
    .gnu.hash : {
        *(.gnu.hash)
    } :rodata
    .dynsym : {
        *(.dynsym)
    } :rodata
    .dynstr : {
        *(.dynstr)
    } :rodata
    .rela.dyn : {
        *(.rela.*)
    } :rodata
    .relr.dyn : {
        *(.relr.dyn)
    } :rodata
    . = ALIGN(0x1000);
    . += (. == picoefi_rodata_start) * 0x1000;
    picoefi_rodata_end = ABSOLUTE(.);
    picoefi_rodata_size = ABSOLUTE(picoefi_rodata_end - picoefi_rodata_start);
    .dynamic : {
        picoefi_data_start = ABSOLUTE(.);
        *(.dynamic)
    } :data :dynamic
    .got : {
        *(.got)
    } :data
    .got.plt : {
        *(.got.plt)
    } :data
    .picoefi_init_array : {
        KEEP(*(.picoefi_init_array_start))
        KEEP(*(SORT(.init_array.?)))
        KEEP(*(SORT(.init_array.??)))
        KEEP(*(SORT(.init_array.???)))
        KEEP(*(SORT(.init_array.????)))
        KEEP(*(SORT(.init_array.?????)))
        KEEP(*(.init_array.*))
        KEEP(*(.init_array))
        KEEP(*(.picoefi_init_array_end))
    } :data
    .picoefi_ctors : {
        KEEP(*(.picoefi_ctors_start))
        KEEP(*(.ctors))
        KEEP(*(SORT(.ctors.*)))
        KEEP(*(.picoefi_ctors_end))
    } :data
    .no_unwind : {
        *(.no_unwind)
    } :data
    .data : {
   data_begin = .;
        *(.data .data.*)
        *(.sdata .sdata.*)
    } :data
    .pad : {
        BYTE(0)
        . = ALIGN(0x1000);
        picoefi_data_rawend = ABSOLUTE(.);
    } :data
    picoefi_data_rawsize = ABSOLUTE(picoefi_data_rawend - picoefi_data_start);
    picoefi_initialized_data_size = ABSOLUTE(picoefi_reloc_size +
        picoefi_rodata_size + picoefi_data_rawsize);
    .bss : {
        picoefi_bss_start = ABSOLUTE(.);
        *(.bss .bss.*)
        *(.sbss .sbss.*)
        *(COMMON)
   data_end = .;
    } :data
    ASSERT(picoefi_bss_start == picoefi_data_rawend,
        ".bss does not follow the padding")
    picoefi_bss_end = ABSOLUTE(ALIGN(0x1000));
    picoefi_bss_size = ABSOLUTE(picoefi_bss_end - picoefi_bss_start);
    picoefi_data_end = ABSOLUTE(ALIGN(0x1000));
    picoefi_data_size = ABSOLUTE(picoefi_data_end - picoefi_data_start);
    picoefi_image_end = ABSOLUTE(ALIGN(0x1000));
    /DISCARD/ : {
        *(.eh_frame*)
        *(.note .note.*)
        *(.interp)
        *(.riscv.attributes)
    }
}

