// kp_heat.h

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#ifndef KP_HEAT_H

#define KP_HEAT_H

// 它不叫 arena，叫 heat ，因为用多就会热，然后 rush ，着急，程序员会出汗，最后 release

// 步进量
// static SIZE_T AHEAD = 16 * 4096;

// 所有提交都会向上取整到 4KB

// 据说是竞技场
// （标志，大小）
// 默认至少申请64KB，否则提交64KB
HEATBASE ke_heat_create(KFLAGS flags, ux size);

// 切下分配空间
// （HB基址，大小）
// 返回的指针就能用
LPVOID ke_heat_apply(HEATBASE hb, ux size);

// 提前提交
// （HB基址，大小）
// 返回布尔BOOL
BOOL ke_heat_rush(HEATBASE hb, ux size);

// 重置空间
// （HB基址，标志）
// 注意失败可能也会破坏数据
BOOL ke_heat_flush(HEATBASE hb, KFLAGS flags);

// 释放内存
// （HB基址）
// 用 VirtualFree 效果一样
BOOL ke_heat_release(HEATBASE hb);

#endif