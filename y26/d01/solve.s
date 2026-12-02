#include <sys/syscall.h>

.global _start
.align 2

_start:
    mov x0, #1
    adr x1, msg
    mov x2, #6
    mov x16, #SYS_write
    svc #0x80
    mov x0, #0
    mov x16, #1         // exit
    svc #0x80

msg: .ascii "hello\n"
