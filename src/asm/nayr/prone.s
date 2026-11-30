# Prone (double-tap Circle), PPSA38500 01.002.001, PatchVer 1.1. Assembled at 0x0936be60 (XML address), 167 bytes
# (1.0 sat at 0x0936a600, where ps5-mvfg's launch hook now goes; 0x0936be60..0x0936bfa8 is left free by it and VI-Patch).
# Build: clang --target=x86_64-unknown-none-elf -c prone_cave.s; ld.lld -Ttext=0x936be60 --oformat binary
#   --defsym PADS=0xe463630 --defsym GTIME=0xeb99610 --defsym LASTT=0xebc7ff0 --defsym PREVF=0xebc7ff4 --defsym SUPP=0xebc7fe8
# Hook 0x00f64415 (12 bytes, was `mov bl,1; cmp r15d,2; je 0xf64598`) = e8467a4008 0f8478010000 90
#   -> call cave; je 0xf64598; nop
# Host 0xf642c0 = per-frame on-foot stance toggle (called from player control update 0x7bbf000).
#   r15d/ebx = current stance [r14+0x18] (0 stand, 1 crouch, 2 prone); bl = 1 hard-coded disables the
#   game's own prone branch at 0xf646aa (stand/crouch -> prone, prone -> stand; needs stick idle).
# Cave: Circle (RAGE pad bit 0x20, any of 4 pads at PADS stride 0x5c0, +0x30 = current) pressed twice
#   within 400 ms -> bl = 0 and return with ZF=0 (skips the prone-only bl recompute at 0xf64598).
#   For 700 ms after a trigger the host returns early via its epilogue 0xf6453e, so the delayed crouch
#   events from the taps (action 0x4830a7c7) don't pull the player back up.
# Symbols: PADS=0xe463630, GTIME=0xeb99610 (ms), LASTT=0xebc7ff0, PREVF=0xebc7ff4, SUPP=0xebc7fe8
#   (scratch in the unused page tail after .bss; 0xebc7ff8 belongs to First person FOV).

.intel_syntax noprefix
.text
    push rax
    push rcx
    push rdx
    push rsi
    mov bl, 1
    xor esi, esi
    lea rdx, [rip + PADS]
    mov ecx, 4
1:  or esi, dword ptr [rdx + 0x30]
    add rdx, 0x5c0
    dec ecx
    jnz 1b
    and esi, 0x20
    movzx eax, byte ptr [rip + PREVF]
    mov byte ptr [rip + PREVF], sil
    test esi, esi
    jz 5f
    test eax, eax
    jnz 5f
    mov eax, dword ptr [rip + GTIME]
    mov ecx, eax
    sub ecx, dword ptr [rip + LASTT]
    mov dword ptr [rip + LASTT], eax
    cmp ecx, 400
    ja 5f
    mov bl, 0
    lea ecx, [rax + 700]
    mov dword ptr [rip + SUPP], ecx
    sub eax, 10000
    mov dword ptr [rip + LASTT], eax
5:  test bl, bl
    jz 6f
    mov eax, dword ptr [rip + SUPP]
    sub eax, dword ptr [rip + GTIME]
    jle 6f
    cmp eax, 700
    ja 6f
    pop rsi
    pop rdx
    pop rcx
    pop rax
    mov qword ptr [rsp], 0xf6453e
    ret
6:  pop rsi
    pop rdx
    pop rcx
    pop rax
    test bl, bl
    jz 4f
    cmp r15d, 2
    ret
4:  test rsp, rsp
    ret
