; kp_text.asm

; Copyright (c) 2026-8086 KUSSA. All rights reserved.

bits    64
default rel

%include 'kpstdmac.inc'

section .data

align   16
; 神人 atoh 查表，0xFF 表示非法
atoh_xlatable:

    times 48  db 0xFF                ; 0x00-0x2F 非法区
    db           0,1,2,3,4,5,6,7,8,9 ; 0x30-0x39 '0'-'9'
    times 7   db 0xFF                ; 0x3A-0x40 总之不合法
    db           10,11,12,13,14,15   ; 0x41-0x46 'A'-'F'
    times 26  db 0xFF                ; 0x47-0x60 总之不合法
    db           10,11,12,13,14,15   ; 0x61-0x66 'a'-'f'
    times 153 db 0xFF                ; 0x67-0xFF 非法区

; 神人 atoi 查表，0xFF 表示非法
atou_xlatable:

    times 48  db 0xFF                          ; 0x00-0x2F 非法区
    db           0,1,2,3,4,5,6,7,8,9           ; 0x30-0x39 '0'-'9'
    times 7   db 0xFF                          ; 0x3A-0x40 总之不合法
    db           0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x41-0x46 'A'-'F'
    times 26  db 0xFF                          ; 0x47-0x60 总之不合法
    db           0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x61-0x66 'a'-'f'
    times 153 db 0xFF                          ; 0x67-0xFF 非法区

section k1 code

; 打印数字
;（数字，目标）
; 目标剩余长度至少22字节
; 2026年12月11日：现在返回末尾指针，不要改返回值
k1_itoa_2611:

    mov rax, rcx
    mov r8,  rdx

    push rdi
    xor  rdi,       rdi
    or   rax,       rax ;检查负数
    jns  .isnotnegative ;不是负数就跳过
    mov  byte [r8], 45  ;负数符号的ASCII
    
    inc rdi
    neg rax ;负数转正

;不是负数走这里
.isnotnegative:
    push rsi
    push rcx
    push rdx
    push rbx
    mov  rbx, 10
    xor  rcx, rcx
;除法循环
.divlop:
    inc  rcx
    xor  rdx, rdx
    div  rbx
    push rdx
    test rax, rax
    jz   .preprt
    jmp  .divlop
;打印准备
.preprt:
    mov rbx, r8
;写数字循环
.loopofrewrite:
    pop rdx
    add rdx,       48
    mov [rbx+rdi], dl
    inc rdi
    dec rcx
    jnz .loopofrewrite

    mov byte [rbx+rdi], 0

    ; mov rax, r8
    ;返回地址
    lea rax, [rbx+rdi]

    pop rbx
    pop rdx
    pop rcx
    pop rsi
    pop rdi

    ret


; 打印无符号数字
;（数字，目标）
; 目标剩余长度至少22字节
; 2026年12月11日：现在返回末尾指针，不要改返回值
k1_utoa_2611:

    mov rax, rcx
    mov r8,  rdx

    push rdi
    xor  rdi, rdi
    ; or   rax,       rax ;检查负数
    ; jns  .isnotnegative ;不是负数就跳过
    ; mov  byte [r8], 45  ;负数符号的ASCII
    
    ; inc rdi
    ; neg rax ;负数转正

;不是负数走这里
.isnotnegative:
    push rsi
    push rcx
    push rdx
    push rbx
    mov  rbx, 10
    xor  rcx, rcx
;除法循环
.divlop:
    inc  rcx
    xor  rdx, rdx
    div  rbx
    push rdx
    test rax, rax
    jz   .preprt
    jmp  .divlop
;打印准备
.preprt:
    mov rbx, r8
;写数字循环
.loopofrewrite:
    pop rdx
    add rdx,       48
    mov [rbx+rdi], dl
    inc rdi
    dec rcx
    jnz .loopofrewrite

    mov byte [rbx+rdi], 0

    ; mov rax, r8
    ;返回地址
    lea rax, [rbx+rdi]
    ; 返回末尾

    pop rbx
    pop rdx
    pop rcx
    pop rsi
    pop rdi

    ret


; 把字符变成无符号数字
; 按照无符号解析，不允许负号
; 不检查空指针
; （文本，长度）
; 长度给负数的话，自动算，但是后果自负
; 长度给 0的话自动访问[0x00000000]崩溃
; 长度太长的话自动访问[0x00000000]崩溃
k1_atou_2611:

    prbp

    test rdx, rdx
    jz   .panic
    jns  .havelen

    push rcx
    ; kall kp_strlen, rcx
    call kp_strlen
    pop  rcx

    mov  rdx, rax
    test rdx, rdx
    jz   .panic

.havelen:

    cmp rdx, 20
    ja  .panic

    ; 先检查合法性
    push rbx
    push rcx
    mov  r8,  rcx
    lea  rbx, [atou_xlatable]
    mov  ecx, edx
    xor  eax, eax

.checkloop:

    mov al, [r8]
    xlat
    cmp al, 0xFF
    je  .panic
    inc r8
    
loop .checkloop
    
    ; 恢复r8
    mov r8, [rsp]

    cmp  rdx, 20
    jb   .goahead
    call .limit

db '18446744073709551615' ;2^64-1

.limit:
    pop r10
    mov ecx, edx
    mov r11, r8

.liloop:

    xor eax, eax
    mov al,  [r11]
    cmp al,  [r10]
    ja  .panic
    jb  .goahead
    inc r11
    inc r10

loop .liloop

.goahead:

    mov ecx, edx
    xor edx, edx
    xor eax, eax
    xor r10, r10
    mov r11, 10

.calcloop:

    mov al, [r8]

    xlat

    lea r9,  [r10*2]
    lea r10, [r10*8]
    add r9,  r10
    lea r10, [r9+rax]

    inc r8

loop .calcloop

    mov rax, r10
    pop rcx
    pop rbx

    pdod

    ret
    
.panic:

    mov [abs 0x00], rax



; atou 的提前检查
; 只能根据返回 0来判断失败！
; （文本，长度）
; 按照无符号解析，不允许负号
; 不检查空指针
; 长度给负数的话，  自动算，但是后果自负
; 长度给 0的话算失败
k1_chks_atou_2611:

    test rdx, rdx
    jz   .np
    jns  .havelen

    push rcx
    adod
    shadow
    call kp_strlen
    pdod
    pop  rcx
    
    mov rdx, rax

.havelen:

    cmp  rdx, 20
    ja   .np
    test rdx, rdx
    jz   .np
    
    mov r8,  rcx
    mov rcx, rdx
    lea r9,  [atou_xlatable]

    xor eax, eax
    mov r11, r8

.chkloop:

    mov al, [r8]
    mov al, [r9+rax]
    cmp al, 0xFF
    je  .np
    inc r8

loop .chkloop

    cmp rdx, 20
    jne .goahead

    call .limit

db '18446744073709551615'

.limit:

    pop r10
    mov r8,  r11
    mov ecx, edx

.limitloop:

    mov al, [r8]
    cmp al, [r10]
    jb  .goahead
    ja  .np
    inc r8
    inc r10

loop .limitloop

.goahead:

    mov eax, 1
    ret

.np:

    xor eax, eax
    ret

; 把字符变成有符号数字
; 支持 '+' 和 '-' 前缀，不允许其他符号
; 不检查空指针
; （文本，长度）
; 长度给负数的话，自动算，但是后果自负
; 长度给 0 或者非法字符会崩溃
; 调用前必须保证文本绝对合法，建议配合 kp_chks_atoi 使用
; 返回解析后的有符号数字
k1_atoi_2611:
    
    test rdx, rdx
    jz   .panic
    jns  .havelen

    push rcx
    adod
    shadow
    call kp_strlen
    pdod
    pop  rcx
    mov  rdx, rax



.havelen:

    test rdx, rdx
    jz   .panic

    cmp rdx, 21
    ja  .panic

    cmp byte [rcx], ('+')
    je  .positive

    cmp byte [rcx], ('-')
    je  .negative

    jmp .default

.positive:

    inc rcx
    dec rdx

.default:

    adod
    shadow
    call kp_atou
    pdod
    bt   rax, 63
    jc   .panic
    ret

.negative:

    adod
    shadow
    inc  rcx
    dec  rdx
    call kp_atou
    mov  rdx, 0x8000000000000000
    cmp  rax, rdx
    ja   .panic
    neg  rax
    pdod
    ret

.panic:
    xor eax,   eax
    mov [rax], rsp


; atoi 的提前检查
; 只能根据返回 0 来判断失败！
; （文本，长度）
; 按照有符号解析，允许 '+' 和 '-' 前缀
; 不检查空指针
; 长度给负数的话，自动算，但是后果自负
; 长度给 0 或者超出 INT64 范围算失败
k1_chks_atoi_2611:

    prbp

    cmp byte [rcx], ('+')
    je  .positive

    cmp byte [rcx], ('-')
    je  .negative

    jmp .default

.positive:

    inc rcx
    dec rdx

.default:

    test rdx, rdx
    jz   .error
    jns  .phavelen

    push rcx
    adod
    shadow
    call kp_strlen
    pdod
    pop  rcx
    mov  rdx, rax

.phavelen:

    test rdx, rdx
    jz   .error

    cmp  rdx, 19
    ja   .error
    jne  .sp19
    mov  r11, 19
    mov  r8,  rcx
    call .pt19

db '9223372036854775807'

.pt19:

    pop r9
    xor eax, eax

.pt19lp:

    mov al, [r8]
    cmp al, [r9]

    ja  .error
    jb  .sp19
    inc r8
    inc r9

    dec r11
    jnz .pt19lp

.sp19:

    adod
    shadow
    call kp_chks_atou
    pdod
    test rax, rax
    jz   .error

    pdod
    ret

.negative:

    inc rcx
    dec rdx

    test rdx, rdx
    jz   .error
    jns  .nhavelen

    push rcx
    adod
    shadow
    call kp_strlen
    pdod
    pop  rcx
    mov  rdx, rax

.nhavelen:

    test rdx, rdx
    jz   .error

    cmp  rdx, 19
    ja   .error
    jne  .sn19
    mov  r11, 19
    mov  r8,  rcx
    call .nt19

db '9223372036854775808'

.nt19:

    pop r9
    xor eax, eax

.nt19lp:

    mov al, [r8]
    cmp al, [r9]

    ja  .error
    jb  .sn19
    inc r8
    inc r9

    dec r11
    jnz .nt19lp

.sn19:

    adod
    shadow
    call kp_chks_atou
    pdod
    test rax, rax
    jz   .error

    pdod
    ret

.error:

    pdod
    xor eax, eax
    ret

; 子函数，往字符串的末尾拼接
;末尾拼接字符串，4个参数
;（源，源长，目标起始，目标缓冲区长）
;源长度为负数时候自动算
;返回末尾\0指针，失败返回0
; 往目标末尾追加源
; k1_text_strend_inside_2612:
k1_strend_2612:
; 2026年12月11日：我宣布它不再是内部函数，因为压根用不上，直接导出吧

    test r9, r9
    jz   .error

    test rdx, rdx
    jz   .zerolen
    jns  .havelen

    kpsh rcx, r8, r9
    adod
    shadow
    call kp_strlen
    pdod
    kpop rcx, r8, r9
    mov  rdx, rax

.havelen:

    test rdx, rdx
    jz   .zerolen

    kpsh rcx, rdx, r8, r9
    adod
    shadow
    mov  rcx, r8
    call kp_strlen
    pdod
    kpop rcx, rdx, r8, r9

    add rax, rdx
    cmp rax, r9
    jae .error

    sub rax, rdx
    sub r9,  rax
    lea r8,  [r8 + rax]

    adod
    shadow

    call kp_movsb

    pdod
    mov byte [rax], 0
    ret

.error:

    xor eax, eax
    ret

.zerolen:

    push r8
    adod
    shadow
    mov  rcx, r8
    call kp_strlen
    pdod
    pop  r8
    add  rax, r8
    ret

; streds
; 类似 snpritf
; （源，标志，目标起始，目标缓冲区长）
; 标志目前给 0就行
; 失败返回 0
; $d$s$c$u$$
; 这个函数真的复杂啊，这周先不写完吧，写个注释算了，下周再搞
k1_streds_2612:
    ; 现在优先代码能跑对，可能很久都不会优化这个函数

; 准备阶段

    ; 先行检查
        ; 检查目标缓冲区长度，为 0直接算失败
        ; 检查源字符串的长度，空的直接往目标写个\0并且返回目标指针
        ; 如果源长比目标长度长，算失败，返回 0
        ; 对于先行检查失败的其它退出路径，返回 0
    ; 保存阶段
        ; 【返回地址】
        ; 当 RSP指向返回地址时，直接用一个易失寄存器暂时保存第一个参数指针
        ; 保存四个非易失寄存器
        ; R12,13,14,15
        ; 压入 RBP，方便恢复
        ; 恢复时 RSP被移动到压入的 RBP
        ; 进行五次 POP之后 RET即可
    ; 固定 RBP并开一块内存放变量怕寄存器不够用
        ; 其它的变量用
        ; 
        ; DSTLEN
        ; DST
        ; BITMAP
        ; SRC
        ; 原来 RSI
        ; 原来 RDI
        ; 原来 RBP
        ; 原来 RBX  【现在 RBX指向这里】
    ; 本来这里应该解析标志位，但是实际上先不做

    ; 初始化

        ; 变量划分
            ; R12
            ; 源（退化成源指针）
            ; R13
            ; 源指针
            ; 源长度（退化成源末尾指针）
            ; R14
            ; 源末尾指针
            ; 目标（退化成目标指针）
            ; R15
            ; 目标指针
            ; 目标长度（退化成目标末尾指针）
            ; R11 ?
            ; 目标末尾指针
            ; 栈参数指针

        ; 直接往目标最后一个字节写入\0

; 快速判断：如果字符串中没有 $，直接复制，并返回目标指针

; 主循环（死循环）

    ; 检查阶段
        ; 先检查剩余源长是否为 0，如果是，说明完成，往目标指针写\0并返回目标指针
            ; 计算剩余源长：用源末尾指针减去源指针，如果结果有符号小于等于，则失败标号处理
        ; 计算目标剩余长度，如果小于 2，直接退出失败标号

    ; 检查源指针指向的是否为 $

        ; 美元符号
            ; 两个美元符号  $$
                ; 源指针往后移动 2字节
                ; 目标指针写入一个 $并往后移动 1字节
                ; 结束循环
            ; 无符号数字  $u，也适用于  $d
                ; 从参数指针获取数字，参数指针步进
                ; 在 RBX划分的内存保留区中打印
                ; 检查剩余目标长度：用目标末尾指针减去目标指针再减去数字字符串长度，如果结果有符号小于等于 0，则失败标号
                ; 复制，移动源指针往后移动 2字节，目标指针移动若干
                ; 结束循环
            ; 单个字符  $c
                ; 从参数指针获取字符，参数指针步进
                ; 源指针往后移动 2字节
                ; 往目标中写入一个字符，目标指针步进
                ; 结束循环
            ; 字符串  $s
                ; 从参数指针获取字符，参数指针步进
                ; 检查剩余目标长度：用目标末尾指针减去目标指针再减去字符串长度，如果结果有符号小于等于 0，则失败标号
                ; 复制，移动源指针往后移动 2字节，目标指针移动若干
                ; 结束循环

    ; 源长复制阶段（不是美元符号）
        ; 查找 $，找到之后先记住，要减去 1才能当长度
        ; 计算目标的剩余长度并且和复制长度比较，失败则跳到失败标号
        ; 如果值是 0，说明没找到，直接复制所有剩余的源内容，返回目标末尾
        ; 先用 movsb复制它之前的源内容，并且移动源的指针
        ; 利用 movsb的返回值更新目标指针
        ; 注意：现在源指针指向的是 $
        ; 结束循环

    ; 失败标号（通用失败）
        ; 目前打算先不做报错
        ; 先从 RBX恢复 RSI,RDI,RBP,RBX
        ; PDOD
        ; 五次 POP
        ; XOR EAX, EAX
        ; RET

; 退出阶段

    ; 快速判断
        ; 字符串中没有 $，直接复制，并返回目标指针

    ; 直接返回 0
        ; 目标缓冲长为零，返回 0
        ; 源长比目标长度长，返回 0
    ; 空的源字符串（源长为 0）
        ; 往目标写个\0并且返回目标指针

    ; 主循环退出
        ; 检查剩余源长为 0，往目标指针写\0并返回目标指针
        ; 目标剩余长度，如果小于 2，直接退出失败标号
        ; 没找到 $，直接复制所有剩余的源内容，返回目标指针

    ; 失败标号
        ; 对于非特殊情况的失败，一律如此
    
; 2026年12月11日：不想写这冗长的注释了，直接开干吧

    ; 准备阶段
    cld

    ; 2027年1月2日：空跑算长度
    bt rdx, 0
    jc k1_streds_dryrun_2701

    cmp r9, 1
    jna .prerr
    
    kpsh rcx, rdx, r8, r9
    adod
    shadow
    call kp_strlen
    pdod
    kpop rcx, rdx, r8, r9

    test rax, rax
    jz   .prenul
    cmp  rax, r9
    jae  .prerr

    ; 现在先线性写吧，以后可能再调整顺序，反正性能影响很小
    jmp .sav

    ; 空的源长
    .prenul:
    mov byte [r8], 0
    
    mov rax, r8
    ret

    ; 准备阶段退出
    .prerr:
    xor eax, eax
    ret

    ; 保存阶段
    .sav:
    ; 指向参数
    lea  r11, [rsp+40]
    kpsh r12, r13, r14, r15
    prbp
    ; 返回地址
    ; R12 R13 R14 R15
    ; RBP       【RSP指向这里】
    sub  rsp, 120
    ; 先开大概这么多吧
    push rbx
    mov  rbx, rsp
    
    mov [rbx+8],  rbp
    mov [rbx+16], rdi
    mov [rbx+24], rsi

    ; 目前直接用 rdx来放源长
    mov rdx, rax

    msm rbx, 32, rcx
    msm rbx, 40, rdx
    msm rbx, 48, r8
    msm rbx, 56, r9
    msm rbx, 64, r11

    ; 直接往目标最后一个字节写入\0
    mov byte [r8+r9-1], 0

    ; 快速判断
    ; 注意这里的 rax  还是源  strlen
    adod
    shadow
    mov  r8,  rdx
    mov  rdx, rcx
    mov  r9,  ('$')
    xor  ecx, ecx
    call kp_strchr
    pdod

    lsm rbx, 32, rcx
    mov r12, rcx
    lsm rbx, 40, rdx
    add rdx, rcx
    msm rbx, 40, rdx
    mov r13, rdx
    lsm rbx, 48, r8
    mov r14, r8
    lsm rbx, 56, r9
    lea r9,  [r9+r8-1]
    msm rbx, 56, r9
    mov r15, r9

    test rax, rax
    jnz  .nofast

    ; 快速路径，直接复制
    ; 直接默认有 ermsb
    mov rsi, r12
    sub r13, r12
    mov rcx, r13
    mov rdi, r14
    rep movsb
    msm rbx, 48, rdi
    
    mov byte [rdi], 0
    jmp .succexit

    .nofast:
        ; 留着先不写，备用，直接进主循环
    .main:
        ; 默认 r12-15 就是快照，循环结束写回去
        call .gslen
        test rsi, rsi
        jz   .succexit
        js   .failexit

        call .gdlen
        cmp  rdi, rsi
        jb   .failexit

        ; 接下来判断
        cmp byte [r12], ('$')

        je   .dollar
        ; 没跳就是源长复制阶段（不是美元符号）
        adod
        xor  ecx, ecx
        mov  rdx, r12
        mov  r8,  rsi
        mov  r9,  ('$')
        shadow
        call kp_strchr
        pdod

        test rax, rax
        jz   .lastone
        
        ; 没跳就说明找到了但是第一个不是，先复制中间的
        dec rax
        jz  .main
        mov rsi, r12
        mov rdi, r14
        mov rcx, rax

        rep movsb

        mov r12, rsi
        mov r14, rdi

        mov byte [rdi], 0

        msm rbx, 32, r12
        msm rbx, 48, r14
        ; 现在源是指向 $
        jmp .main

        ; 没有 $了直接复制
        .lastone:
        mov rcx, rsi
        mov rsi, r12
        mov rdi, r14

        rep movsb

        mov r12, rsi
        mov r14, rdi

        mov byte [rdi], 0

        msm rbx, 32, r12
        msm rbx, 48, r14

        jmp .succexit
        
        ; 美元符号
        .dollar:
        cmp byte [r12+1], ('$')
        je  .onedollar
        cmp byte [r12+1], ('u')
        je  .u
        cmp byte [r12+1], ('d')
        je  .d
        cmp byte [r12+1], ('c')
        je  .c
        cmp byte [r12+1], ('s')
        je  .s
        cmp byte [r12+1], ('k')
        je  .k
        cmp byte [r12+1], ('p')
        je  .p
        jmp .unknown

        .onedollar:
        mov byte [r14],   ('$')
        mov byte [r14+1], 0

        add r12, 2
        inc r14
        msm rbx, 32, r12
        msm rbx, 48, r14
        
        jmp .main

        .u:

        lsm rbx, 64, r11
        mov rax, [r11]
        add r11, 8
        msm rbx, 64, r11

        adod
        shadow
        mov  rcx, rax
        lea  rdx, [rbx+96]
        call kp_utoa
        pdod

        sub rax, rbx
        sub rax, 96

        call .gdlen
        cmp  rax, rdi
        ja   .failexit

        mov rcx, rax
        lea rsi, [rbx+96]
        mov rdi, r14

        rep movsb

        mov byte [rdi], 0

        mov r14, rdi
        add r12, 2

        msm rbx, 32, r12
        msm rbx, 48, r14

        jmp .main

        .d:

        lsm rbx, 64, r11
        mov rax, [r11]
        add r11, 8
        msm rbx, 64, r11

        adod
        shadow
        mov  rcx, rax
        lea  rdx, [rbx+96]
        call kp_itoa
        pdod

        sub rax, rbx
        sub rax, 96

        call .gdlen
        cmp  rax, rdi
        ja   .failexit

        mov rcx, rax
        lea rsi, [rbx+96]
        mov rdi, r14

        rep movsb

        mov byte [rdi], 0

        mov r14, rdi
        add r12, 2

        msm rbx, 32, r12
        msm rbx, 48, r14

        jmp .main

        .c:

        lsm rbx, 64, r11
        mov rax, [r11]
        add r11, 8
        msm rbx, 64, r11

        and rax,   0xFF
        add r12,   2
        mov [r14], al
        inc r14

        msm rbx, 32, r12
        msm rbx, 48, r14

        jmp .main

        .s:

        lsm rbx, 64, r11
        mov rsi, [r11]
        ; 注意这里是 rsi
        add r11, 8
        msm rbx, 64, r11

        adod
        mov  rcx, rsi
        shadow
        call kp_strlen
        pdod

        call .gdlen
        cmp  rax, rdi
        ja   .failexit

        mov rcx, rax
        mov rdi, r14

        rep movsb

        mov byte [rdi], 0
        
        add r12, 2
        mov r14, rdi

        msm rbx, 32, r12
        msm rbx, 48, r14

        jmp .main

        .k:

        add r12, 3
        msm rbx, 32, r12
        lsm rbx, 64, r11
        add r11, 8
        msm rbx, 64, r11

        jmp .main

        .p:

        add r12, 2
        msm rbx, 32, r12
        lsm rbx, 64, r11
        mov r11, [r11]
        msm rbx, 64, r11

        jmp .main

        .unknown:

        add r12, 2
        msm rbx, 32, r12
        lsm rbx, 64, r11
        add r11, 8
        msm rbx, 64, r11
        jmp .main


    ; 默认退出
    .succexit:
    lsm rbx, 48, rax
    lsm rbx, 8, rbp
    lsm rbx, 16, rdi
    lsm rbx, 24, rsi
    mov rbx, [rbx]
    
    mov byte [rax], 0

    pdod
    kpop r12, r13, r14, r15
    ret

    ; 默认失败
    .failexit:
    lsm rbx, 8, rbp
    lsm rbx, 16, rdi
    lsm rbx, 24, rsi
    mov rbx, [rbx]
    
    xor eax, eax

    pdod
    kpop r12, r13, r14, r15
    ret

; 子函数区域

    ; 获取源长，破坏 rsi
    .gslen:
        mov rsi, r13
        sub rsi, r12
        ret

    ; 获取余长，破坏 rdi
    .gdlen:
        mov rdi, r15
        sub rdi, r14
        ret

; streds dryrun 长度计算
; 最后修订日期：2027年1月2日
; 如果它的日期比 streds 更早，可能有长度计算错误
k1_streds_dryrun_2701:

    ; 没有第一个 prerr，直接算长度

    kpsh rcx, rdx, r8, r9
    adod
    shadow
    call kp_strlen
    pdod
    kpop rcx, rdx, r8, r9

    test rax, rax
    jnz  .sav

    ; prenul:
    mov eax, 1
    ret

.sav:

    lea  r11, [rsp+40]
    kpsh r12, r13, r14, r15
    prbp
    ; 返回地址
    ; R12 R13 R14 R15
    ; RBP       【RSP指向这里】
    sub  rsp, 120
    ; 先开大概这么多吧
    push rbx
    mov  rbx, rsp
    
    mov [rbx+8],  rbp
    mov [rbx+16], rdi
    mov [rbx+24], rsi

    ; 目前直接用 rdx来放源长
    mov rdx, rax

    msm rbx, 32, rcx
    msm rbx, 40, rdx
    ; msm rbx, 48, r8
    ; msm rbx, 56, r9
    msm rbx, 64, r11

    ; 快速判断
    ; 注意这里的 rax  还是源  strlen
    adod
    shadow
    mov  r8,  rdx
    mov  rdx, rcx
    mov  r9,  ('$')
    xor  ecx, ecx
    call kp_strchr
    pdod

    lsm rbx, 32, rcx
    mov r12, rcx
    lsm rbx, 40, rdx
    add rdx, rcx
    msm rbx, 40, rdx
    mov r13, rdx

    test rax, rax
    jnz  .nofast

    lsm rbx, 8, rbp
    lsm rbx, 16, rdi
    lsm rbx, 24, rsi
    mov rbx, [rbx]

    mov rax, r13
    sub rax, r12
    inc rax
    
    pdod
    kpop r12, r13, r14, r15
    ret


.nofast:
    xor edi, edi
    ; 在长度计算中， rdi被用来存累计长度

.main:
    call .gslen
    test rsi, rsi
    jz   .succexit
    js   .failexit

    cmp byte [r12], ('$')
    je  .dollar

        adod
        xor  ecx, ecx
        mov  rdx, r12
        mov  r8,  rsi
        mov  r9,  ('$')
        shadow
        call kp_strchr
        pdod

    test rax, rax
    jz   .lastone

    dec rax
    jz  .main

    ; 计算中间的
    add rdi, rax
    add r12, rax

    jmp .main


.lastone:
    add rdi, rsi
    jmp .succexit

.dollar:
        cmp byte [r12+1], ('$')
        je  .onedollar
        cmp byte [r12+1], ('u')
        je  .u
        cmp byte [r12+1], ('d')
        je  .d
        cmp byte [r12+1], ('c')
        je  .c
        cmp byte [r12+1], ('s')
        je  .s
        cmp byte [r12+1], ('k')
        je  .k
        cmp byte [r12+1], ('p')
        je  .p
        jmp .unknown

        .onedollar:
        inc rdi
        add r12, 2
        jmp .main

        .u:
        lsm rbx, 64, r11
        mov rcx, [r11]
        add r11, 8
        msm rbx, 64, r11

        adod
        shadow
        ; mov rcx, rax
        lea  rdx, [rbx+96]
        call kp_utoa
        pdod

        sub rax, rbx
        sub rax, 96
        add rdi, rax

        add r12, 2
        jmp .main
        
        .d:
        lsm rbx, 64, r11
        mov rcx, [r11]
        add r11, 8
        msm rbx, 64, r11

        adod
        shadow
        ; mov rcx, rax
        lea  rdx, [rbx+96]
        call kp_itoa
        pdod

        sub rax, rbx
        sub rax, 96
        add rdi, rax

        add r12, 2
        jmp .main

        .c:
        lsm rbx, 64, r11
        add r11, 8
        msm rbx, 64, r11

        inc rdi
        add r12, 2

        jmp .main

        .s:
        lsm rbx, 64, r11
        mov rsi, [r11]
        ; 注意这里是 rsi
        add r11, 8
        msm rbx, 64, r11

        adod
        mov  rcx, rsi
        shadow
        call kp_strlen
        pdod

        add rdi, rax
        add r12, 2

        jmp .main

        .k:
        add r12, 3
        lsm rbx, 64, r11
        add r11, 8
        msm rbx, 64, r11

        jmp .main

        .p:
        add r12, 2
        lsm rbx, 64, r11
        mov r11, [r11]
        msm rbx, 64, r11

        jmp .main
        
        .unknown:
        add r12, 2
        lsm rbx, 64, r11
        add r11, 8
        msm rbx, 64, r11

        jmp .main


.succexit:

    ; mov rax, rdi
    lea rax, [rdi+1]

    lsm rbx, 8, rbp
    lsm rbx, 16, rdi
    lsm rbx, 24, rsi
    mov rbx, [rbx]

    pdod
    kpop r12, r13, r14, r15
    ret

; 默认失败
.failexit:
    lsm rbx, 8, rbp
    lsm rbx, 16, rdi
    lsm rbx, 24, rsi
    mov rbx, [rbx]
    
    xor eax, eax

    pdod
    kpop r12, r13, r14, r15
    ret







; 子函数区域

    ; 获取源长，破坏 rsi
    .gslen:
        mov rsi, r13
        sub rsi, r12
        ret

