:: kpic.bat
@echo off
chcp 65001 >nul
echo kpic.bat 构建脚本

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
cl /nologo /O1 /Zl /GS- /favor:INTEL64 /utf-8 /c src\.stdex\kp_stdex.c /Fo:kp_stdex.obj /W4 /I .h\ /I src\.stdex\
:: 我去你的微软，可爱的微软，算了代码能跑，虽然编译有警告，我就先放过你吧
if errorlevel 1 goto :fail

echo === 3. 合并为一个完整的 kpstdlib.obj ===
lib /nologo /out:"%LIB_OBJ%" kp_nasm.obj kp_stdex.obj
if errorlevel 1 goto :fail

del kp_nasm.obj
del kp_stdex.obj

echo === 4. 编译业务代码并链接生成 test.exe ===
cl /nologo /O1 /favor:INTEL64 /utf-8 test.c "%LIB_OBJ%" /I .h\ /I src\.stdex\ /link /SUBSYSTEM:CONSOLE kernel32.lib user32.lib gdi32.lib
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