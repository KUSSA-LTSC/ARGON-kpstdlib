// kp_stdex.h

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#ifndef KP_STDEX_H

#define KP_STDEX_H

#include "kpstddef.h"

#include <stdio.h>
#include <string.h>
#include <wchar.h>

#include <windows.h>

// 内部包含：

#include "zini\kp_zini.h"
#include "heat\kp_heat.h"

// 通用部分：

// 设置当前目录函数
// 初始化时候可以用，禁止多线程
// 只能判断返回 0为失败！
ux ke_stcdir(void);

#endif