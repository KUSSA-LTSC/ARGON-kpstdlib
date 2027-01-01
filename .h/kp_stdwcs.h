// kp_stdwcs.h

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#ifndef KP_STDWCS_H
#define KP_STDWCS_H

#include "kpstddef.h"

// ; 返回字符数
// ; rcx = src
ux kp_wcslen(const wt *src);

// 查找第一个字符，返回（索引+1），如果查找的字符是\0则返回wcslen
// （留空，源，源码元数，单宽字符）
// 长度给负数自动算，但是要保证0结尾，返回0表示没找到
ux kp_wcschr(ux waste, const wt* str, ux wcslen, wt wch);

#endif