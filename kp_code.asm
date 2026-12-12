; kp_code.asm

; Copyright (c) 2026-8086 KUSSA. All rights reserved.

bits    64
default rel

%include 'kpstdmac.inc'

section k1 code

;utf8解码单字符，内部函数
;默认已经设置好了rsi
;rax=0失败，成功返回字符码点
;破坏rax，rdx
;自动减少rcx
k1_code_utf8_single_byte_decode_inside_2611:
; kp_text_utf8_single_symbol_decode_inside:

    xor eax, eax
    xor edx, edx
    mov r10, rsi

    lodsb

    bt ax, 7
    
    jc  .notascii
    ;ascii字符直接出
    dec rcx
    ret

.notascii:


    bt  ax, 6
    jnc .broken ;如果是10开头说明是断的

    bt  ax, 5
    ;如果是110开头说明是2字节
    jnc .word

    bt  ax, 4
    ;如果是1110开头说明是3字节
    jnc .tri

    ;好像utf8最高只有4字节，所以直接进主分支
    jmp .double

;2字节
.word:

    sub rcx, 2
    js  .werr
    ;先处理第一个字节
    mov dl,  al ;110XXXXX
    and dl,  31 ; 0b11111
    shl dx,  6
    lodsb
    bt  ax,  7
    jnc .fail
    bt  ax,  6
    jc  .fail
    and al,  63
    or  ax,  dx
    jmp .check
    
;3字节
.tri:

    sub rcx, 3
    js  .terr
    mov dl,  al
    and dl,  15
    shl edx, 12
    lodsb
    bt  ax,  7
    jnc .fail
    bt  ax,  6
    jc  .fail
    and al,  63
    shl ax,  6
    or  edx, eax
    lodsb
    bt  ax,  7
    jnc .fail
    bt  ax,  6
    jc  .fail
    and ax,  63
    or  eax, edx
    jmp .check

;4字节
.double:

    sub rcx, 4
    js  .derr
    mov dl,  al
    and dl,  7
    shl edx, 18
    lodsb
    bt  ax,  7
    jnc .fail
    bt  ax,  6
    jc  .fail
    and al,  63
    shl eax, 12
    or  edx, eax
    xor eax, eax
    lodsb
    bt  ax,  7
    jnc .fail
    bt  ax,  6
    jc  .fail
    and al,  63
    shl ax,  6
    or  dx,  ax
    lodsb
    bt  ax,  7
    jnc .fail
    bt  ax,  6
    jc  .fail
    and ax,  63
    or  eax, edx

.check:
;rax是已经解码的

    test rax, rax
    jz   .fail

    cmp rax, 0x10FFFF
    ja  .fail

    cmp rax, 0xD800
    jb  .normalexit
    cmp rax, 0xE000
    jb  .fail

.normalexit:
    ret

.fail:
    mov rsi, r10
    ; mov word [r8], 0xFFFF
    xor rax, rax
    ret

.broken:
    dec rsi
    xor eax, eax
    ret

.werr:
    ; sub rsi, 2
    ; xor eax, eax
    ; ret

.terr:
    ; sub rsi, 3
    ; xor eax, eax
    ; ret

.derr:
    ; sub rsi, 4
    ; xor eax, eax
    ; ret

    dec rsi
    xor eax, eax
    ret

;utf8t16le主函数
;（源，源长，目标，目标长）
;源长是负数自动算，目标长必须是源长的2倍及以上
;返回值：错误（空指针，长度不够，字符错误）为0
; 成功返回的是末尾宽字符\0的地址（2026年11月29日）
k1_u8wc_main_2611:
    ;（已经取消）注意：内部函数破坏r10，如果需要用，call子函数前要保存
    ;（已经取消）字符错误：r8指向的word为FFFF

    test rcx, rcx
    jz   .npointer
    test r8,  r8
    jz   .npointer

    test r9, r9
    jz   .npointer

    mov word [r8], 0

    test rdx, rdx
    jz   .nl
    jns  .havestrlen

    push rcx
    push r8
    push r9

    adod

    sub  rsp, 32
    ;写了不用白不用
    call kp_strlen
    ; call kp_sse2_strlen_fastcall_win64
    ; call kp_strlen_fastcall_win64

    pdod

    pop r9
    pop r8
    pop rcx

    mov rdx, rax

.havestrlen:

    test rdx, rdx
    jz   .nl

    lea rax, [rdx+rdx+2]
    cmp rax, r9
    ja  .npointer

.prepare:

    push rsi
    push rdi

    mov rsi, rcx
    mov al,  [rsi+rdx]
    mov rdi, r8
    ; 2026年11月29日
    ; 维护注释：这里是直接检查最后一个字符，如果最后一个字节后面一个字节是10开头，说明长度给错
    ; 让ai检查了一下流程，虽然以前测试过没问题，但是我自己都忘了流程

    bt  ax, 7
    jnc .bthept
    bt  ax, 6
    jnc .error

.bthept:
    cld
    mov  rcx, rdx
    ;rdx应该用不上了
    .main:
    ;现在rcx等于字节数
    call k1_code_utf8_single_byte_decode_inside_2611
    test rax, rax
    jz   .error
    cmp  rax, 0xFFFF
    ja   .pair
    stosw
    test rcx, rcx
    jnz  .main

.exit:
    xor eax, eax
    stosw
    lea rax, [rdi-2]
    pop rdi
    pop rsi
    ret

;代理对
.pair:
    sub  eax, 0x10000
    mov  edx, eax
    shr  eax, 10
    and  edx, 0x3FF
    add  eax, 0xD800
    add  edx, 0xDC00
    stosw
    mov  eax, edx
    stosw
    test rcx, rcx
    jnz  .main
    jmp  .exit

.error:

    pop rdi
    pop rsi

    xor rax, rax

    ret

;空指针，空城计，不够大返回
.npointer:
    xor rax, rax
    ret

.nl:

    mov rax, r8
    ret

; utf16le解码单字符，内部函数
; 默认已经设置好 rsi 和 rdi
; rax = 0 说明失败
; 破坏 rax rdx r10 r11
; 自动变更 rcx rsi rdi
k1_code_utf16le_single_word_decode_inside_2612:

    lodsw

    cmp ax, 0xD800
    jb  .bmp

    cmp ax, 0xE000
    jae .bmp

    cmp ax, 0xDC00
    jae .lowexit

; 剩下都是高代理

    movzx edx, ax
    lodsw
    
    cmp ax, 0xDC00
    jb  .errhigh
    cmp ax, 0xDFFF
    ja  .errhigh

    sub rcx, 2

    and eax, 0x03FF
    and edx, 0x03FF

    shl edx, 10
    lea edx, [edx+eax+0x10000]

    mov r11b, dl
    and r11b, 0x3F
    or  r11b, 0x80
    shr edx,  6
    mov r10b, dl
    and r10b, 0x3F
    or  r10b, 0x80
    shr edx,  6
    mov al,   dl
    and al,   0x3F
    or  al,   0x80
    shr edx,  6
    or  dl,   0xF0

    mov [rdi],   dl
    mov [rdi+1], al
    mov [rdi+2], r10b
    mov [rdi+3], r11b

    add rdi, 4
    ; ax肯定不是 0
    ret



.bmp:

    cmp ax, 0x0080
    jb  .one
    cmp ax, 0x0800
    jb  .two
    
; 三字节

    movzx edx,  ax
    mov   r10b, al
    and   r10b, 0x3F
    or    r10b, 0x80
    shr   edx,  6
    and   edx,  0x3F
    or    dl,   0x80
    shr   ax,   12
    and   ax,   0x0F
    or    al,   0xE0
    stosb
    mov   al,   dl
    stosb
    mov   al,   r10b
    stosb
    dec   rcx
    ret

.one:

    stosb
    dec rcx
    ret

.two:

    movzx edx, ax
    and   dx,  0x3F
    or    dl,  0x80
    shr   ax,  6
    or    ax,  0xC0
    stosb
    mov   ax,  dx
    stosb
    dec   rcx
    ret 

.errhigh:

    sub rsi, 2

.lowexit:

    sub rsi, 2
    xor eax, eax
    ret

; utf16let8主函数
;（源，字符数，目标，目标长字节数）
;源长是负数自动算，目标长必须是源长的2倍及以上
;返回值：错误（空指针，长度不够，字符错误）为0
; 成功返回的是末尾字节\0的地址
k1_wcu8_main_2612:

    test rcx, rcx
    jz   .nullpointer
    test r8,  r8
    jz   .nullpointer

    test r9, r9
    jz   .nullpointer

    mov byte [r8], 0

    test rdx, rdx
    jz   .nl
    jns  .havestrlen

    push rcx
    push r8
    push r9

    adod
    shadow
    call kp_wcslen
    pdod

    pop r9
    pop r8
    pop rcx

    mov rdx, rax

.havestrlen:

    test rdx, rdx
    jz   .nl

    lea rax, [rdx+rdx*2+1]
    cmp rax, r9
    ja  .nullpointer

    mov ax, [rcx+rdx*2-2]
    and ax, 0b1111110000000000
    cmp ax, 0b1101100000000000
    je  .nullpointer

    push rsi
    push rdi

    cld

    mov rsi, rcx
    mov rdi, r8

    mov rcx, rdx
    xor eax, eax

.main:

    call k1_code_utf16le_single_word_decode_inside_2612
    test rax, rax
    jz   .error
    test rcx, rcx

jnz .main

    mov byte [rdi], 0
    
    mov rax, rdi
    pop rdi
    pop rsi
    ret

.error:

    pop rdi
    pop rsi

.nullpointer:

    xor eax, eax
    ret

.nl:

    mov rax, r8
    ret
