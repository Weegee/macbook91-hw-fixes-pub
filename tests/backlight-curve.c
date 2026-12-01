// SPDX-License-Identifier: GPL-2.0-only
/*
 * User-space test of the brightness curve in kernel/macbook91_backlight.c:
 * builds the module source against the stand-in headers in tests/kstub and
 * checks mb91_to_raw() and mb91_from_raw() for several intel_backlight
 * maxima. Prints one line per failed property and exits 1 on any failure.
 * Build and run: tests/run-tests.sh (check "backlight curve: ...").
 */
#include <math.h>
#include "../kernel/macbook91_backlight.c"

/* Link stand-ins; the curve functions never call them. */
struct backlight_device *backlight_device_get_by_name(const char *n) { (void)n; return 0; }
int backlight_device_set_brightness(struct backlight_device *b, unsigned long v) { (void)b; (void)v; return 0; }
struct backlight_device *backlight_device_register(const char *n, struct device *d, void *p,
	const struct backlight_ops *o, const struct backlight_properties *pr) { (void)n; (void)d; (void)p; (void)o; (void)pr; return 0; }
void backlight_device_unregister(struct backlight_device *b) { (void)b; }
void put_device(struct device *d) { (void)d; }
int dmi_check_system(const struct dmi_system_id *l) { (void)l; return 0; }
bool schedule_delayed_work(struct delayed_work *w, unsigned long d) { (void)w; (void)d; return true; }
bool cancel_delayed_work_sync(struct delayed_work *w) { (void)w; return true; }
unsigned long msecs_to_jiffies(unsigned int ms) { return ms; }

/* CIE 1976 L* (0..100) to relative luminance (0..1), in floating point. */
static double cie_y(double l)
{
	return l <= 8.0 ? l / 903.3 : pow((l + 16.0) / 116.0, 3.0);
}

int main(void)
{
	static const u32 maxima[] = { 1, 2, 100, 255, 1388, 4882, 65535, 4294967295u };
	int bad = 0;

	for (unsigned i = 0; i < sizeof(maxima) / sizeof(maxima[0]); i++) {
		u32 max = maxima[i], prev = 0;

		if (mb91_to_raw(0, max) != 0) {
			printf("max %u: level 0 is not off\n", max); bad++;
		}
		if (mb91_to_raw(MB91_LEVELS, max) != max) {
			printf("max %u: top level is not max\n", max); bad++;
		}
		for (u32 v = 1; v <= MB91_LEVELS; v++) {
			u32 r = mb91_to_raw(v, max);
			double ref = cie_y(100.0 * v / MB91_LEVELS) * max;

			if (r < 1 || r > max || r < prev) {
				printf("max %u: level %u gives %u (previous %u)\n", max, v, r, prev); bad++;
			}
			if (fabs((double)r - ref) > 1.0 && !(r == 1 && ref < 1.0)) {
				printf("max %u: level %u gives %u, CIE L* wants %.2f\n", max, v, r, ref); bad++;
			}
			if (mb91_to_raw(mb91_from_raw(r, max), max) != r) {
				printf("max %u: raw %u does not round-trip\n", max, r); bad++;
			}
			prev = r;
		}
		if (mb91_from_raw(0, max) != 0) {
			printf("max %u: raw 0 is not level 0\n", max); bad++;
		}
		if (bad > 20)
			break;
	}
	printf("%s\n", bad ? "FAIL" : "ok");
	return bad ? 1 : 0;
}
