// kpstdlib.h

// 版本：0.2.22.2612
// 开发代号：TaxiRock

/*
; KUSSA's standard library
; 源码可见，仅供免费学习，不保证代码质量
; Copyright (c) 2026-8086 KUSSA. All rights reserved.
*/

// kpstdlib的C 头文件の函数声明的总文件

/*
    版本号不一定和主文件同步，需要检查或者尝试编译
*/

// 严重警告：

/*

零、特别注意

    0.kpicinit是可选的，运行后满足条件的机器部分函数会切换到 AVX2 实现
    1.对于库用于其它的软件，建议直接用一键脚本生成的总头文件
    2.必要时先运行一次构建脚本，不然可能总的头文件是旧版的
    3.这个库特别喜欢用无符号的64位整数
    4.几乎所有函数都不会检查空指针
    5.对于出错我喜欢直接奔溃，所以有些函数出错会直接崩溃，谨慎调用
    6.通常对于缓冲区不够的情况是不会崩溃的，只是报错失败
    7.很多函数运行之前要运行检查函数，否则可能崩溃
    8.文本编码只保证 ASCII，UTF8属于意外支持，哪怕大部分情况都支持
    
一、返回值

    1.对于可能失败的函数，通常永远只能判断为 0是失败
    2.千万不能比较返回值和 TRUE 来判断成功，成功时候返回值不保证
    3.对于部分特殊函数，比如 memcmp ，返回值不是 0时表示相等
    4.某些函数的返回值没有任何意义，比如 ft2rt
    5.很多函数和标准库的返回值和语义完全不同，请留意
    6.对于 WIN32API 的包装函数，用原来的返回值

二、函数调用

    1.务必认真对照注释来放函数的参数，很多函数的参数和标准库不同
    2.对于长度，通常以字节为单位，除非特别说明
    3.几乎所有可能溢出的函数都要求传入长度
    4.对于可能溢出的 kp_itoa，它默认没有长度传入，因为它最长只会打印约 22 字节，去掉可以少写一个参数，而调用时候通常先写进一个固定长度的数组再比较缓冲区，不过实际上这个函数很少用，因为已经有 kp_streds
    5.所有汇编函数只有一个返回值在 rax，不可能是结构体，但是有些汇编函数可以传结构体

*/

#ifndef KPSTDLIB_H

#define KPSTDLIB_H

// Windows
#include <windows.h>

// 标准库 の 头文件
#include <stddef.h>
#include <iso646.h>

// kpstdlib の 头文件
#include "kpstddef.h"
#include "kp_string.h"
#include "kp_win32api.h"
#include "kp_text.h"
#include "kp_time.h"
#include "kp_code.h"
#include "kp_stdwcs.h"
#include "kp_joker.h"

// stdex
#include "kp_stdex.h"

// 重新设置标志位，仅适用于虚拟机换 CPU的场景
// 一个参数，给 0就行，因为现在没有用上
// 这样不能把参数重置回标量，以后可能才会考虑提供标量重置
ux kpicrsts(ux value);

// 目前必须传NULL一个参数，哪怕现在没用上，只能把返回零作为失败，千万不能检查成功返回值
ux kpicinit(ux value);

#endif