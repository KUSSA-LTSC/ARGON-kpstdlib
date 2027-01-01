; kp_stdwcs.asm

; Copyright (c) 2026-8086 KUSSA. All rights reserved.

bits    64
default rel

%include 'kpstdmac.inc'

section k1 code

; 返回字符数
; rcx = src
k1_wcslen_2612:

    xor ax, ax

    push rdi
    mov  rdi, rcx
    mov  rcx, -1

    cld

    repne scasw
    
    not rcx
    dec rcx
    
    mov rax, rcx
    pop rdi
    ret



;查找第一个字符，返回（索引+1），如果查找的字符是\0则返回wcslen
;（留空，源，源码元数，单宽字符）
;长度给负数自动算，但是要保证0结尾，返回0表示没找到
k1_wcschr_2701:

    test rdx, rdx
    jz   .np

    mov  rcx, rdx
    test r9w, r9w
    ;来都来了
    jz   kp_wcslen

    test r8, r8
    jz   .np
    jns  .havelen
    
    push rcx
    push rdx
    push r9

    sub rsp, 32

    call kp_wcslen
    mov  r8, rax

    add rsp, 32

    pop r9
    pop rdx
    pop rcx

.havelen:

    mov rcx, r8
    mov ax,  r9w
    mov r9,  rdx

    push rdi
    mov  rdi, rdx

    repne scasw
    jne .nf

    lea rax, [rdi]
    sub rax, r9
    shr rax, 1

    pop rdi
    ret

.nf:
    pop rdi
.np:
    xor rax, rax
    ret





section k7 code
k7_wcslen_2612:

    ; 不对齐只能走 k1 版本
    bt cx, 0
    jc k1_wcslen_2612
    
    vpxor xmm1,xmm1,xmm1
    mov       rax, rcx
    mov       rdx, rcx
    and       rdx, -32
    vpcmpeqw  ymm0,ymm1,[rdx]
    vpmovmskb r8d, ymm0
    sub       rcx, rdx
    shr       r8d, cl
    test      r8d, r8d
    jnz       .found
    add       rdx, 32

.beforeavx:

    test      dl,  127
    je        .avxloop
    vpcmpeqw ymm0, ymm1, [rdx]
    vpmovmskb r8d, ymm0
    test      r8d, r8d
    jnz       .end
    add       rdx, 32
    jmp       .beforeavx

    align 32
.avxloop:
    vmovdqa   ymm2, [rdx]
    vpminuw ymm3, ymm2, [rdx+32]
    vmovdqa   ymm4, [rdx+64]
    vpminuw ymm5, ymm4, [rdx+96]
    vpminuw ymm0, ymm3, ymm5
    vpcmpeqw ymm0, ymm0, ymm1
    vpmovmskb r8d,  ymm0
    add       rdx,  128
    test      r8d,  r8d
    jz        .avxloop
    sub       rdx,  128

.avxfound:
    vpcmpeqw ymm2, ymm1, [rdx]
    vpcmpeqw ymm3, ymm1, [rdx+32]
    vpmovmskb r8d, ymm2
    vpmovmskb r9d, ymm3
    shl       r9,  32
    or        r8,  r9
    test      r8,  r8
    jnz       .end
    vpcmpeqw ymm4, ymm1, [rdx+64]
    vpcmpeqw ymm5, ymm1, [rdx+96]
    vpmovmskb r8d, ymm4
    vpmovmskb r9d, ymm5
    shl       r9,  32
    or        r8,  r9
    add       rdx, 64
.end:
    vzeroupper
    sub rdx, rax
    bsf rax, r8
    add rax, rdx
    shr rax, 1
    ret
.found:
    vzeroupper
    bsf eax, r8d
    shr eax, 1
    ret