// kp_stdex.c

/*
; KUSSA's standard library
; 源码可见，仅供免费学习，不保证代码质量
; Copyright (c) 2026-8086 KUSSA. All rights reserved.
*/

// kpstdlib的C 基础拓展の代码部分

/*
    版本号不一定和主文件同步，需要检查或者尝试编译
*/

#include "kpstdlib.h"
#include "kp_stdex.h"

// #include <stdio.h>
// #include <string.h>
// #include <wchar.h>

#include <windows.h>

// 内部包含：

#include "zini\kp_zini.c"
#include "heat\kp_heat.c"
#include "file\kp_file.c"
#include "cmd\kp_cmd.c"

// 通用部分：

// 设置当前目录函数
// 初始化时候可以用，禁止多线程
// 只能判断返回 0为失败！
ux ke_stcdir(void)
{

    wt filename[MAX_PATH];

    // 强制临时变量
    // 获取文件名
    ux n = GetModuleFileNameW(0, filename, MAX_PATH);
    // 处理
    { // 错误处理
        if (n == 0)
        {
            // kp_error(nl, L"拿文件名字时候出错");
            return 0;
        }
        // 文件名太长
        if (n >= MAX_PATH)
        {
            // kp_error(nl, L"文件名或路径太长");
            return 0;
        }
    }
    // 去掉文件名
    // wt *p = wcsrchr(filename, L'\\');
    wt *p = NULL;
    for (wt *q = filename; *q; q++)
    {
        if (*q == L'\\')
        {
            p = q;
        }
    }
    // 设置目录
    {
        if (p)
        {
            *(p + 1) = L'\0';
        }
        else
        {
            // kp_error(nl, L"文件名字里面没有反斜杠");
            return 0;
        }
        // 设置目录
        if (SetCurrentDirectoryW(filename) == 0)
        {
            // kp_error(nl, L"设置当前目录失败");
            return 0;
        }
    }

    return 1;
}

// 程序中止
// （句柄，退出码，错误信息，附加结构）
void ke_abort(HWND hWnd, ui exitcode, const uc *msg, px streds_vals)
{
    ux csize = 32 * 1024;
    HEATBASE hb = ke_heat_create(0, csize);
    ux size = 8 * 1024;
    ux wsize = 16 * 1024;
    if (!hb)
    {
        uc buf[64];
        wt wbuf[128];
        const uc *nbstr = (const uc *)"错误码：$u，程序退出……";
        kp_streds(nbstr, 0, buf, 64, exitcode);
        kp_u8wc(buf, (ux)-1, wbuf, 128);
        MessageBoxW((HWND)hWnd, L"申请内存失败，报错无法正常打印", L"错误", MB_OK | MB_ICONERROR);
        MessageBoxW(
            (HWND)hWnd,
            wbuf,
            L"程序退出……",
            MB_OK | MB_ICONERROR);
        ExitProcess((UINT)exitcode);
    }
    px p = ke_heat_apply(hb, size);
    kp_streds(msg, (ux)-1, (uc *)p, size, streds_vals);
    px pp = ke_heat_apply(hb, wsize);
    kp_u8wc(p, (ux)-1, (wt *)pp, wsize);
    MessageBoxW((HWND)hWnd, (wt *)pp, L"程序退出……", MB_OK | MB_ICONERROR);
    ke_heat_release(hb);
    ExitProcess((UINT)exitcode);
}

kp ke_if(int cond, void (*func)(void), ux argsize, px args)
{
    if (not cond)
    {
        return (kp){0, 0};
    }
    return (kp){1, kp_portal(func, argsize, args)};
}

// 更新日志：

/*

2026年12月4日

    新增 ke_zini_cpydir
    修改 zini_load函数，现在升级为 win32api 版本，不再依赖标准库
    行为略有不同，取消了检查，返回值只保证 0失败，注释保留旧版

2026年12月5日

    新增宽字符转 utf-8以及宽字符的 strlen 两个函数的声明

2026年12月19日

    剪切前面的部分更新日志，没有保留第一条

2026年12月27日

    我好懒啊，昨天都没写日志，算了就不写吧

*/
