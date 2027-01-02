; 2612.INC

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