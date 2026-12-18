; kp_zreg.inc

; Copyright (c) 2026-8086 KUSSA. All rights reserved.

; 搁置中：一个类似注册表的简单链表

; 设计说明：

    ; 头，参考模板，至少包含文件头标识，版本号，表偏移，写指针
    ; 表，先默认只有一张吧，目前就先紧挨着头，第一个根目录指针，第一个根目录键名，不推荐在根目录写键名
    ; 标准目录，至少包含四项，下一个同级目录，第一个子目录，名称字符串，第一个键名
    ; 标准键名，至少包含三项，下一个键名，键值类型，键名字符串，后面根据不同类型不一样
    ; 接口函数打算用反斜杠(\) 来当分隔符，只有大小写字母和"_-+.!" 这些是合法字符，" " 空格不合法
    ; 根目录强制传 "ROCK:\" ，不然不认

%ifndef KP_ZREG_INC

%define KP_ZREG_INC

%define KP_ZREG_HDR_MAGIC          0x464745525A5F504B
%define KP_ZREG_HDR_VERSION_OFFSET 8
%define KP_ZREG_HDR_VERSION_NUMBER 1
%define KP_ZREG_HDR_TABLEOFF       16
%define KP_ZREG_HDR_WRITEOFF       24
%define KP_ZREG_HDR_TABLEOFF_VAL   32

%define KP_ZREG_TBL_ROOTDIR        0
%define KP_ZREG_TBL_ROOTKEY        8

%define KP_ZREG_DIR_SAMEFATHER     0
%define KP_ZREG_DIR_FIRSTCHILD     8
%define KP_ZREG_DIR_NAMEOFF        16
%define KP_ZREG_DIR_FIRSTKEY       24

%define KP_ZREG_KEY_NEXTKEY        0
%define KP_ZREG_KEY_TYPE           8
%define KP_ZREG_KEY_NAMEOFF        16
%define KP_ZREG_KEY_VALOFF         24

KP_ZREG_HDR_TEMPLATE:

    .magic        dq KP_ZREG_HDR_MAGIC
    .version      dq KP_ZREG_HDR_VERSION_NUMBER
    .table_offset dq KP_ZREG_HDR_TABLEOFF_VAL
    .p_write      dq 0

KP_ZREG_HDR_TEMPLATE_END:

KP_ZREG_TBL_TEMPLATE:

    .rock_dir dq 0
    .rock_key dq 0

KP_ZREG_TBL_TEMPLATE_END:

KP_ZREG_DIR_TEMPLATE:

    .same_father dq 0
    .first_child dq 0
    .name_offser dq 0
    .first_key   dq 0

KP_ZREG_DIR_TEMPLATE_END:

KP_ZREG_KEY_TEMPLATE:

    .next_key dq 0
    .key_type dq 0
    .key_name dq 0
    .key_val  dq 0

KP_ZREG_KEY_TEMPLATE_END:

%endif