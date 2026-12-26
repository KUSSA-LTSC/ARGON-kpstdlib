// kp_heat.c

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#include "kpstdlib.h"

// 它不叫 arena，叫 heat ，因为用多就会热，然后 rush ，着急，程序员会出汗，最后 release

// 步进量
static SIZE_T AHEAD = 16 * 4096;

// 所有提交都会向上取整到 4KB

// 据说是竞技场
// （标志，大小）
// 默认至少申请64KB，否则提交64KB
HEATBASE ke_heat_create(KFLAGS flags, ux size)
{

    if (size <= AHEAD)
    {
        size = AHEAD;
    }
    else
    {
        size = (size + 0xFFFF) bitand(compl(ux) 0xFFFF);
    }
    LPVOID hb = VirtualAlloc(0, (SIZE_T)size, MEM_RESERVE, PAGE_READWRITE);
    if (hb == NULL)
    {
        return 0;
    }
    LPVOID b = VirtualAlloc(hb, AHEAD, MEM_COMMIT, PAGE_READWRITE);
    if (b == NULL)
    {
        VirtualFree(hb, 0, MEM_RELEASE);
        return 0;
    }
    ux *p = hb;
    p[0] = flags;
    p[1] = size;
    p[2] = (ux)p + AHEAD;
    p[3] = (ux)((ux)p + 4 * sizeof(ux));
    return hb;
}

// 切下分配空间
// （HB基址，大小）
// 返回的指针就能用
LPVOID ke_heat_apply(HEATBASE hb, ux size)
{

    px wp = (px) * (((ux *)hb + 3));
    px ed = (px) * ((ux *)hb + 2);
    LPVOID p = wp;
    ux left = (ux)ed - (ux)wp;
    ux more;
    if (size > left)
    {
        more = size - left;
    }
    else
    {
        wp = (px)((ux)wp + size);
        ((ux *)hb)[3] = (ux)wp;
        return p;
    }
    px np = (px)((ux)ed + (((more + 4095) bitand(compl(ux) 0xFFF)) + AHEAD));
    LPVOID b = VirtualAlloc(ed, (SIZE_T)((ux)np - (ux)ed), MEM_COMMIT, PAGE_READWRITE);
    if (b == NULL)
    {
        return 0;
    }
    wp = (px)((ux)wp + size);
    ((ux *)hb)[2] = (ux)np;
    ((ux *)hb)[3] = (ux)wp;
    return p;
}

// 提前提交
// （HB基址，大小）
// 返回布尔BOOL
BOOL ke_heat_rush(HEATBASE hb, ux size)
{
    px ed = (px)(((ux *)hb)[2]);
    px np = (px)(((size + 4095) bitand(compl(ux) 0xFFF)) + (ux)ed);
    LPVOID b = VirtualAlloc(ed, (SIZE_T)((ux)np - (ux)ed), MEM_COMMIT, PAGE_READWRITE);
    if (b)
    {
        ((ux *)hb)[2] = (ux)np;
        return TRUE;
    }
    else
    {
        return FALSE;
    }
}

// 重置空间
// （HB基址，标志）
// 注意失败可能也会破坏数据
BOOL ke_heat_flush(HEATBASE hb, KFLAGS flags)
{
    ux *p = (ux *)hb;
    ux size = p[1];
    LPVOID g = (LPVOID)VirtualFree((LPVOID)hb, (SIZE_T)size, MEM_DECOMMIT);
    if (g == NULL)
    {
        return FALSE;
    }
    g = VirtualAlloc((LPVOID)hb, (SIZE_T)AHEAD, MEM_COMMIT, PAGE_READWRITE);
    if (g == NULL)
    {
        return FALSE;
    }
    p[0] = flags;
    p[1] = size;
    p[2] = (ux)p + AHEAD;
    p[3] = (ux)((ux)p + 4 * sizeof(ux));
    return TRUE;
}

// 释放内存
// （HB基址）
// 用 VirtualFree 效果一样
BOOL ke_heat_release(HEATBASE hb)
{
    return VirtualFree(hb, 0, MEM_RELEASE);
}
