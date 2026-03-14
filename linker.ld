/* Q+ Kernel Linker Script */
/* Linker script for Q+ kernel targeting x86_64 */

ENTRY(kernel_main)

/* Define the memory layout */
SECTIONS
{
    /* Kernel starts at 1MB */
    . = 1M;
    
    /* Multiboot header */
    .multiboot :
    {
        KEEP(*(.multiboot_header))
        . = ALIGN(4K);
    }
    
    /* Code section */
    .text :
    {
        *(.text)
        *(.text.*)
        . = ALIGN(4K);
    }
    
    /* Read-only data */
    .rodata :
    {
        *(.rodata)
        *(.rodata.*)
        . = ALIGN(4K);
    }
    
    /* Data section */
    .data :
    {
        *(.data)
        *(.data.*)
        . = ALIGN(4K);
    }
    
    /* BSS section */
    .bss :
    {
        __bss_start = .;
        *(.bss)
        *(.bss.*)
        *(COMMON)
        __bss_end = .;
        . = ALIGN(4K);
    }
    
    /* Stack */
    .stack :
    {
        __stack_start = .;
        . = . + 64K; /* 64KB stack */
        __stack_end = .;
        . = ALIGN(4K);
    }
    
    /* Heap */
    .heap :
    {
        __heap_start = .;
        . = . + 1M; /* 1MB initial heap */
        __heap_end = .;
        . = ALIGN(4K);
    }
    
    /* End of kernel */
    __kernel_end = .;
}

/* Define symbols for memory management */
__kernel_size = __kernel_end - 1M;
__kernel_text_start = ADDR(.text);
__kernel_text_end = ADDR(.text) + SIZEOF(.text);
__kernel_data_start = ADDR(.data);
__kernel_data_end = ADDR(.data) + SIZEOF(.data);
__kernel_bss_start = __bss_start;
__kernel_bss_end = __bss_end;
