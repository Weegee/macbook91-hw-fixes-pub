/* SPDX-License-Identifier: GPL-2.0-only */
#ifndef MB91_STUB_BACKLIGHT_H
#define MB91_STUB_BACKLIGHT_H
#include <linux/math64.h>
#define BACKLIGHT_PLATFORM 2
#define BACKLIGHT_SCALE_NON_LINEAR 2
struct device { int unused; };
struct backlight_properties { int brightness, max_brightness, type, scale; };
struct backlight_device { struct backlight_properties props; struct device dev; };
struct backlight_ops {
	int (*update_status)(struct backlight_device *);
	int (*get_brightness)(struct backlight_device *);
};
struct backlight_device *backlight_device_get_by_name(const char *name);
int backlight_device_set_brightness(struct backlight_device *bd, unsigned long brightness);
struct backlight_device *backlight_device_register(const char *name, struct device *dev, void *data,
	const struct backlight_ops *ops, const struct backlight_properties *props);
void backlight_device_unregister(struct backlight_device *bd);
void put_device(struct device *dev);
static inline int backlight_get_brightness(const struct backlight_device *bd) { return bd->props.brightness; }
#define IS_ERR(p) ((p) == 0)
#define PTR_ERR(p) (-1L)
#endif
