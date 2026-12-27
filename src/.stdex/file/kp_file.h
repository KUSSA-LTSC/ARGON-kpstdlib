// kp_file.h

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#ifndef KP_FILE_H
#define KP_FILE_H

#include "kpstdlib.h"

// 打开文件
// （文件名，共享模式，创建模式）
// 默认填可读写，没有继承，常规属性，没有模板
HANDLE ke_file_open(LPCWSTR lpFileName, DWORD dwShareMode, DWORD dwCreateDescription);

// 读文件
// （句柄，缓冲区，读取字节数，实际读取字节数）
// 默认没有异步，支持超过 4GB的文件
BOOL ke_file_read(HANDLE hFile, LPVOID lpBuffer, ux nNumberOfBytesRead, ux *lpNumberOfBytesRead);

BOOL ke_file_close(HANDLE hFile);

#endif