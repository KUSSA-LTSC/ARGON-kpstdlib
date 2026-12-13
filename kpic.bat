@echo off
chcp 65001 >nul

set "ORIG=%CD%"
cd /d "%~dp0"

echo === 1. 汇编核心库 ===
nasm -f win64 src\kpstdlib.asm -o kp_nasm.obj -I src\.inc\ -I src\ -I .h\
if errorlevel 1 goto :fail

echo === 2. 编译 C 拓展库 ===
cl /nologo /O1 /favor:INTEL64 /utf-8 /c src\.stdex\kp_stdex.c /Fo:kp_stdex.obj /W4 /I .h\ /I src\.stdex\
if errorlevel 1 goto :fail

echo === 3. 合并为一个完整的 kpstdlib.obj ===
lib /nologo /out:kpstdlib.obj kp_nasm.obj kp_stdex.obj
if errorlevel 1 goto :fail

del kp_nasm.obj
del kp_stdex.obj

echo === 4. 编译业务代码并链接生成 test.exe ===
cl /nologo /O1 /favor:INTEL64 /utf-8 test.c kpstdlib.obj /I .h\ /I src\.stdex\ /link kernel32.lib user32.lib gdi32.lib
if errorlevel 1 goto :fail

del test.obj

echo === 全部成功 ===
cd /d "%ORIG%"
pause
goto :eof

:fail
echo === 构建失败，请检查报错 ===
cd /d "%ORIG%"
pause
exit /b 1