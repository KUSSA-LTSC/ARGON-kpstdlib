; kpstdlib.inc
; KUSSA's standard library - 公开符号声明
; SPDX-License-Identifier: LicenseRef-KUDOS-Source-Available-2.5
;
; 用法：其他 asm 文件 %include "kpstdlib.inc" 即可访问所有公开符号。
; 注意：这里全部是 extern，定义在 kpstdlib.asm 的 global 里。

%ifndef KPSTDLIB_INC
%define KPSTDLIB_INC

; ============================================================
; 全局数据
; ============================================================
extern  bu          ; 数字转字符串内部缓冲区（22 字节）
extern  dlsbur      ; '$' 替换缓冲区（8 字节）

; ============================================================
; 字符串（x86 基础实现）
; ============================================================
extern  kp_strlen_fastcall_win64
extern  kp_strled_fastcall_win64
extern  kp_strcpy_fastcall_win64
extern  kp_strcpy_enddls_fastcall_win64
extern  kp_strend_fastcall_win64
extern  kp_strend_wthrnl_fastcall_win64
extern  kp_stredy_fastcall_win64
extern  kp_strchr_fastcall_win64
extern  kp_replace_single_dollar_symbol_wthcnt_fastcall_win64

; ============================================================
; SIMD 字符串
; ============================================================
extern  kp_simd_strlen_fastcall_win64
extern  kp_sse_strlen_fastcall_win64
extern  kp_sse2_strlen_fastcall_win64
extern  kp_avx2_strlen_fastcall_win64
extern  kp_ssse3_strchr_fastcall_win64
extern  kp_sse2_strcpy_fastcall_win64
extern  kp_avx2_strcpy_fastcall_win64
extern  kp_ermsb_fastcall_win64

; ============================================================
; 数字与进制转换
; ============================================================
extern  kp_prtnum_frmrcx_fastcall_win64
extern  kp_improved_prtnum_frmrcx_fastcall_win64
extern  kp_hex2ascii_fastcall_win64
extern  kp_ascii2hex_fastcall_win64
extern  kp_u64_hex2ascii_fastcall_win64

; ============================================================
; 文本格式化
; ============================================================
extern  kp_text_format_divide_fastcall_win64

; ============================================================
; 时间
; ============================================================
extern  kp_filetime_to_realtime_frmrax_ret_fastcall_win64
extern  kp_improved_filetime_to_realtime_calc_fastcall_win64
extern  kp_timefmt_fastcall_win64

; ============================================================
; 编码转换
; ============================================================
extern  kp_win32api_ezutf8t16le_fastcall_win64
extern  kp_win32api_ezutf16le2utf8_fastcall_win64
extern  kp_text_utf8t16le_main_fastcall_win64

; ============================================================
; Win32 API 封装 - 文件
; ============================================================
extern  kp_win32api_createfile_w_fastcall_win64
extern  kp_win32api_read_file_fastcall_win64
extern  kp_win32api_write_file_fastcall_win64
extern  kp_win32api_get_file_size_ex_fastcall_win64
extern  kp_win32api_set_file_pointer_ex_fastcall_win64
extern  kp_win32api_get_file_pointer_ex_fastcall_win64
extern  kp_win32api_close_handle_fastcall_win64
extern  kp_win32api_get_last_error_fastcall_win64

; ============================================================
; Win32 API 封装 - 内存
; ============================================================
extern  kp_win32api_virtual_alloc_fastcall_win64
extern  kp_win32api_virtual_free_fastcall_win64

; ============================================================
; Win32 API 封装 - 窗口 / 控制台
; ============================================================
extern  kp_win32api_msgbox_w_fastcall_win64
extern  kp_win32api_get_module_handle_w_fastcall_win64
extern  kp_win32api_get_console_window_fastcall_win64
extern  kp_win32api_get_foreground_window_fastcall_win64
extern  kp_win32api_find_window_w_fastcall_win64
extern  kp_win32api_get_std_handle_fastcall_win64
extern  kp_win32api_alloc_console_fastcall_win64

%endif ; KPSTDLIB_INC