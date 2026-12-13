// test_utf.c
// 仅测试 kp_u8wc / kp_wcu8 编码转换
// cl /nologo /utf-8 test_utf.c kpstdlib.obj /link kernel32.lib user32.lib
#include "kpstdlib.h"
#include <stdio.h>

// 打印缓冲区十六进制
static void hex_dump(const uc *buf, ux byte_len)
{
    for (ux i = 0; i < byte_len; i++)
    {
        printf("%02X ", buf[i]);
    }
    printf("\n");
}

static void whex_dump(const wt *buf, ux wchar_cnt)
{
    for (ux i = 0; i < wchar_cnt; i++)
    {
        printf("%04X ", (us)buf[i]);
    }
    printf("\n");
}

int main(void)
{
    kpicinit(0);
    // 测试用例：ASCII、中文、emoji(需要utf16代理对)
    const uc *src_u8 = u8"ABC 测试 🚀0123";

    wt w1[256];
    uc u8out[256];

    printf("=== 1. UTF‑8 → UTF‑16LE kp_u8wc ===\n");
    wt *wend = kp_u8wc(src_u8, -1, w1, sizeof(w1));
    if (wend == 0)
    {
        printf("kp_u8wc 失败!\n");
        return 1;
    }
    ux wcount = (ux)(wend - w1);
    printf("转换成功，宽字符数量 = %llu\n", wcount);
    printf("UTF‑16LE 码元：");
    whex_dump(w1, wcount);

    printf("\n=== 2. UTF‑16LE → UTF‑8 kp_wcu8 往返转换 ===\n");
    uc *u8end = kp_wcu8(w1, -1, u8out, sizeof(u8out));
    if (u8end == 0)
    {
        printf("kp_wcu8 失败!\n");
        return 1;
    }
    printf("输出UTF‑8字符串：%s\n", u8out);
    printf("输出字节hex：");
    hex_dump(u8out, kp_strlen(u8out));

    printf("\n=== 3. 边界：空字符串 ===\n");
    const uc *empty_u8 = u8"";
    wt w_empty[64];
    uc u8_empty[64];
    wt *we = kp_u8wc(empty_u8, -1, w_empty, sizeof(w_empty));
    uc *ue = kp_wcu8(w_empty, -1, u8_empty, sizeof(u8_empty));
    if (we && ue)
    {
        printf("空串ok, u8:[%s]\n", u8_empty);
    }
    else
    {
        printf("空串转换失败\n");
    }

    printf("\n=== 4. 手动构造坏代理对(高代理没有低代理)，测试错误返回 ===\n");
    // 0xD800 单独高代理，非法utf‑16
    wt bad_w[4] = {0xD800, 0x0000};
    uc bad_out[64];
    uc *bad_ret = kp_wcu8(bad_w, 1, bad_out, sizeof(bad_out));
    if (bad_ret == 0)
    {
        printf("非法代理对：正确返回0（失败）\n");
    }
    else
    {
        printf("非法代理对：BUG！没有返回失败\n");
    }

    printf("\nAll test done.\n");
    // 测试 streds
    {
        uc buff[256];
        uc medium[320];
        wt buff_w[256];
        uc *str = "这是一个测试文本$k，$s,$$,$u,$c,$u\0";
        ux a = (ux)-1;
        kp_itoa(a, medium);
        printf("%s\n", medium);
        ux b = kp_movsb(str, strlen(str), buff, 256);
        *(uc *)b = 0;
        kp_streds(buff, 0, medium, 320, "字符串", (ux)114514, (ux)'a', (ux)-1);
        kp_u8wc(medium, (ux)-1, buff_w, 256);
        printf("streds: %s\n", buff);
        printf("streds: %s\n", medium);
        kp_info(0, buff_w);
    }
    return 0;
}
