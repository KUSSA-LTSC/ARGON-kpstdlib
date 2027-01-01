; kpstdlib.asm

; 版本：0.2.27.2612
; 开发代号：TaxiRock

; 不是和 UCRT 水火不容，是我不满意的函数才会自己写
; 文本编码只支持 ASCII，UTF8通常能用，但是那是意外的支持
; 通常只能检查返回 0来判断失败，特殊的除外，千万不能用 IF 检查 TRUE 以为成功

section .data

    KP_STR      db 'KPSTDLIB',0
    KP_VER      db 'VERSIOON:',0
    VER_STR     db '0.2.27.2612',0
    ; VERSION     dw 0,2,25,2612
    build_date: db 'BUILD_TIME:',0, __DATE__, 0
    build_time: db __TIME__, 0

section .text

first_comment:

; KUSSA's standard library
; 源码可见，仅供免费学习，不保证代码质量
; Copyright (c) 2026-8086 KUSSA. All rights reserved.

; 旧版声明：

    ; 这是什么：一个NASM项目（废话）
    ; 用来干嘛：为了用来写C代码
    ; 你为啥要看：关我屁事
    ; 它标准化吗：从调用约定上来讲基本符合微软x64ABI
    ; 但是它的写法可能比较诡异
    ; 看不懂咋办：不看，或者你去问AI
    ; 是完全手写的吗：是的，可能让AI帮我做了一些参数上的检查，比如我曾经把GetFileSizeEx打错字成GetFileSizeEX
    ; 我经常让AI帮我看编译和链接报错，辅助查询intel SDM PDF
    ; 它好用吗：不一定，但是除了win32api封装以外都会返回NULL代表失败
    ; NULL是个常量，等于零
    ; 怎么考虑更新内容的：我需要啥我就写啥
    ; 为啥要封装系统 api：为了让我更好记住，为了能方便维护和移植，为了写程序更方便
    ; 而且有些系统的 api  我经常要反复传同样的几个参数，不如直接固定一个包装少打字
    ; 再说你为啥要学汇编：它能让你更好理解代码的工作，以及解决非常多匪夷所思的 BUG
    ; 但是学习汇编对于大多数人来讲并不容易
    ; 我是例外，我反而写C代码总是出问题，还不会修BUG，我觉得我的C实在太差劲啦
    ; 它性能会比CRT更好吗：不会，差不少，可能某些激进的函数会快一点点点，但是UCRT的话真的实在太保守啦
    ; 现在我觉得它可能性能比 CRT会好，微软太仁慈啦，很多函数写得跟个保姆一样（2026年11月21日）

    ; （2026年12月27日）这份声明已经差不多是我四个月前写的了，现在都还没有正式的文档，对于新的说明，只想了解函数如何调用的话，直接看总头文件即可

;bash（其实是 CMD命令提示符）:

    ; nasm -f win64 .\kpstdlib.asm -o .\kpstdlib.obj 
    ; gcc -o test.exe test.c kpstdlib.obj -nostdlib -lkernel32 -luser32 -mwindows -e main -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -O2
    ; 注意：这份GCC的命令只是参考，或者说是我之前测试用过的编译命令，我现在用的是CL而不是GCC，所以，你如果要自己写C程序的话，不用看这GCC的编译命令
    ; 警告：这份命令早就失效了，只是留着参考用

    ; cmd
    ; chcp 65001
    ; kpic.bat
    ; 现行示例命令，是的现在用的是这个

    ; 注意事项：

        ; 1.如果禁用了CRT，你需要手动指定入口点，千万不能用return 0返回，必须显式用ExitProcess否则程序会跑飞
        ; 2.如果禁用了CRT，某些编译器或者链接器会自作多情检查有没有各种启动和初始化函数，这时候通常需要写一个空的来通过链接
        ; 3.如果需要PDB调试符号，必须用微软的link，当然别的也不是不行，但是话摆在这
        ; 4.我强烈建议把文件名，编译命令和环境注释在代码开头，无论任何代码，这份代码通常是utf8保存的，对于cl需要加上/utf-8选项，而GCC就通常默认utf8
        ; 5.没有头文件的这个库，你需要自己准备，或者让AI写，或者直接写extern，本身不需要，但是和CRT以及系统API兼容，但是链接的时候必须要kernel32和user32
        ; 6.这份代码是免费观看的，但是不是开源，也没有许可证
        ; 7.链接：https://github.com/KUSSA-LTSC/ARGON-kpstdlib

; 现在处于开发版本：

    ; 开发版本：

        ; 1.开发版本不保证函数名字、行为、导出名字、参数、返回值等接口稳定
        ; 2.开发版本不保证函数接口，正式版本对此保证，十分保证，长期保证，但是一个函数从规划到成为正式版需要很久很久
        ; 3.测试版本的稳定性基本保证，但是开发版本绝对不保证甚至非常不稳定

    ; 正式版本：

        ; 1.正式版本保证函数名字、行为、导出名字、参数、返回值等接口稳定
        ; 2.正式版本一样可能修改函数的任何内容，但是保证源码100%可迁移
        ; 3.正式版本函数变更后，依然提供旧版存档兼容函数，通常只用在老代码里面改个名字，甚至不用

;新版声明：

    ; 纪念legacy_kpstdlib：

        ; 最后一个函数lgprax，只有一行ret，纪念这个库的终点。
        ; 我也不知道我写代码是为了什么啊，我其实更喜欢研究CPU的电路。
        ; 但是我的数学和物理什么的知识还是过于缺乏。
        ; 而且我现在学习也比较忙，我现在觉得我可以拿出来更多时间看番。
        ; 毕竟8年前到现在，看过的动漫也没有多少，还特别喜欢反复看。
        ; 总之，这个库的使命结束啦，明天它就会封上，我打算重写。
        ; 十月份的最后一天，它会从头开始，并且完全转变开发理念。
        ; 话说这段文字可能是为数不多有句号结尾的。
        ; 开源对我来讲其实没啥意义。
        ; 它还能用很久，会被迁移的。

    ; 2026年10月30日

    ; 这份是重写的kpstdlib
    ; 全新的代码，全新的屎山
    ; 以及众多修改，头文件的完善

    ; 有什么大变化？

        ; 1.开发理念改变：
            ; 开发会变得更长更久，为啥，因为我要留出来时间看动漫和别的
            ; 所有函数，优先保证稳定，性能永远不会再考虑，慢工出细活，SIMD是软件卡到不行再换的
            ; 没有人会用准时发布的垃圾，我也不会，我C代码学到哪里，我汇编加到哪里
            ; 旧的kpstdlib很多代码可以复用，可以大幅减少开发时间
            ; 终于开始分文件，段，还有前缀，以及类似ifunc的jmp导出函数，还有初始化函数来修改函数跳转表
            ; 注释不再重要，所有代码优先能看懂，所以尽量写特别简单，性能可能很差
        ; 2.开发方式改变：
            ; 我可以写更新日志啦，因为现在可能写个新函数就要好几周，写个日志用不了多少时间
            ; 分文件之后，我会提供bat 来一键构建，然后就比较方便吧我觉得，比起make简单多
            ; 彻底抛弃gcc ，完全按照cl来开发，因为msys的pacman太傻逼（我不会用），一个软件几MB结果下载回来800MB的依赖，2GB的占用，卸载的时候通常pacman说只能删几十MB，那我那么多空间变空气了吗？
        ; 3.代码许可改变：
            ; Copyright (c) 2026-8086 KUSSA. All rights reserved.

    ; 各种说明：

        ; 版本号说明：

            ; 0.1.3.2611

                ; 0         代表大版本号
                ; 1         代表小版本号
                ; 3         代表修订号
                ; 2611      代表月份，2026年11月

            ; 各个版本号都是累加的，只增不减，月份按时间来写

        ; 各种前缀：

            ; k0  绝对稳定
            ; k1  标量
            ; k2  保守（对标微软ucrt）
            ; k3  SSE2
            ; k4  调试版本
            ; k5  SSE4
            ; k6  怎么舒服怎么来
            ; k7  AVX2
            ; k8  最高激进
            ; k9  APX（等有再说）
            ; ks  服务器级别，借鉴的
            ; kp  导出跳板，调用者只认这个
            ; kd  调试（仅主文件，其他文件额外提供）
            ; kf  拓展
            ; kx  拓展
            ; kc  拓展
            ; kw  拓展
            ; kn  拓展
            ; km  特殊函数和杂七杂八
            ; kr  拓展
            ; ko  输出
            ; ke  基础拓展
            ; kz  拓展
            ; kt  拓展

        ; 重新设计的函数划分：

            ; KPSTDLIB_CORE

                ; CoreInit
                    ; Kpicproc
                ; String
                    ; String
                    ; Memory
                    ; Caseless
                    ; Fuzzy
                ; Math
                    ; Calc
                    ; Time
                ; Text
                    ; TextFormat
                    ; Code
                    ; StdWCS
                ; IO
                    ; Input
                    ; Output
                ; Wrap
                    ; StdApiWrap
                    ; DebugEditionWrap

                ; OnTheWay:

                    ; nothing~

                ; Shelved:

                    ; Zreg

                ; Unknown:

                    ; Database
                        ; Database
                    ; Network
                        ; Network
                    ; System
                        ; System
                    ; Crypto
                        ; Crypto

            ; KPSTDLIB_STDEX

                ; 基础拓展，但是也是库的必要部分

            ; 文件名称示例：

                ; KPSTDLIB

                    ; kpstdlib.asm
                    ; 核心文件

                    ; kp_string.asm
                    ; 实际上是 String 集下的 String 子集

                    ; kp_memory.asm
                    ; 实际上是 String 集下的 Memory 子集

                ; 所有必要部分都是 kp 开头，汇编的核心文件是 kpstdlib.asm
                ; kp_*.asm是汇编，kp_*.c是基础拓展，其它依赖基础库的拓展会有别的前缀
                ; 而且其它依赖基础库的拓展不会在这个文件夹，只用头文件和 .obj 来调用基础库

            ; 保留的拓展集名字
            ; ExtensionNameReservation

                ; AL-1S
                ; Bocchi
                ; California
                
                ; Xp
                ; Yamada
                ; Zero

                ; Misc
                ; Wrap
                ; Nijika

                ; Kita
                ; Vista
                ; Hiroi

                ; Guangdong
                ; Jealousy
                ; Quotient

        ; 注意：数字前缀永远不会直接导出，必须通过给init传不同参数来启用

        ; 一个例子：

            ; k3_strlen_2610

            ; k3        前缀
            ; strlen    函数名
            ; 2610      版号

        ; 重要说明以及警告：

            ; 1.这个库的文字处理标准就是ASCII，对于GBK和UTF-8的支持完全就是意外
            ; 2.开发过程中不保证函数行为不变，也不保证非kp前缀的特定函数名字不变
            ; 3.这个库是用nasm写的，稳定优先，代码能跑就不动，性能永远不是首选项
            ; 4.充分吸取了前面的教训，所有管理架构和函数从设计之初就会留下充足的余地
            ; 5.这个库的kpic是一刀切的，支持avx2的cpu 才能完整运行所有函数，否则kpic全部按照默认的函数跑
            ; 6.因为是x86-64平台，所以不支持avx2的cpu最高只能运行sse2优化的代码
            ; 7.以后可能改变成默认cpu 有sse4并且不支持avx2的最高可以运行到sse4优化的代码

    ; 开发代号：

        ; Horizon
            ; 截止版本：0.1.20.2612（2026年12月4日）
            ; 和那个游戏没有半毛钱关系，直到今天（2026年12月4日）我都还没有玩过
            ; 和它关系更大的可能是一个 MC 模组 Distant Horizon 遥远的地平线
            ; 而且在早期开荒阶段我觉得这个词很形象
        ; TaxiRock
            ; 截止版本：当前

    ; 新增一个函数要注意什么：

        ; 1.检查这主文件有没有包含这个文件
        ; 2.检查这个文件有没包含 kpstddef 定义
        ; 3.检查这个文件有没包含这个函数的声明
        ; 4.检查这个文件有没包含这个函数的实现
        ; 5.检查这个文件有没包含这个函数的初始化
        ; 6.检查头文件有没包含这个函数的声明以及注释

first_comment_end:

;……代码往下……

include_inc:

    %include 'kpstddef.inc'

include_inc_end:

; 这里似乎少了点什么……

second_comment:

bits    64
default rel

; 这份真的是主文件，哪怕没任何一行真的函数代码

; 这个库的立项日期无从考究，但是可以确定在2026年8月26日及以前

second_comment_end:

global_initfunc:

global  kpicrsts
global  kpicinit

global_initfunc_end:

; 正文：

kpic_global_list:

    func_global:

    ; 基础 win32api 封装
    .win32api:

        global kp_exit
        global kp_error
        global kp_yesno
        global kp_warn
        global kp_info
        global kp_okc

    .win32api_end:

    ; 汇编操作提供
    .joker:

    global kp_lodq
    global kp_stoq
    global kp_add
    global kp_ptradd
    global kp_portal

    .joker_end:

    kpic_global:

    ; 字符串、内存
    .string:

        global kp_strlen
        global kp_strchr
        global kp_memcmp
        global kp_strstr
        global kp_movsb
        global kp_strcpy

    .string_end:

    ; 文本处理
    .text:

        global kp_itoa
        global kp_utoa
        global kp_atou
        global kp_chks_atou
        global kp_atoi
        global kp_chks_atoi
        global kp_strend
        global kp_streds

    .text_end:

    ; 时间
    .time:

        global kp_ft2rt

    .time_end:

    ; 文本编码
    .code:

        global kp_u8wc
        global kp_wcu8

    .code_end:

    ; 基础宽字符
    .stdwcs:

        global kp_wcslen
        global kp_wcschr
    
    .stdwcs_end:

kpic_global_list_end:

include_file_list:

FUNC_INCLUDE:

; 基础 win32api 封装
%include 'stdapiwrap\kp_win32api.asm'
; 汇编操作提供
%include 'joker\kp_joker.asm'

KPIC_INCLUDE:

; 字符串、内存
%include 'string\kp_string.asm'
; 文本处理
%include 'text\kp_text.asm'
; 时间
%include 'math\kp_time.asm'
; 文本编码
%include 'text\kp_code.asm'
; 基础宽字符
%include 'stdwcs\kp_stdwcs.asm'

include_file_list_end:

    
section kpifuncs code
    
    align 16

kp_string:

    ; strlen
    ksjf kpic_string, strlen, kp
    ; strchr
    ksjf kpic_string, strchr, kp
    ; memcmp
    ksjf kpic_string, memcmp, kp
    ; strstr
    ksjf kpic_string, strstr, kp
    ; movsb
    ksjf kpic_string, movsb, kp
    ; strcpy
    ksjf kpic_string, strcpy, kp

kp_string_end:

section kpifuncs code

kp_text:

    ; itoa
    ksjf kpic_text, itoa, kp
    ; utoa
    ksjf kpic_text, utoa, kp
    ; atou
    ksjf kpic_text, atou, kp
    ; chks_atou
    ksjf kpic_text, chks_atou, kp
    ; atoi
    ksjf kpic_text, atoi, kp
    ; chks_atoi
    ksjf kpic_text, chks_atoi, kp
    ; strend
    ksjf kpic_text, strend, kp
    ; streds
    ksjf kpic_text, streds, kp

kp_text_end:

section kpifuncs code

kp_time:

    ; ft2rt
    ksjf kpic_time, ft2rt, kp

kp_time_end:

section kpifuncs code

kp_code:

    ; u8wc
    ksjf kpic_code, u8wc, kp
    ; wcu8
    ksjf kpic_code, wcu8, kp

kp_code_end:

section kpifuncs code

kp_stdwcs:

    ; wcslen
    ksjf kpic_stdwcs, wcslen, kp

    ; wcschr
    ksjf kpic_stdwcs, wcschr, kp


section .data

align   16

kpic_string:

    .strlen dq k2_strlen_2611
    .strchr dq k1_strchr_2610
    .memcmp dq k1_memcmp_2610
    .strstr dq k1_strstr_2611
    .movsb  dq k1_movsb_2611
    .strcpy dq k1_strcpy_2612

kpic_string_end:

kpic_text:

    .itoa      dq k1_itoa_2611
    .utoa      dq k1_utoa_2611
    .atou      dq k1_atou_2611
    .chks_atou dq k1_chks_atou_2611
    .atoi      dq k1_atoi_2611
    .chks_atoi dq k1_chks_atoi_2611
    .strend    dq k1_strend_2612
    .streds    dq k1_streds_2612

kpic_text_end:

kpic_time:

    .ft2rt dq k1_ft2rt_2611

kpic_time_end:

kpic_code:

    .u8wc dq k1_u8wc_main_2611
    .wcu8 dq k1_wcu8_main_2612

kpic_code_end:

kpic_stdwcs:

    .wcslen dq k1_wcslen_2612
    .wcschr dq k1_wcschr_2701

kpic_stdwcs_end:
    
section .data

    align 16

    ; 初始化标志
    initsign dq 0
    ; 初始化参数备份
    initoval dq 0

section .text

; 重新设置标志位，仅适用于虚拟机换 CPU的场景
; 一个参数，给 0就行，因为现在没有用上
; 这样不能把参数重置回标量，以后可能才会考虑提供标量重置
kpicrsts:

    xor eax, eax

    mov [initsign], rax
    
    mov eax, 1
    ret

    align 16

; 目前必须传NULL一个参数，哪怕现在没用上，只能把返回零作为失败，千万不能检查成功返回值
kpicinit:

    ; 重复跑是没有任何意义的，所以直接跳过
    test qword [initsign], -1
    jz   .init

    mov eax, 1
    ret

.init:

    ; mov [initsign],       rcx
    or qword [initsign], 1

    mov [initoval], rcx

    push rbx

    mov eax, 1
    cpuid
    bt  ecx, 28
    jnc .exit
    bt  ecx, 27
    jnc .exit

    mov eax, 7
    xor ecx, ecx
    cpuid
    bt  ebx, 5
    jnc .exit
    
    xor ecx, ecx
    xgetbv
    and eax, 6
    cmp eax, 6
    jne .exit

    ; apartinitfuc
    call .string
    call .stdwcs

    mov eax, 1
    pop rbx
    ret

.exit:

    pop rbx
    xor eax, eax
    ret

.string:

    kslf kpic_string, strlen, k7_strlen_2610
    kslf kpic_string, strchr, k5_strchr_2610

    ret

.stdwcs:

    kslf kpic_stdwcs, wcslen, k7_wcslen_2612

    ret


kpicinit_end:




other_comment:

; 接下来就是喜闻乐见的更新日志：

    ; 骗你的我没写
    ; 骗你的我写了
    ; 好吧其实没写

other_comment_end:

update_log:

; 更新日志：

    ; 为了让傻逼AI省点token ，我现在把日期写头头

    ; 第一条更新日志，保留在这吧：

        ; 2026年10月30日

            ; 新建这个文件和文件夹
            ; 移动了一堆文件并且挖新坑
            ; 然后敲了一会键盘写下这堆东西

    ; 更新日志：

; 2026年12月4日

    ; 基础拓展的 zini 的第一部分今天完成
    ; 给它第一部分新增最后一个拷贝值的函数，要求管道符结尾，适合路径用
    ; 开发代号变更为 TaxiRock

; 2026年12月5日

    ; 新增宽字符转 utf-8的函数，以及宽字符的 strlen

; 2026年12月12日

    ; 重大更新
    ; 版本：0.1.22.2612
    ; 开发代号：TaxiRock
    ; kp_text.asm 新增 strend, streds 函数，简单实现了 snprintf 的核心功能
    ; 历时两个星期，这周我懒得写注释了直接开干写完，并且进行了 streds 的测试和修正
    ; 测试环境已经通过测试，实际上我可能都还没测试完全，虽然现在手上的全测过了
    ; 才发现这个库没有 strcpy ，导致测试的时候浪费了一些时间
    ; 新开了一个仓库来放：https://github.com/KUSSA-LTSC/ARGON-kpstdlib
    ; 旧的就不用了，取消公开
    ; 非常感谢两位资深顾问：
    ; Deepseek V4 Flash
    ; 英伟达的那啥模型，Ultra Super Lighting  这三个好像都用了
    ; 大约消耗 5元鲸圆券，说实话有点贵啊感觉，就才问 50 个问题
    ; 没用 ai 写代码，用来检查语法和一些文档查询
    ; 枯渢霂颯

; 2026年12月13日

    ; 重大更新
    ; 版本：0.2.22.2612
    ; 开发代号：TaxiRock
    ; 大幅度修改了文件的结构，现在文件分文件夹放置
    ; 修改 kpic 使其适应新的文件结构，仍然可以一键构建，并且补上了清零命令
    ; 今天没有写哪怕一行代码，但是我觉得这次更新属于长痛不如短痛
    ; 以后文件就不会全部挤在一个目录里面了
    ; 不过以后主文件就要写相对路径包含
    ; 枯渢霂颯

; 2026年12月18日

    ; 小型更新
    ; 版本：0.2.23.2612
    ; 开发代号：TaxiRock
    ; 开了个滚木新坑
    ; text  的  streds  更新：
    ; 新增 $kX  参数注释，$p  参数跳转
    ; 比如原来的  $s  改成  $ks 就会跳过这个参数，而不用改后面的参数列表，注意 s也会被跳过输出
    ; 这个主要是用来注释转义部分用的
    ; $p  这个直接把参数指针解引用，比如你可以让这个参数是个结构体的指针，然后就能直接跳过去读
    ; 我也不知道这样好不好，如果有多个表的话，是有代价的，要组成链表的形式，就是每个表最后要写下一个表的地址
    ; 现在，对于未知参数，它会跳过不输出

    ; 注意：STREDS  和原来旧文件的那个没有关系
    ; 之前那个是复制字符串之后末尾追加美元符号和零的函数的缩写
    ; 这个的全称是：STRing Escape Dollar Symbol

    ; 关于文档：

        ; 我会考虑制作的，但是我觉得现在的够用了，也没有必要给不稳定的接口写吧

; 2026年12月19日

    ; 开了个新的文件夹，放些文档之类的
    ; 其实没文档，主要是更新日志和杂七杂八的
    ; 精简主文件的体积，并且去掉过时的信息
    ; 让 AI 写了个 PY 脚本来合并头文件
    ; 现在默认生成的产物在 .DIST  文件夹

    ; 发行测试
    ; 版本：0.2.24.2612
    ; 开发代号：TaxiRock
    ; 在 github 上进行发行测试
    ; 标签直接使用版本号？
    ; 不作为正常发行版本

; 2026年12月20日

    ; 今天耍了会游戏
    ; 基本没写啥汇编，TEST.C做了简单归档，当然，不会上传
    ; 试着用 C注册窗口，成功了，能显示

; 2026年12月25日

    ; 取消 kp_win32api.asm  的跳板，改为直接导出
    ; 我发现我还是不喜欢写这玩意，今天改的太多了
    ; git:
        ;         Changes not staged for commit:
        ;   (use "git add <file>..." to update what will be committed)
        ;   (use "git restore <file>..." to discard changes in working directory)
        ;         modified:   .h/kpstddef.h
        ;         modified:   .h/kpstdlib.h
        ;         modified:   src/.stdex/kp_stdex.c
        ;         modified:   src/.stdex/kp_stdex.h
        ;         modified:   src/.stdex/zini/kp_zini.c
        ;         modified:   src/kpstdlib.asm
        ;         modified:   src/stdapiwrap/kp_win32api.asm

        ; Untracked files:
        ;   (use "git add <file>..." to include in what will be committed)
        ;         .h/kp_joker.h
        ;         src/.stdex/heat/
        ;         src/joker/

        ; no changes added to commit (use "git add" and/or "git commit -a")

; 2026年12月26日

    ; Playing:  《エメラルド》-ファジーロジック
    ; 总算把简单的内存分配做完
    ; 目前在自己的机器上通过了测试

; 2026年12月27日

    ; 文档工作

; 2026年12月31日

    ; 我宣布，
    ; 从今天开始，
    ; 今年我就，
    ; 再也不去学校了

    ; 今天写得很赶
    ; 从学校回到家的时候已经快累死了
    ; 条件执行的函数总是跑不起来
    ; 太急了就直接让 AI 上手 GDB
    ; 反正我也不会用 GDB，x64dbg  的话就没时间看了
    ; 洗个澡回来 AI 告诉我，代码没有任何问题
    ; 测试跑不起来的原因的之前的测试忘记关掉了
    ; 气笑了，居然搞半天是这样
    ; 还让 AI 帮我写了两个宏

    ; 确实时间比较紧
    ; 想要的功能只写出来仅仅一个
    ; 不过剩下的丢给明年吧

    ; 已提交 BOCCHI 仓库

update_log_end:

file_end:

;到底了，就这么多~