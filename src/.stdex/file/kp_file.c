// kp_file.c

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#include "kpstdlib.h"

// 打开文件
// （文件名，共享模式，创建模式）
// 默认填可读写，没有继承，常规属性，没有模板
HANDLE ke_file_open(LPCWSTR lpFileName, DWORD dwShareMode, DWORD dwCreateDescription)
{
    return CreateFileW(lpFileName, GENERIC_READ | GENERIC_WRITE, dwShareMode, NULL, dwCreateDescription, FILE_READ_ATTRIBUTES, NULL);
}

// 读文件
// （句柄，缓冲区，读取字节数，实际读取字节数）
// 默认没有异步，支持超过 4GB的文件
// 实际读取字节数的内容必须先初始化成全 0
// 这个函数只能在 8664 小端序上正常工作
BOOL ke_file_read(HANDLE hFile, LPVOID lpBuffer, ux nNumberOfBytesRead, ux *lpNumberOfBytesRead)
{
    if (nNumberOfBytesRead <= 0xFFFFFFFF)
    {
        return ReadFile(hFile, lpBuffer, (DWORD)nNumberOfBytesRead, (LPDWORD)lpNumberOfBytesRead, NULL);
    }
    ux a = 0;
    ux c = nNumberOfBytesRead;
    ux d = 0;
    px p = (px)lpBuffer;
    while (d + 0x80000000ULL < c)
    {
        ReadFile(hFile, p, (DWORD)0x80000000, (LPDWORD)&a, NULL);
        if (a == 0)
        {
            *lpNumberOfBytesRead = d;
            return FALSE;
        }
        d += a;
        p = (px)((ux)p + a);
    }
    c = c - d;
    if (c > 0)
    {
        ReadFile(hFile, p, (DWORD)c, (LPDWORD)&a, NULL);
        d += a;
    }
    *lpNumberOfBytesRead = d;
    return d == nNumberOfBytesRead;
}

BOOL ke_file_close(HANDLE hFile)
{
    return CloseHandle(hFile);
}