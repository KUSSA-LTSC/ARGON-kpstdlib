; kp_joker.asm

; Copyright (c) 2026-8086 KUSSA. All rights reserved.

%include 'kpstddef.inc'

section .code

; 加载64位从内存
kp_lodq:
    mov rax, [rcx]
    ret

; （指针，数值）
; 存入64位到内存
; 没有返回值
kp_stoq:
    mov [rcx], rdx
    ret

; 无视风险的加法
kp_add:
kp_ptradd:
    lea rax, [rcx+rdx]
    ret

; 参数传递的呼叫
; （函数地址，参数字节数，栈参数）
kp_portal:
    cld
    test rdx, rdx
    jz   .noargs

    test rdx, 0x7
    jnz  .fatal

    cmp rdx, 32
    jbe .fastcall

    push rsi
    push rdi
    prbp

    test rdx, 0x8
    jz   .even
    ; 对齐的填充
    push rax

.even:

    sub rsp, rdx
    mov rsi, r8
    mov rdi, rsp
    
    mov r10, rcx
    mov r11, r8

    mov rcx, rdx

    rep movsb

    mov  rcx, [r11]
    mov  rdx, [r11+8]
    mov  r8,  [r11+16]
    mov  r9,  [r11+24]
    call r10
    pdod
    pop  rdi
    pop  rsi
    ret

.fastcall:

    adod

    mov r10, rcx
    mov r11, r8
    mov rax, rdx

    shadow

    mov rcx, [r11]
    cmp rax, 8
    je  .a1
    cmp rax, 16
    je  .a2
    mov rdx, [r11+8]
    cmp rax, 24
    je  .a3
    jmp .a4

.a1:
    call r10
    pdod
    ret

.a2:
    mov  rdx, [r11+8]
    call r10
    pdod
    ret

.a3:
    mov  r8, [r11+16]
    call r10
    pdod
    ret

.a4:
    mov  r8, [r11+16]
    mov  r9, [r11+24]
    call r10
    pdod
    ret


.noargs:
    adod
    shadow
    call rcx
    pdod
    ret

; 参数字节数错误直接崩溃
.fatal:
    mov [abs 0x00], rax