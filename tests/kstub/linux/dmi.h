/* SPDX-License-Identifier: GPL-2.0-only */
#ifndef MB91_STUB_DMI_H
#define MB91_STUB_DMI_H
enum { DMI_SYS_VENDOR = 1, DMI_PRODUCT_NAME = 2 };
struct dmi_strmatch { int slot; const char *substr; };
struct dmi_system_id { struct dmi_strmatch matches[4]; };
#define DMI_EXACT_MATCH(a, b) { (a), (b) }
int dmi_check_system(const struct dmi_system_id *list);
#endif
