// kp_zini.c

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#ifndef KP_ZINI_C

#define KP_ZINI_C

#include "kpstdlib.h"

#include <stdio.h>
#include <string.h>
#include <wchar.h>

#include <windows.h>

// 自我包含
#include "kp_zini.h"

// 旧版实现保留
// 打开配置文件函数
// 默认已经设置了目录或者提供了完整的文件名
// （标志，文件名，缓冲区，缓冲区长度）
// 标志默认填 0就好，失败返回 0
/*
ux ke_zini_load(ux bitmap, const wt *filename, uc *bu, ux buflen)
{
    (void)bitmap;
    if (not buflen)
    {
        return 0;
    }
    FILE *fp = _wfopen(filename, L"rt");
    {
        if (fp == NULL)
        {
            // kp_error(nl, L"打开文件失败");
            return 0;
        }
    }
    size_t readsize = fread(bu, 1, buflen - 1, fp);
    {
        ui ch = fgetc(fp);
        if (readsize == buflen - 1 && ch != EOF)
        {
            // kp_error(nl, L"文件太大");
            fclose(fp);
            return 0;
        }
        // ungetc(ch, fp);

        bu[readsize] = '\0';
        fclose(fp);
    }
    if (not ke_zini_verify(bu, kp_strlen(bu)))
    {
        // kp_error(nl, L"错误的配置文件");
        return 0;
    }
    return 1;
}
*/

// 打开配置文件函数
// 默认已经设置了目录或者提供了完整的文件名
// （标志，文件名，缓冲区，缓冲区长度）
// 标志默认填 0就好，失败返回 0
ux ke_zini_load(ux bitmap, const wt *filename, uc *bu, ux buflen)
{
    (void)bitmap;
    if (not buflen)
    {
        return 0;
    }
    HANDLE h = CreateFileW(filename, GENERIC_READ, FILE_SHARE_READ | FILE_SHARE_WRITE, NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
    if (h == INVALID_HANDLE_VALUE)
    {
        return 0;
    }

    LARGE_INTEGER filesize;
    BOOL b = GetFileSizeEx(h, &filesize);
    if (not b)
    {
        CloseHandle(h);
        return 0;
    }

    if ((ux)filesize.QuadPart >= buflen or filesize.QuadPart == 0 or filesize.QuadPart > (ui)-1)
    {
        CloseHandle(h);
        return 0;
    }
    DWORD readsize = 0;
    b = ReadFile(h, bu, (ui)filesize.QuadPart, &readsize, NULL);
    if (not b){
        CloseHandle(h);
        return 0;
    }
    if (readsize != (ui)filesize.QuadPart)
    {
        CloseHandle(h);
        return 0;
    }
    CloseHandle(h);
    *(bu + readsize) = 0;
    return (ux)filesize.QuadPart;
}

// 检查配置文件函数
// （缓冲区指针，字符串长）
// 合法 Kikuri 配置文件返回 1，非法返回 0
ux ke_zini_verify(const uc *zone, ux zlen)
{
    if (*zone == 0)
    {
        return 0;
    }
    ux a = kp_strstr("{Kikuri}", (ux)-1, zone, zlen);
    if (a == 0)
    {
        return 0;
    }
    ux b = kp_strstr("/ENDS/", (ux)-1, (uc *)((ux)zone) + a, zlen - a);
    if (b == 0)
    {
        return 0;
    }
    ux c = kp_strstr(":Hiroi:", (ux)-1, (uc *)((ux)zone + a), b);
    if (c == 0)
    {
        return 0;
    }
    b = b - c;
    a = a + c;
    b = kp_strstr("/ENDL/", (ux)-1, (uc *)((ux)zone) + a, b);
    if (b == 0)
    {
        return 0;
    }
    c = kp_strstr("<EnableConfiguration>", (ux)-1, (uc *)((ux)zone + a), b);
    if (c == 0)
    {
        return 0;
    }
    return 1;
}

// 解配置文件函数
// （缓冲区，段名，标签，键名）
// 返回文本指针，失败返回 0
uc *ke_zini_locate(rp zone, rp section, rp label, rp key)
{
    ux zlen = kp_strlen(zone);
    ux a = kp_strstr(section, (ux)-1, zone, zlen);
    if (a == 0)
    {
        return 0;
    }
    zlen = kp_strstr("/ENDS/", (ux)-1, (uc *)((ux)zone + a), zlen - a);
    if (zlen == 0)
    {
        return 0;
    }
    ux b = kp_strstr(label, (ux)-1, (uc *)((ux)zone + a), zlen);
    if (b == 0)
    {
        return 0;
    }
    zlen = zlen - b;
    a = a + b - 1;
    zlen = kp_strstr("/ENDL/", (ux)-1, (uc *)((ux)zone + a), zlen);
    if (zlen == 0)
    {
        return 0;
    }
    ux c = kp_strstr(key, (ux)-1, (uc *)((ux)zone + a), zlen);
    if (c == 0)
    {
        return 0;
    }
    a = a + c;
    zlen = zlen - c;
    b = kp_strchr(0, (uc *)((ux)zone + a), zlen, '=');
    if (b == 0)
    {
        return 0;
    }
    zlen = zlen - b;
    a = a + b;
    c = kp_strchr(0, (uc *)((ux)zone + a), zlen, '[');
    if (c == 0)
    {
        return 0;
    }
    return (uc *)((ux)zone + a + c);
}

// 找到键值后复制字符串
// （键值指针，标志，目标缓冲区，目标缓冲区长度）
// 标志目前给 0就可以
// 成功返回指针，失败或空内容返回 0
uc *ke_zini_cpystr(const uc *src, ux bitmap, uc *dst, ux dstlen)
{
    (void)bitmap;
    ux a = kp_strchr(0, src, (ux)-1, ']') - 1;
    if (a == (ux)-1 or a == 0 or a >= dstlen)
    {
        return 0;
    }
    kp_movsb(src, a, dst, dstlen);
    dst[a] = 0;
    return (uc *)((ux)src + a);
}

// 子函数：找到键值后转换成无符号数字
// （键值起始指针，长度）
kp ke_zini_vatou(const uc *src, ux srclen)
{
    if (kp_chks_atou(src, srclen) == 0)
    {
        return (kp){0, 0};
    }
    return (kp){1, kp_atou(src, srclen)};
}

// 子函数：找到键值后转换成有符号数字
// （键值起始指针，长度）
kp ke_zini_vatoi(const uc *src, ux srclen)
{
    if (kp_chks_atoi(src, srclen) == 0)
    {
        return (kp){0, 0};
    }
    return (kp){1, (ux)kp_atoi(src, srclen)};
}

// 键值变成无符号数字
// （缓冲区，段，标签，键名）
// 注意返回的是kp结构体
kp ke_zini_atou(rp zone, rp section, rp label, rp key)
{
    uc *a = ke_zini_locate(zone, section, label, key);
    if (a == 0)
    {
        return (kp){0, 0};
    }
    ux b = kp_strchr(0, a, (ux)-1, ']');
    if (b == 0)
    {
        return (kp){0, 0};
    }
    return ke_zini_vatou(a, b - 1);
}

// 键值变成有符号数字
// （缓冲区，段，标签，键名）
// 注意返回的是kp结构体
kp ke_zini_atoi(rp zone, rp section, rp label, rp key)
{
    uc *a = ke_zini_locate(zone, section, label, key);
    if (a == 0)
    {
        return (kp){0, 0};
    }
    ux b = kp_strchr(0, a, (ux)-1, ']');
    if (b == 0)
    {
        return (kp){0, 0};
    }
    return ke_zini_vatoi(a, b - 1);
}

// 找到键值后复制以管道符结尾字符串
// （键值指针，标志，目标缓冲区，目标缓冲区长度）
// 标志目前给 0就可以
// 成功返回指针，失败或空内容返回 0
// 推荐给路径使用
uc *ke_zini_cpydir(const uc *src, ux bitmap, uc *dst, ux dstlen)
{
    (void)bitmap;
    ux a = kp_strchr(0, src, (ux)-1, '|') - 1;
    if (a == (ux)-1 or a == 0 or a >= dstlen)
    {
        return 0;
    }
    kp_movsb(src, a, dst, dstlen);
    dst[a] = 0;
    return (uc *)((ux)src + a);
}

#endif