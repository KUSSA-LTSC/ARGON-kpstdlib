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

// 格式化控制台输出
BOOL ke_cmd_outeds(HANDLE hout, ux argsize, px args)
{
    // 申请内存
    HEATBASE hb = ke_heat_create(0, (ux)512 * 1024 * 1024);
    if (not hb)
    {
        // kp_error(0, L"调试：内存申请失败");
        return FALSE;
    }
    ke_heat_rush(hb, (ux)2 * 1024);
    // 复制原来的数组
    px argbak = ke_heat_apply(hb, argsize);
    if (kp_movsb(args, argsize, argbak, argsize) == 0)
    {
        // kp_error(0, L"调试：这咋能失败呢");
    }
    // 备份标志
    ux oriflags = ((ux *)argbak)[1];
    ((ux *)argbak)[1] = ((ux *)argbak)[1] bitor(ux) 1;
    ux prelen = (ke_if(1, (px)kp_streds, argsize, argbak)).koto;
    if (prelen == 0)
    {
        // 报错不输出
        ke_heat_release(hb);
        return FALSE;
    }
    // 还原标志
    ((ux *)argbak)[1] = oriflags;
    // 分配内存
    px firsteds = (px)ke_heat_apply(hb, prelen + 2);
    // 改写目标
    ((ux *)argbak)[2] = (ux)firsteds;
    // 移除长度检查
    ((ux *)argbak)[3] = (ux)-1;

    ke_if(1, (px)kp_streds, argsize, argbak);
    px widezone = ke_heat_apply(hb, (prelen * 2) + 2);
    if (not kp_u8wc(firsteds, (ux)-1, widezone, (prelen) * 2 + 2))
    {
        // kp_error(0, L"字符串转码出错");
        ke_heat_release(hb);
        return FALSE;
    }

    ke_cmd_out(hout, widezone);
    ke_heat_release(hb);

    return TRUE;
}

HANDLE ke_cmd_hinput(kk)
{
    return GetStdHandle(STD_INPUT_HANDLE);
}

BOOL ke_cmd_flushin(HANDLE hin)
{
    return FlushConsoleInputBuffer(hin);
}

BOOL ke_cmd_wait_key(HANDLE hin)
{
    INPUT_RECORD rec;
    DWORD n;
    // 检查句柄是否可用
    if (GetConsoleMode(hin, &n) == FALSE)
    {
        return FALSE;
    }
    ke_cmd_flushin(hin);
    while (TRUE)
    {
        ReadConsoleInputW(hin, &rec, 1, &n);
        if ((rec.EventType == KEY_EVENT) and(rec.Event.KeyEvent.bKeyDown))
        {
            return TRUE;
        }
    }
}

BOOL ke_cmd_pause(HANDLE hout)
{
    DWORD a;
    const wt *str = L"按任意键继续 . . . ";
    if (WriteConsoleW(hout,
                      str,
                      (DWORD)kp_wcslen(str),
                      &a,
                      NULL) == FALSE)
    {
        return FALSE;
    }
    HANDLE hin = ke_cmd_hinput();
    return ke_cmd_wait_key(hin);
}