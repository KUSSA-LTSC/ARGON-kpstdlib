@echo off

chcp 65001 >nul

echo === 1. 汇编核心库 ===
:: 先生成单独的 asm obj
nasm -f win64 .\kpstdlib.asm -o .\kp_nasm.obj
if errorlevel 1 goto :fail

echo === 2. 编译 C 拓展库 ===
:: 生成单独的 C obj
cl /nologo /utf-8 /c kp_stdex.c /W4
if errorlevel 1 goto :fail

echo === 3. 合并为一个完整的 kpstdlib.obj ===
:: 使用 lib.exe 打包，直接输出为 kpstdlib.obj！
lib /nologo /out:kpstdlib.obj kp_nasm.obj kp_stdex.obj
if errorlevel 1 goto :fail

:: 删除中间产物，保持文件夹干净（可选）
del kp_nasm.obj
del kp_stdex.obj

echo === 4. 编译业务代码并链接生成 test.exe ===
:: 此时对外只有一个 kpstdlib.obj
cl /nologo /utf-8 test.c kpstdlib.obj /link kernel32.lib user32.lib gdi32.lib
if errorlevel 1 goto :fail

echo === 全部成功 ===
pause
goto :eof

:fail
echo === 构建失败，请检查报错 ===
pause
exit /b 1