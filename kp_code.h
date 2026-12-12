// kp_code.h

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#ifndef KP_CODE_H

#define KP_CODE_H

#include "kpstddef.h"

// utf8变成宽字符
// （源，源长，目标，目标长）
// 源长是负数自动算，目标长必须是源长的2倍及以上
// 返回值：错误（空指针，长度不够，字符错误）为0
// 成功返回的是末尾宽字符\0的地址（2026年11月29日）
wt *kp_u8wc(const uc *src, ux srclen, wt *dst, ux dstlen);

//  utf16let8主函数
// （源，字符数，目标，目标长字节数）
// 源长是负数自动算，目标长必须是源长的2倍及以上
// 返回值：错误（空指针，长度不够，字符错误）为0
//  成功返回的是末尾字节\0的地址
uc *kp_wcu8(const wt *src, ux srclen, uc *dst, ux dstlen);

#endif