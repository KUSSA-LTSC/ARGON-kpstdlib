// kp_heat.c

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#include "kpstdlib.h"

HEATBASE ke_heat_create(KFLAGS flags, ux size)
{
    (void)flags;
    SIZE_T AHEAD = 16 * 4096;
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