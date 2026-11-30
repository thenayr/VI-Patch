# Weather cycle + menu cave, PPSA38500 01.002.001, PatchVer 2.1. Assembled at 0x0936a000 (XML address).
# Code pages are execute-only (SYSTEM_XO_VIOLATION on data reads), so the menu mailbox is the imm32
# of `mov eax, imm32; ret` at MBOXFN=0x0936a3ef (PS5Upload writes 0x0936a3f0) and the cycle table is code.
# Symbols: ALIASN=0xdb96a54, ALIASP=0xdb96a58, APPLY=0x18f2790, COUNT=0xdb96a00, D10=0xdb96d10, D14=0xdb96d14, D2C=0xdb96d2c, D30=0xdb96d30, D34=0xdb96d34, D3C=0xdb96d3c, D44=0xdb96d44, D46=0xdb96d46, D48=0xdb96d48, D50=0xdb96d50, D68=0xdb96d68, D70=0xdb96d70, D78=0xdb96d78, LOCK=0xdb96d4c, LOCKF=0x401050, MBOXFN=0x936a3ef, MTX=0xeab6f10, PADS=0xe463630, TYPES=0xdb96a38, UNLOCKF=0x401000, UPDATE=0x191af20

.intel_syntax noprefix
.text
    push rdi
    push rsi
    push rdx
    push rcx
    push r8
    push r9
    push rbx
    push r12
    push r13
    xor r12d, r12d
    or r13, -1
    # r9d = hash of the currently locked weather type (0 when none)
    xor r9d, r9d
    mov ebx, dword ptr [rip + LOCK]
    test ebx, ebx
    js 1f
    cmp ebx, dword ptr [rip + COUNT]
    jae 1f
    mov rdx, qword ptr [rip + TYPES]
    imul rax, rbx, 0x38
    mov r9d, dword ptr [rdx + rax]
1:  # menu slot written by the PS5Upload cheat: 0 = idle, 1 = normal weather, else weather hash
    call MBOXFN
    mov r8d, eax
    test r8d, r8d
    jz .Lcombo
    cmp r8d, 1
    jne .Lmenu_set
    test ebx, ebx
    js .Ldone
    jmp .Lrelease
.Lmenu_set:
    cmp r8d, r9d
    je .Ldone
    mov edi, r8d
    jmp .Lfind
.Lcombo:
    lea rdx, [rip + PADS]
    mov ecx, 4
2:  mov eax, dword ptr [rdx + 0x30]
    and eax, 0x8400
    cmp eax, 0x8400
    jne 3f
    mov eax, dword ptr [rdx + 0x34]
    and eax, 0x8400
    cmp eax, 0x8400
    je 3f
    or dword ptr [rdx + 0x34], 0x8400
    jmp .Lcycle
3:  add rdx, 0x5c0
    dec ecx
    jnz 2b
    jmp .Ldone
.Lcycle:
    xor ecx, ecx
4:  call .Lentry
    cmp eax, r9d
    je 5f
    inc ecx
    cmp ecx, 31
    jb 4b
    xor ecx, ecx
    call .Lentry
    mov edi, eax
    jmp .Lfind
5:  inc ecx
    cmp ecx, 31
    jae .Lrelease
    call .Lentry
    mov edi, eax
    jmp .Lfind
.Lentry:  # eax = cycle_table[ecx]: code pages are execute-only, so the table is code
    lea rax, [rip + .Lcycle_table]
    lea rax, [rax + rcx*8]
    jmp rax
.Lfind:
    # name alias table, as SET_WEATHER_TYPE_NOW_PERSIST does
    mov ecx, dword ptr [rip + ALIASN]
    test ecx, ecx
    jz 7f
    mov rdx, qword ptr [rip + ALIASP]
6:  cmp dword ptr [rdx], edi
    jne 8f
    mov edi, dword ptr [rdx + 4]
8:  add rdx, 8
    dec ecx
    jnz 6b
7:  mov ecx, dword ptr [rip + COUNT]
    mov rdx, qword ptr [rip + TYPES]
    xor ebx, ebx
9:  cmp ebx, ecx
    jae .Ldone
    cmp dword ptr [rdx], edi
    je .Lapply
    add rdx, 0x38
    inc ebx
    jmp 9b
.Lapply:
    lea rdi, [rip + MTX]
    call LOCKF
    mov qword ptr [rip + D68], r13
    mov dword ptr [rip + D78], r12d
    mov qword ptr [rip + D70], r12
    mov dword ptr [rip + D48], r12d
    mov edi, ebx
    xor esi, esi
    call APPLY
    mov dword ptr [rip + D10], ebx
    mov dword ptr [rip + D14], ebx
    mov dword ptr [rip + LOCK], ebx
    mov dword ptr [rip + D3C], r12d
    mov dword ptr [rip + D30], r13d
    mov qword ptr [rip + D34], r12
    mov word ptr [rip + D44], 0x100
    mov byte ptr [rip + D2C], r12b
    jmp .Lunlock
.Lrelease:
    lea rdi, [rip + MTX]
    call LOCKF
    mov dword ptr [rip + LOCK], r13d
    mov dword ptr [rip + D30], r13d
    mov word ptr [rip + D44], 0x100
    mov byte ptr [rip + D50], r12b
    mov qword ptr [rip + D34], r12
    mov qword ptr [rip + D3C], r12
    mov byte ptr [rip + D46], r12b
.Lunlock:
    lea rdi, [rip + MTX]
    call UNLOCKF
.Ldone:
    pop r13
    pop r12
    pop rbx
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi
    jmp UPDATE
    .balign 8, 0xcc
.Lcycle_table:
    mov eax, 0x631a746f   # AM_HighPressure
    ret
    .balign 8, 0xcc
    mov eax, 0x6014de95   # AM_HighPressure_cool
    ret
    .balign 8, 0xcc
    mov eax, 0xcf3a0f21   # AM_Clear
    ret
    .balign 8, 0xcc
    mov eax, 0x8063d721   # AM_Clear_cool
    ret
    .balign 8, 0xcc
    mov eax, 0x57f53c65   # AM_Sunny
    ret
    .balign 8, 0xcc
    mov eax, 0x600eb461   # AM_Misty
    ret
    .balign 8, 0xcc
    mov eax, 0x9b48e592   # AM_PatchyMist
    ret
    .balign 8, 0xcc
    mov eax, 0x9033ff87   # AM_Fog
    ret
    .balign 8, 0xcc
    mov eax, 0x6563ba05   # AM_VeryFoggy
    ret
    .balign 8, 0xcc
    mov eax, 0x4c624f34   # AM_Scattered_Clouds
    ret
    .balign 8, 0xcc
    mov eax, 0x744768b7   # AM_Clouds
    ret
    .balign 8, 0xcc
    mov eax, 0xe606165b   # AM_Mixed
    ret
    .balign 8, 0xcc
    mov eax, 0xa3b49346   # AM_Mixed_Heavy
    ret
    .balign 8, 0xcc
    mov eax, 0xbca2f75c   # AM_Overcast_Bright
    ret
    .balign 8, 0xcc
    mov eax, 0x5ebc0df0   # AM_Overcast
    ret
    .balign 8, 0xcc
    mov eax, 0x1fe6d881   # AM_Haze
    ret
    .balign 8, 0xcc
    mov eax, 0x379a9462   # AM_Haze_Cool
    ret
    .balign 8, 0xcc
    mov eax, 0x5299cda2   # AM_VeryHaze
    ret
    .balign 8, 0xcc
    mov eax, 0xc989b7ca   # AM_HeavyRain
    ret
    .balign 8, 0xcc
    mov eax, 0x2f55e2be   # AM_Rain
    ret
    .balign 8, 0xcc
    mov eax, 0x45fe30ac   # AM_Shower
    ret
    .balign 8, 0xcc
    mov eax, 0x4c70f697   # AM_HeavyShowerA
    ret
    .balign 8, 0xcc
    mov eax, 0x5f161be1   # AM_HeavyShowerB
    ret
    .balign 8, 0xcc
    mov eax, 0x1a537e25   # AM_Drizzle
    ret
    .balign 8, 0xcc
    mov eax, 0x65579a43   # AM_Thunder
    ret
    .balign 8, 0xcc
    mov eax, 0xd3219601   # AM_Thunder_Lightning
    ret
    .balign 8, 0xcc
    mov eax, 0xfa4d667f   # AM_Thunder_Storm
    ret
    .balign 8, 0xcc
    mov eax, 0x06695aa4   # AM_Tropical_Storm
    ret
    .balign 8, 0xcc
    mov eax, 0x03653f47   # AM_Hurricane
    ret
    .balign 8, 0xcc
    mov eax, 0xf54c62ee   # AM_Convection
    ret
    .balign 8, 0xcc
    mov eax, 0xaeb5ce91   # AM_Seafog
    ret
    .balign 8, 0xcc
