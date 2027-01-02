// kp_joker.h

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#ifndef KP_JOKER_H
#define KP_JOKER_H

#include "kpstddef.h"

// 加载64位从内存
ux kp_lodq(px ptr);

// （指针，数值）
// 存入64位到内存
// 没有返回值
kk kp_stoq(px ptr, ux val);

// 加减
ux kp_add(ux a, ux b);

// 指针移动
px kp_ptradd(px ptr, ux offset);

// 函数传送门
ux kp_portal(void (*func)(void), ux argsize, px args);

#endif