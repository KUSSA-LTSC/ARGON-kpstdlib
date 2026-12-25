; kp_joker.asm

; Copyright (c) 2026-8086 KUSSA. All rights reserved.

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