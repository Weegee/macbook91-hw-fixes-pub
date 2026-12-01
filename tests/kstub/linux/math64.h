/* SPDX-License-Identifier: GPL-2.0-only */
/* User-space stand-ins for the kernel helpers macbook91_backlight.c uses (tests only). */
#ifndef MB91_STUB_MATH64_H
#define MB91_STUB_MATH64_H
#include <stdint.h>
typedef uint32_t u32;
typedef uint64_t u64;
static inline u64 div64_u64(u64 a, u64 b) { return a / b; }
static inline u64 mul_u64_u64_div_u64(u64 a, u64 b, u64 c)
{
	return (u64)(((unsigned __int128)a * b) / c);
}
#define clamp_t(type, val, lo, hi) \
	((type)(val) < (type)(lo) ? (type)(lo) : (type)(val) > (type)(hi) ? (type)(hi) : (type)(val))
#endif
