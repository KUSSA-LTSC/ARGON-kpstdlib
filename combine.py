#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
combine.py  (放在仓库根)

只做文本级 include 合并：
  - 展开项目内 #include "..."
  - 原样保留 #include <...>
  - 不展开宏、不求值 #if/#ifndef、保留所有 #define 和 include guard 原文
  - 靠 #ifndef 宏名去重，处理 kp_zini.h -> kpstdlib.h 的环

用法：
    python combine.py .h\kpstdlib.h .h\KPSTDLIB_all.h
"""

import re
import sys
import datetime
from pathlib import Path

# 脚本所在目录 = 仓库根（combine.py 在根目录）
ROOT = Path(__file__).resolve().parent

# 按优先级搜索：当前文件所在目录优先，再依次这些
SEARCH_DIRS = [
    ROOT,
    ROOT / ".h",
    ROOT / "src",
    ROOT / "src" / ".stdex",
    ROOT / "src" / ".stdex" / "zini",
    ROOT / "src" / ".inc",
]

HEADER_TEMPLATE = """\
// ============================================================================
// {filename}
//
// 本文件由脚本自动生成，请勿直接编辑。
// This file is auto-generated. DO NOT EDIT.
//
// 入口头文件 (entry) : {entry}
// 生成工具   (tool)  : combine.py
// 生成时间   (time)  : {time}
// 合并策略   (merge) : 仅展开项目内 #include "..."；保留 #include <...>；
//                      不展开宏、不求值条件编译，所有 #define/#if/#ifndef
//                      按原文保留。
// ============================================================================
"""


def normalize(name: str) -> str:
    return name.replace("\\", "/")


def find_header(name: str, current_dir: Path):
    name = normalize(name)
    candidates = [current_dir / name]
    for d in SEARCH_DIRS:
        candidates.append(d / name)
    for p in candidates:
        try:
            if p.is_file():
                return p.resolve()
        except OSError:
            continue
    return None


def get_guard(path: Path):
    with path.open("r", encoding="utf-8", errors="ignore") as f:
        for i, line in enumerate(f):
            if i > 20:
                break
            m = re.match(r"\s*#\s*ifndef\s+([A-Za-z_]\w*)", line)
            if m:
                return m.group(1)
    return None


def merge(path: Path, out: list, seen: set, stack: list):
    guard = get_guard(path)
    if guard and guard in seen:
        return
    if guard:
        seen.add(guard)

    key = str(path.resolve())
    if key in stack:
        return
    stack.append(key)

    current_dir = path.parent
    with path.open("r", encoding="utf-8") as f:
        for line in f:
            m = re.match(r'\s*#\s*include\s+"([^"]+)"', line)
            if m:
                included = find_header(m.group(1), current_dir)
                if included:
                    merge(included, out, seen, stack)
                    continue
                print(f"[warn] 找不到头文件: {m.group(1)} (来自 {path})",
                      file=sys.stderr)
            out.append(line)
    stack.pop()


def main():
    if len(sys.argv) < 3:
        print("用法: python combine.py <入口> <输出>", file=sys.stderr)
        sys.exit(1)

    entry = Path(sys.argv[1])
    output = Path(sys.argv[2])

    if not entry.is_file():
        print(f"[error] 入口文件不存在: {entry}", file=sys.stderr)
        sys.exit(1)

    lines = []
    seen = set()
    merge(entry, lines, seen, [])

    header = HEADER_TEMPLATE.format(
        filename=output.name,
        entry=entry.as_posix(),
        time=datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
    )

    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("w", encoding="utf-8", newline="\n") as f:
        f.write(header)
        f.write("\n")
        for line in lines:
            f.write(line)

    print(f"[ok] 合并完成 -> {output}")
    print(f"     入口: {entry}")
    print(f"     去重 guard: {len(seen)}")


if __name__ == "__main__":
    main()