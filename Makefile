# SPDX-License-Identifier: GPL-3.0-or-later
# Package targets. Run from the repository root.
#
#   make check           hermetic tests (tests/run-tests.sh)
#   make dist            reproducible source tarball dist/NAME-VERSION.tar
#   make install         what macbook91-hw-fixes installs; its package() is
#                        exactly `make PREFIX=/usr DESTDIR="$pkgdir" install`,
#                        run from that tarball
#   make pot / make po   regenerate the message template / merge it into po/*.po
#   make srcinfo         regenerate packaging/arch/.SRCINFO
#   make arch-pkg        release build: the tarball's SHA256 must be the one
#                        pinned in packaging/arch/PKGBUILD
#   make arch-pkg-dev    build of an unreleased tree: tracked files as they are
#                        on disk, the pin replaced in the build copy only
#
# Packages are built in build/arch and copied to dist/. MAKEPKG_FLAGS passes
# options to makepkg (e.g. --syncdeps in CI).

NAME := macbook91-hw-fixes
VERSION := $(shell cat VERSION)
APPLESMC_PATCH := 0001-applesmc-charge-limit-through-BCLM.patch
# Installed under share/doc/NAME/ with the same paths as in the repository, so
# the relative links in README.md and docs/ work in the installed copy.
DOCS := docs/install.md docs/migrate.md docs/verify.md docs/brightness.md \
	docs/charge-limit.md docs/kernel-series.md docs/nvram.md docs/CHANGELOG.md docs/FINDINGS.md \
	docs/de/install.md docs/de/migrate.md docs/de/verify.md docs/de/brightness.md \
	docs/de/charge-limit.md docs/de/kernel-series.md docs/de/nvram.md docs/de/CHANGELOG.md docs/de/FINDINGS.md \
	docs/test-status.json docs/coverage.json docs/entwicklung/README.md

# Translations: po/LANG.po, installed as share/locale/LANG/LC_MESSAGES/NAME.mo
# (gettext, domain NAME). English is the source text.
LANGS := de
# The shell tools and the keywords that mark their translatable texts
# (gettext, t, nt, PASS, WARN, FAIL, INFO, err, usage_error, die, tsay).
POT_SOURCES := src/macbook91-hw-verify src/macbook91-hw-migrate src/kernel-series
POT_PYTHON := packaging/mkdist.py
POT_KEYWORDS := -kt:1 -knt:1,2 -kPASS:1 -kWARN:1 -kFAIL:1 -kINFO:1 -kerr:1 -kusage_error:1 -kdie:1 -ktsay:1

PREFIX ?= /usr
DESTDIR ?=
MAKEPKG_FLAGS ?=

.PHONY: check install dist srcinfo pot po arch-pkg arch-pkg-dev _arch-build

check:
	tests/run-tests.sh

install:
	install -Dm755 src/macbook91-hw-verify "$(DESTDIR)$(PREFIX)/bin/macbook91-hw-verify"
	install -Dm755 src/macbook91-hw-migrate "$(DESTDIR)$(PREFIX)/bin/macbook91-hw-migrate"
	sed -i 's/^VERSION=@PKGVER@$$/VERSION=$(VERSION)/' "$(DESTDIR)$(PREFIX)/bin/macbook91-hw-verify" "$(DESTDIR)$(PREFIX)/bin/macbook91-hw-migrate"
	install -Dm755 src/kernel-series "$(DESTDIR)$(PREFIX)/lib/$(NAME)/kernel-series"
	sed -i 's/@PKGVER@/$(VERSION)/' "$(DESTDIR)$(PREFIX)/lib/$(NAME)/kernel-series"
	install -Dm644 src/macbook91-hw-fixes-series.hook "$(DESTDIR)$(PREFIX)/share/libalpm/hooks/71-macbook91-hw-fixes-series.hook"
	install -Dm755 sleep/macbook91-lid-wake "$(DESTDIR)$(PREFIX)/lib/systemd/system-sleep/macbook91-lid-wake"
	install -Dm644 udev/60-macbook91-nvme-d3cold.rules "$(DESTDIR)$(PREFIX)/lib/udev/rules.d/60-macbook91-nvme-d3cold.rules"
	install -Dm644 kernel/macbook91_backlight.c "$(DESTDIR)$(PREFIX)/src/macbook91-backlight-$(VERSION)/macbook91_backlight.c"
	install -Dm644 kernel/Makefile "$(DESTDIR)$(PREFIX)/src/macbook91-backlight-$(VERSION)/Makefile"
	install -Dm644 kernel/TESTED-SERIES "$(DESTDIR)$(PREFIX)/src/macbook91-backlight-$(VERSION)/TESTED-SERIES"
	sed 's/@PKGVER@/$(VERSION)/' kernel/dkms.conf >kernel/dkms.conf.out
	install -Dm644 kernel/dkms.conf.out "$(DESTDIR)$(PREFIX)/src/macbook91-backlight-$(VERSION)/dkms.conf"
	rm -f kernel/dkms.conf.out
	set -e; d="$(DESTDIR)$(PREFIX)/src/macbook91-applesmc-$(VERSION)"; \
	for f in kernel/applesmc/upstream/*/applesmc.c; do \
		s=$$(basename $$(dirname $$f)); install -d "$$d/$$s"; \
		patch -s --fuzz=0 --no-backup-if-mismatch -o "$$d/$$s/applesmc.c" $$f kernel/applesmc/$(APPLESMC_PATCH); \
		chmod 644 "$$d/$$s/applesmc.c"; \
	done; \
	install -m644 kernel/applesmc/Makefile kernel/applesmc/$(APPLESMC_PATCH) kernel/applesmc/UPSTREAM.lock "$$d/"; \
	sed 's/@PKGVER@/$(VERSION)/' kernel/applesmc/dkms.conf >"$$d/dkms.conf"; \
	chmod 644 "$$d/dkms.conf"
	install -Dm644 README.md "$(DESTDIR)$(PREFIX)/share/doc/$(NAME)/README.md"
	install -Dm644 README.de.md "$(DESTDIR)$(PREFIX)/share/doc/$(NAME)/README.de.md"
	for f in $(DOCS); do install -Dm644 "$$f" "$(DESTDIR)$(PREFIX)/share/doc/$(NAME)/$$f"; done
	for l in $(LANGS); do \
		install -d "$(DESTDIR)$(PREFIX)/share/locale/$$l/LC_MESSAGES"; \
		msgfmt --check -o "$(DESTDIR)$(PREFIX)/share/locale/$$l/LC_MESSAGES/$(NAME).mo" po/$$l.po; \
	done

dist:
	python3 packaging/mkdist.py

# Regenerate the template and merge it into the catalogs (needs gettext).
pot:
	xgettext -L Shell --from-code=UTF-8 $(POT_KEYWORDS) --no-location --package-name=$(NAME) \
		--msgid-bugs-address=https://github.com/Weegee/macbook91-hw-fixes-pub/issues -o - $(POT_SOURCES) 2>/dev/null | \
		sed 's/charset=CHARSET/charset=UTF-8/' | LC_ALL=C.UTF-8 msggrep -v -K -e '^--$$' -e '^--no-pager$$' - | \
		sed -e '1,5d' -e '/^#, fuzzy$$/d' | sed -e '1i# SPDX-License-Identifier: GPL-3.0-or-later\n# Message catalog template of $(NAME).\n#' >po/$(NAME).pot
	xgettext -L Python --from-code=UTF-8 -k_ --no-location -o - $(POT_PYTHON) 2>/dev/null | sed 's/charset=CHARSET/charset=UTF-8/' | \
		msgcat --use-first po/$(NAME).pot - >po/$(NAME).pot.new && mv -f po/$(NAME).pot.new po/$(NAME).pot
	sed -i -e 's/^"Last-Translator: .*/"Last-Translator: none\\n"/' -e 's/^"Language-Team: .*/"Language-Team: none\\n"/' po/$(NAME).pot
po: pot
	for l in $(LANGS); do msgmerge -q --update --backup=none --no-location --no-wrap po/$$l.po po/$(NAME).pot; done

srcinfo:
	cd packaging/arch && makepkg --printsrcinfo > .SRCINFO

# The release build. The tarball holds no PKGBUILD, so pinning its checksum
# there does not change the tarball.
arch-pkg: dist
	@want=$$(sed -n "s/^sha256sums=('\([0-9a-f]*\)').*/\1/p" packaging/arch/PKGBUILD); \
	have=$$(cut -d' ' -f1 dist/$(NAME)-$(VERSION).tar.sha256); \
	if [ "$$want" != "$$have" ]; then \
		echo "make arch-pkg: error: the PKGBUILD pins sha256sums $$want, but the tarball is $$have" >&2; \
		echo "  Set sha256sums to $$have in packaging/arch/PKGBUILD, then run: make srcinfo && make arch-pkg" >&2; \
		exit 1; \
	fi
	$(MAKE) --no-print-directory _arch-build

arch-pkg-dev:
	python3 packaging/mkdist.py --allow-dirty
	$(MAKE) --no-print-directory _arch-build PIN=$$(cut -d' ' -f1 dist/$(NAME)-$(VERSION).tar.sha256)

# makepkg extracts into $$srcdir without clearing it, so build/arch is
# recreated every time and makepkg runs with --cleanbuild.
_arch-build:
	rm -rf build/arch
	mkdir -p build/arch
	cp packaging/arch/PKGBUILD packaging/arch/$(NAME).install dist/$(NAME)-$(VERSION).tar build/arch/
	if [ -n "$(PIN)" ]; then \
		sed -i "s/^sha256sums=('[0-9a-f]*')/sha256sums=('$(PIN)')/" build/arch/PKGBUILD; \
	fi
	cd build/arch && makepkg --cleanbuild --force --noconfirm $(MAKEPKG_FLAGS)
	cp build/arch/$(NAME)-$(VERSION)-*.pkg.tar.zst dist/
