# ARGON‑kpstdlib

**KUSSA 的 NASM 与 MSVC Win64 标准库**  
*KUSSA's NASM and MSVC Win64 standard library*

**学习性质的项目，仍在开发中**  
*Learning project, work-in-progress*

**源码可见，无正式许可证**  
*Source-available, no formal license*

## Build 构建方式
```bash
cmd
chcp 65001
kpic.bat
```

**正式文档暂未编写。想了解函数如何调用，直接看 `.dist/KPSTDLIB.OBJ.H`；**  
*No formal documentation yet. To learn how to call the functions, see `.dist/KPSTDLIB.OBJ.H` (the merged header).*  
**其中开头的「严重警告」覆盖了返回值、崩溃、缓冲区等全局约定，具体函数请对照各自注释。**  
*Its opening "严重警告" section covers global conventions (return values, crashes, buffers); for each function, read its own comment.*

---
Copyright (c) 2026-8086 KUSSA. All rights reserved.