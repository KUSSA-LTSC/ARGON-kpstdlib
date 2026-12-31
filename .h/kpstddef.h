// kpstddef.h

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#include <stddef.h>

#ifndef KPSTDDEF_H

#define KPSTDDEF_H

typedef unsigned long long ux;
typedef signed long long ix;
typedef void *px;
typedef const void *rp;

typedef unsigned int ui;
typedef signed int ii;

typedef unsigned char uc;
typedef signed char ic;

typedef wchar_t wt;

typedef unsigned short us;
typedef signed short is;

// kp 通用返回结构体
// kbol：状态，当 bool 用，只能用 0来判断失败
// koto：通用返回槽，ux，可能是数字，也可能是指针，
//       具体装什么由返回 kp 的函数自己定义，调用前看该函数注释
typedef struct kpstruct
{
    ux kbol;
    ux koto;
} kp;

typedef px HEATBASE;
typedef px TAXIBASE;
typedef ux KFLAGS;

typedef void kk;


// 让 AI 写的宏
// KPIFARGS：把参数列表自动打包成数组并计算字节数
// 用法：ke_if(cond, func, KPIFARGS(arg1, arg2, ...))
#define KPIFARGS(...) sizeof((ux[]){__VA_ARGS__}), &(ux[]){__VA_ARGS__}
#define PX(x) ((ux)((px)(x)))

// #define kk void

// #define lq *(ux*)
// #define lb *(uc*)
// #define lw *(us*)
// #define ld *(ui*)

#endif