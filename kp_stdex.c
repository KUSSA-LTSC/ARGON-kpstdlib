// kp_stdex.c

/*
;KUSSA's standard library
;源码可见，仅供免费教育研究和学习
;Copyright (c) 2026-8086 KUSSA. All rights reserved.
*/

// kpstdlib的C 基础拓展の代码部分

/*
    版本号不一定和主文件同步，需要检查或者尝试编译
*/

#include "kpstdlib.h"

#include <stdio.h>
#include <string.h>
#include <wchar.h>

#include <windows.h>

// 内部包含：

#include "kp_zini.c"

// 通用部分：

// 设置当前目录函数
// 初始化时候可以用，禁止多线程
// 只能判断返回 0为失败！
ux ke_stcdir(void)
{

    wt filename[MAX_PATH];

    // 强制临时变量
    // 获取文件名
    ux n = GetModuleFileNameW(nl, filename, MAX_PATH);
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
    wt *p = wcsrchr(filename, L'\\');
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

// 更新日志：

/*

2026年11月13日

    新建 kp_stdex.c等文件
    这是 kpstdlib C基础拓展层，内部包含 kp_zini.c等文件
    版本 0.1.12.2611 ，C 部分未完整测试

2026年11月14日

    完善 zini ：
        1.重新整理函数声明
        2.规范函数行为
        3.生成代码并进行测试
    更新版本号至 0.1.14.2611
    没有新增任何 nasm 代码
    进一步完善 kpstdlib 的部分 string 函数的声明

2026年11月15日

    关于 zini ：其实是我打错字啦，应该是 ezini才对，不过懒得改，现在这名字也不错

2026年11月21日

    zini：终于可以解析数字了
    还让 ai 帮我写了个测试，目前看都通过了，不过我有这些还远远不够去写软件
    啊，注释还没补上去呢

2026年11月27日

    进行了一些破坏性的名字更改，为了让名字更统一和容易辨认

2026年12月4日

    新增 ke_zini_cpydir
    修改 zini_load函数，现在升级为 win32api 版本，不再依赖标准库
    行为略有不同，取消了检查，返回值只保证 0失败，注释保留旧版

2026年12月5日

    新增宽字符转 utf-8以及宽字符的 strlen 两个函数的声明

*/
