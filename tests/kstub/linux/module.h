/* SPDX-License-Identifier: GPL-2.0-only */
#ifndef MB91_STUB_MODULE_H
#define MB91_STUB_MODULE_H
#include <errno.h>
#include <stdio.h>
#define __init
#define __exit
#define module_init(f) int (*mb91_stub_init)(void) = f
#define module_exit(f) void (*mb91_stub_exit)(void) = f
#define MODULE_DEVICE_TABLE(type, name)
#define MODULE_DESCRIPTION(s)
#define MODULE_LICENSE(s)
#define MODULE_VERSION(s)
#define pr_info(...) fprintf(stderr, __VA_ARGS__)
#define pr_warn(...) fprintf(stderr, __VA_ARGS__)
#define pr_err(...) fprintf(stderr, __VA_ARGS__)
#endif
