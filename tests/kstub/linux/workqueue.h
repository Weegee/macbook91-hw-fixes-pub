/* SPDX-License-Identifier: GPL-2.0-only */
#ifndef MB91_STUB_WORKQUEUE_H
#define MB91_STUB_WORKQUEUE_H
#include <stdbool.h>
struct work_struct { int unused; };
struct delayed_work { struct work_struct work; void (*fn)(struct work_struct *); };
#define INIT_DELAYED_WORK(w, f) ((w)->fn = (f))
bool schedule_delayed_work(struct delayed_work *w, unsigned long delay);
bool cancel_delayed_work_sync(struct delayed_work *w);
unsigned long msecs_to_jiffies(unsigned int ms);
#endif
