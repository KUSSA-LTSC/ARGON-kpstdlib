// kp_time.h

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#ifndef KP_TIME_H

#define KP_TIME_H

#include "kpstddef.h"

// legacy_ft2rt函数重置版本
// （原filetime，结构体指针，标志位，UTC偏移-秒）
// 标志：bit0是否启用UTC偏移，bit1启用毫秒，bit2启用微秒
// 结构体unsigned long long，返回纯数字而不是文本
// （年，月，日，时，分，秒，毫秒，微秒）
// 48~64字节，毫秒和微秒需要通过标志位启用
// 默认是 UTC时间，如果需要北京时间，需要加上偏移
// 返回的是原来的ft，没有任何意义
ux kp_ft2rt(ux ft, ux *rt, ux bitmap, ux offset);

#endif