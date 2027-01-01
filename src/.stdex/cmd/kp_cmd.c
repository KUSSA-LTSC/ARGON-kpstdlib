// kp_cmd.c

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#include "kpstdlib.h"

HANDLE ke_cmd_get(kk)
{
    if (GetStdHandle(STD_OUTPUT_HANDLE) != NULL)
    {
        return GetStdHandle(STD_OUTPUT_HANDLE);
    }
    BOOL b = AttachConsole(ATTACH_PARENT_PROCESS);
    if (b)
    {
        return GetStdHandle(STD_OUTPUT_HANDLE);
    }
    else if (AllocConsole())
    {
        return GetStdHandle(STD_OUTPUT_HANDLE);
    }
    return NULL;
}

BOOL ke_cmd_utf8(kk)
{
    BOOL out = SetConsoleOutputCP(CP_UTF8);
    BOOL in = SetConsoleCP(CP_UTF8);
    return (out and in) ? TRUE : FALSE;
}

ux ke_cmd_out(HANDLE hout, const wt *str)
{
    ux a = 0;
    WriteConsoleW(hout, str, (DWORD)kp_wcslen(str), (LPDWORD)&a, NULL);
    return a;
}