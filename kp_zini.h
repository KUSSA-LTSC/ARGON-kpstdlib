// kp_zini.h

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#ifndef KP_ZINI_H

#define KP_ZINI_H

#include "kpstdlib.h"

#include <stdio.h>
#include <string.h>
#include <wchar.h>

#include <windows.h>

// 打开配置文件函数
// 默认已经设置了目录或者提供了完整的文件名
// （标志，文件名，缓冲区，缓冲区长度）
// 标志默认填 0就好，失败返回 0
ux ke_zini_load(ux bitmap, const wt *filename, uc *bu, ux buflen);

// 检查配置文件函数
// （缓冲区指针，字符串长）
// 合法 Kikuri 配置文件返回 1，非法返回 0
ux ke_zini_verify(const uc *zone, ux zlen);

// 解配置文件函数
// （缓冲区，段名，标签，键名）
// 返回文本指针，失败返回 0
uc *ke_zini_locate(rp zone, rp section, rp label, rp key);

// 找到键值后复制
// （键值指针，标志，目标缓冲区，目标缓冲区长度）
// 标志目前给 0就可以
// 成功返回指针，失败或空内容返回 0
uc *ke_zini_cpystr(const uc *src, ux bitmap, uc *dst, ux dstlen);

// 子函数：找到键值后转换成无符号数字
// （键值起始指针，长度）
kp ke_zini_vatou(const uc *src, ux srclen);

// 子函数：找到键值后转换成有符号数字
// （键值起始指针，长度）
kp ke_zini_vatoi(const uc *src, ux srclen);

// 键值变成无符号数字
// （缓冲区，段，标签，键名）
// 注意返回的是kp结构体
kp ke_zini_atou(rp zone, rp section, rp label, rp key);

// 键值变成有符号数字
// （缓冲区，段，标签，键名）
// 注意返回的是kp结构体
kp ke_zini_atoi(rp zone, rp section, rp label, rp key);

// 找到键值后复制以管道符结尾字符串
// （键值指针，标志，目标缓冲区，目标缓冲区长度）
// 标志目前给 0就可以
// 成功返回指针，失败或空内容返回 0
// 推荐给路径使用
uc *ke_zini_cpydir(const uc *src, ux bitmap, uc *dst, ux dstlen);

// 封装 atou 和检查
// （键值起始指针，长度）
kp ke_zini_vatou(const uc *src, ux srclen);

// 封装 atoi 和检查
// （键值起始指针，长度）
kp ke_zini_vatoi(const uc *src, ux srclen);

#endif