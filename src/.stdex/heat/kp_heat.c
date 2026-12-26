// kp_heat.c

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#include "kpstdlib.h"

static SIZE_T AHEAD = 16 * 4096;

// 据说是竞技场
// （标志，大小）
// 默认至少申请64KB，否则提交64KB
HEATBASE ke_heat_create(KFLAGS flags, ux size)
{

    if (size < AHEAD)
    {
        size = AHEAD;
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