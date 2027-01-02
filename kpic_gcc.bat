:: kpic_gcc.bat
@echo off
chcp 65001 >nul
echo kpic_gcc.bat 构建脚本 (GCC/MSVCRT)

set "ORIG=%CD%"
cd /d "%~dp0"

set "DIST=.dist"
set "MERGED_H=%DIST%\KPSTDLIB.OBJ.H"
set "LIB_OBJ=%DIST%\kpstdlib.obj"

if not exist "%DIST%" mkdir "%DIST%"

echo === 0. 合并头文件 ===
python combine.py .h\kpstdlib.h "%MERGED_H%" >nul
if errorlevel 1 goto :fail

echo === 1. 汇编核心库 ===
nasm -f win64 src\kpstdlib.asm -o kp_nasm.obj -I src\.inc\ -I src\ -I .h\
if errorlevel 1 goto :fail

echo === 2. 编译 C 拓展库 ===
gcc -O1 -mtune=intel -fno-stack-protector -fno-ident -finput-charset=UTF-8 -fexec-charset=UTF-8 -D_WIN32_WINNT=0x0600 -DWINVER=0x0600 -Wall -Wextra -I .h\ -I src\.stdex\ -c src\.stdex\kp_stdex.c -o kp_stdex.obj
if errorlevel 1 goto :fail

echo === 3. 合并为一个完整的 kpstdlib.obj ===
ld -r -o "%LIB_OBJ%" kp_nasm.obj kp_stdex.obj
if errorlevel 1 goto :fail

del kp_nasm.obj
del kp_stdex.obj

echo === 4. 编译业务代码并链接生成 test.exe ===
gcc -O1 -mtune=intel -D_WIN32_WINNT=0x0600 -DWINVER=0x0600 -static-libgcc -I .h\ -I src\.stdex\ test.c "%LIB_OBJ%" -o test.exe -Wl,--subsystem,console -Wl,--major-subsystem-version,6 -Wl,--minor-subsystem-version,1 -lkernel32 -luser32 -lgdi32
if errorlevel 1 goto :fail

if exist test.obj del test.obj

echo === 全部成功 ===
cd /d "%ORIG%"
pause
goto :eof

:fail
echo === 构建失败，请检查报错 ===
cd /d "%ORIG%"
pause
exit /b 1