; kp_time.asm

; Copyright (c) 2026-8086 KUSSA. All rights reserved.

bits    64
default rel

%include 'kpstdmac.inc'

section .data

%ifndef _KP_TIME_CONSTANTS_

%define _KP_TIME_CONSTANTS_

    seconds_per_day       equ 86400
    days_per_4_years      equ 1461
    days_per_100_years    equ 36524
    days_per_400_years    equ 146097
    seconds_of_1600_years equ 50491123200
    UTC8_OFFSET equ 28800

%endif

    mthcom db 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31
    mthlep db 31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31




section .text

;legacy_ft2rt函数重置版本
;（原filetime，结构体指针，标志位，UTC偏移-秒）
;标志：bit0是否启用UTC偏移，bit1启用毫秒，bit2启用微秒
;结构体unsigned long long，返回纯数字而不是文本
;（年，月，日，时，分，秒，毫秒，微秒）
;48~64字节，毫秒和微秒需要通过标志位启用
;默认是UTC时间，如果需要北京时间，需要加上偏移
k1_ft2rt_2611:

    ;空指针检查
    test rdx, rdx
    jz   .null

    push rbp
    mov  rbp, rsp
    push rbx
    push rsi
    
    mov [rbp+16], rcx
    ; mov [rbp+24], rdx
    mov [rbp+32], r8

    mov r11, rdx
    ;保存原来的结构体指针
    mov rax, rcx
    xor rdx, rdx
    mov rcx, 10000000

    div rcx

    mov [rbp+24], rdx
    ;保存subticks

    test r8,  1
    je   .nooffset
    add  rax, r9

.nooffset:

    sub rsp,   256
    mov [rsp], rax
    
    lea rbx, [rbp-128]
    ;rax等于总秒数
    xor rdx, rdx

    mov rcx, seconds_of_1600_years
    add rax, rcx

    mov rcx, seconds_per_day

    div rcx
    
    ;rax=天数，rdx=剩余秒数

    mov [rbx],    rax
    mov [rbx+8],  rdx
    mov rcx,      days_per_400_years ;先算有多少完整400年
    xor rdx,      rdx
    div rcx
    mov [rbx+16], rax
    mov rax,      rdx
    mov rcx,      days_per_100_years ;继续除以100年
    xor rdx,      rdx
    div rcx
    mov [rbx+24], rax
    mov rax,      rdx
    mov rcx,      days_per_4_years   ;算有多少个4年
    xor rdx,      rdx
    div rcx
    mov [rbx+32], rax
    mov [rbx+40], rdx
    ;剩下的天数
    
    imul rax,[rbx+16],400
    mov [rbx+48], rax
    imul rax,[rbx+24],100
    add [rbx+48], rax
    imul rax,[rbx+32],4
    add [rbx+48], rax
    ;现在所有除了不到4年的部分已经算完了

    ;先比较闰年必要
    mov rax, [rbx+40]
    cmp rax, 1460
    je  .skipdivy
    ;这个标号在后面
    mov rcx, 365
    xor rdx, rdx
    div rcx

;1460天直接传送门走这里    
.skipdivn:    
    
    ;保存剩余年数和天数
    mov [rbx+56], rax
    mov [rbx+64], rdx
    mov r9,       rax
    inc rax
    add rax,      [rbx+48]
    mov [r11],    rax

    ; 被AI气死了给AI写的注释
    ; tempyears = 绝对年份-1 - ((绝对年份-1) mod 4)
    ; = 当前4年周期起点 - 1（不是绝对年份！）
    ; 例：2000 -> 1996，2001 -> 2000，1900 -> 1896
    ; 用途：拿 tempyears 和 tempyears+4 比 /100、/400
    ;   相等 -> 没跨界；不等 -> 跨界，继续查 400
    ; 绝对年份 = tempyears + 1 + nbofovys（当前周期内已过完整年数）

    ;现在算有没有世纪平年

    lea r10, [mthlep]
    lea rcx, [mthcom]
    ;VS code里面光标放上去就能知道标号上面的注释（需要插件）

    ; cmp    rax, 3
    cmp    r9,  3
    cmovne r10, rcx
    jne    .lepsub

    ;剩下就要考虑闰年
    mov rax, [rbx+48]
    mov r9,  rax
    ;先复制一份rax，r9就是rax的原来tempyears
    mov rcx, 100
    xor rdx, rdx
    div rcx
    mov r8,  rax
    ;保存第一次结果
    mov rax, r9
    add rax, 4
    xor rdx, rdx
    div rcx
    cmp rax, r8
    ;与第一次结果比较
    ;这里还是闰年表
    je  .lepsub
    ;不相等说明有世纪年
    ;现在检查有没有400年闰年
    mov rcx, 400
    xor rdx, rdx
    mov rax, r9
    div rcx
    mov r8,  rax
    ;保存第一次结果
    xor rdx, rdx
    mov rax, r9
    add rax, 4
    div rcx
    cmp rax, r8
    ;比较，相等说明不是400年，而是世纪平年

    lea   rcx, [mthcom]
    cmove r10, rcx

;代码复用这一块
;算月份的减法
;这个期待rax等于多出来的天数，已经下面初始化有

    .lepsub:
    mov rax, [rbx+64]
    xor rcx, rcx
    xor rsi, rsi

.leplop:
    inc   rcx
    ;真的还有人记得rsi已经清零了吗（原来是在开头）
    ;好了现在改成提前清零
    movzx rdx, byte [r10+rsi]
    inc   rsi
    cmp   rax, rdx
    
    jb  .edlepsub
    sub rax, rdx
    jmp .leplop

.edlepsub:    
    ;rax=剩余天数，rcx等于月份
    inc rax
    ;这里是没过完的一天，所以加上
    mov [r11+16], rax
    mov [r11+8],  rcx

;至此年月日已经算完了，接下来是时分秒  
    mov rax, [rbx+8]
    xor rdx, rdx
    mov rcx, 3600
    div rcx

    mov [r11+24], rax
    
    ;现在rdx的剩余秒数给到rax
    xchg rax, rdx
    xor  rdx, rdx
    mov  rcx, 60
    div  rcx

    mov [r11+32], rax
    mov [r11+40], rdx

    mov r8, [rbp+32]
    ;恢复标志位
    
    mov rax, [rbp+24]
    ;取得subticks
    mov ecx, 10000
    xor edx, edx
    
    div rcx

    bt  r8, 1
    jnc .exit

    mov [r11+48], rax
    ;毫秒

    bt  r8, 2
    jnc .exit
    
    mov rax, rdx
    xor edx, edx
    mov ecx, 10

    div rcx

    mov [r11+56], rax

.exit:

    add rsp, 256

    mov rax, [rbp+16]

    pop rsi
    pop rbx
    pop rbp

    ret



    ;这一部分的real地址被弃用了

    ; [rbx + 128]  realus       
    ; [rbx + 120]  realms         
    ; [rbx + 112]  realseconds    
    ; [rbx + 104]  realminutes    
    ; [rbx + 96]   realhours      
    ; [rbx + 88]   realdays       
    ; [rbx + 80]   realmonth      
    ; [rbx + 72]   realyears

    ; r11指向结构体！ 

    ; [rbx + 64]   overdays       
    ; [rbx + 56]   nbofovys       
    ; [rbx + 48]   tempyears      
    ; [rbx + 40]   tempdays       
    ; [rbx + 32]   nboffoys       
    ; [rbx + 24]   nbofohys       
    ; [rbx + 16]   nboffhys       
    ; [rbx + 8]    seconds        
    ; [rbx + 0]    days 



;1460天特殊处理标号
.skipdivy:
    mov rax, 3
    mov rdx, 365
    jmp .skipdivn

;Playing:《真昼の空の月》.mp3
;没想到今天就重制了这坨狗屎（2026年10月4日）
;代码回收这一块

;空指针直接返回
.null:
    xor rax, rax
    ret