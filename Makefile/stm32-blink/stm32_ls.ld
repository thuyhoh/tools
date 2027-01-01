ENTRY(Reset_Handler)

MEMORY
{
    FLASH (rx)  : ORIGIN = 0x08000000, LENGTH = 64K
    RAM   (rwx) : ORIGIN = 0x20000000, LENGTH = 20K
}

/* Đỉnh stack đặt ở cuối RAM (Cortex-M stack giảm dần) */
_estack = ORIGIN(RAM) + LENGTH(RAM);

SECTIONS
{
    /* Code và hằng số nằm trong FLASH */
    .text :
    {
        KEEP(*(.isr_vector))   /* Vector table phải nằm đầu Flash */
        *(.text)
        *(.text*)
        *(.rodata)
        *(.rodata*)
        . = ALIGN(4);
        _etext = .;            /* Địa chỉ kết thúc .text trong Flash */
    } > FLASH

    /* Biến toàn cục có giá trị khởi tạo: lưu LMA ở Flash, chạy VMA ở RAM */
    .data :
    {
        . = ALIGN(4);
        _sdata = .;
        *(.data)
        *(.data*)
        . = ALIGN(4);
        _edata = .;
    } > RAM AT> FLASH

    _sidata = LOADADDR(.data); /* Địa chỉ nguồn của .data trong Flash */

    /* Biến toàn cục/static không khởi tạo (cần zero-init) */
    .bss :
    {
        . = ALIGN(4);
        _sbss = .;
        *(.bss)
        *(.bss*)
        *(COMMON)
        . = ALIGN(4);
        _ebss = .;
    } > RAM

    /DISCARD/ :
    {
        *(.ARM.attributes)
    }
}