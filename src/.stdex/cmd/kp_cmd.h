// kp_cmd.h

// Copyright (c) 2026-8086 KUSSA. All rights reserved.

#include <kpstdlib.h>

#ifndef KP_CMD_H
#define KP_CMD_H

HANDLE ke_cmd_get(kk);

BOOL ke_cmd_utf8(kk);

ux ke_cmd_out(HANDLE hout, const wt *str);

BOOL ke_cmd_outeds(HANDLE hout, ux argsize, px args);

HANDLE ke_cmd_hinput(kk);

BOOL ke_cmd_wait_key(HANDLE hin);

BOOL ke_cmd_pause(HANDLE hout);

#endif