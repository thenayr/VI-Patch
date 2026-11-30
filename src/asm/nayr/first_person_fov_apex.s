.intel_syntax noprefix
.text
fov_cave_start:
    sub rsp, 8
    call frame_clone
    add rsp, 8
    mov rax, qword ptr [rip + vm_slot]
    test rax, rax
    jz 1f
    cmp dword ptr [rax + 0x98], 2
    jne 1f
    mov eax, 0x3fc61009
    vmovd xmm0, eax
    vmulss xmm0, xmm0, dword ptr [rip + render_fov]
    vmovss xmm1, dword ptr [rip + render_fov + 0x10]
    mov eax, 0x3e4ccccd
    vmovd xmm2, eax
    vsubss xmm1, xmm1, xmm2
    mov eax, 0x3f44ec4f
    vmovd xmm2, eax
    vmulss xmm1, xmm1, xmm2
    vxorps xmm2, xmm2, xmm2
    vmaxss xmm1, xmm1, xmm2
    mov eax, 0x3f800000
    vmovd xmm2, eax
    vminss xmm1, xmm1, xmm2
    mov eax, 0x42b1620b
    vmovd xmm2, eax
    vmulss xmm1, xmm1, xmm2
    vmaxss xmm0, xmm0, xmm1
    vmovss dword ptr [rip + render_fov], xmm0
1:
    ret

# capture stub
.intel_syntax noprefix
.text
    mov qword ptr [rip + vm_slot], rdi
    push rbp
    mov rbp, rsp
    push r15
    jmp vm_update_resume
