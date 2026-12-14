#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Build the package's source tarball, byte-reproducibly.

Output: dist/NAME-VERSION.tar and .sha256 (or --out DIR). The tarball is what
packaging/arch/PKGBUILD pins, so it has to be the same bytes every time it is
built from the same inputs.

Contents, under NAME-VERSION/, laid out as in the repository so the Makefile's
`install` target works in both places: exactly the files in FILES plus the
upstream applesmc copies matching UPSTREAM, each of which must be tracked.
Unless --allow-dirty, a tracked file with uncommitted changes is refused,
because a release tarball holds committed content only.

Entries are sorted, owned by 0:0, mode 0755 for executables and 0644
otherwise, all with mtime 0. The tar is not compressed: gzip output depends on
the zlib implementation, and the pinned checksum has to hold on every machine.
Same scheme as packaging/mkdist.py in macbook91-facetimehd and -cs4208.
"""

from __future__ import annotations

import argparse
import gettext
import hashlib
import io
import os
import subprocess
import sys
import tarfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAME = "macbook91-hw-fixes"
FILES = (
    "src/macbook91-hw-migrate",
    "src/macbook91-hw-verify",
    "src/kernel-series",
    "src/macbook91-hw-fixes-series.hook",
    "sleep/macbook91-lid-wake",
    "kernel/macbook91_backlight.c",
    "kernel/Makefile",
    "kernel/dkms.conf",
    "kernel/TESTED-SERIES",
    "kernel/applesmc/0001-applesmc-charge-limit-through-BCLM.patch",
    "kernel/applesmc/Makefile",
    "kernel/applesmc/UPSTREAM.lock",
    "kernel/applesmc/dkms.conf",
    "udev/60-macbook91-nvme-d3cold.rules",
    "po/macbook91-hw-fixes.pot",
    "po/de.po",
    "docs/install.md",
    "docs/migrate.md",
    "docs/verify.md",
    "docs/brightness.md",
    "docs/charge-limit.md",
    "docs/kernel-series.md",
    "docs/nvram.md",
    "docs/de/install.md",
    "docs/de/migrate.md",
    "docs/de/verify.md",
    "docs/de/brightness.md",
    "docs/de/charge-limit.md",
    "docs/de/kernel-series.md",
    "docs/de/nvram.md",
    "docs/de/CHANGELOG.md",
    "docs/de/FINDINGS.md",
    "docs/CHANGELOG.md",
    "docs/FINDINGS.md",
    "docs/test-status.json",
    "docs/coverage.json",
    "docs/entwicklung/README.md",
    "Makefile",
    "VERSION",
    "LICENSE",
    "LICENSES/GPL-2.0-only.txt",
    "LICENSES/GPL-2.0-or-later.txt",
    "LICENSES/GPL-3.0-or-later.txt",
    "README.md",
    "README.de.md",
)
# One pristine applesmc.c per supported kernel series; a new series is a new
# directory, so these come from git instead of FILES.
UPSTREAM = "kernel/applesmc/upstream/*/applesmc.c"


def git(*args: str) -> str:
    return subprocess.run(["git", "-C", ROOT, *args], check=True, capture_output=True, text=True).stdout


PROG = "mkdist.py"

# Texts for people are translatable (gettext, domain NAME, the catalog of the package);
# without an installed catalog the English text is printed.
_ = gettext.translation(NAME, fallback=True).gettext

def help_text() -> str:
    return _("""Usage: mkdist.py [--allow-dirty] [--out DIR]

Build the source tarball of the package, byte-reproducibly, from the files
tracked in git. Development and release tool, not packaged.

Examples:
  mkdist.py                      dist/NAME-VERSION.tar and .sha256
  mkdist.py --out /tmp/dist      the same, in another directory
  mkdist.py --allow-dirty        include uncommitted changes of tracked files

Options:
      --allow-dirty   do not refuse uncommitted changes (not for a release)
      --out DIR       write the tarball to DIR instead of dist/
  -h, --help          show this help
  -V, --version       show the version of this repository

Output: one line "SHA256  PATH" on stdout; messages go to stderr.

Exit status:
  0  the tarball is written
  1  refused (uncommitted changes, an untracked file) or git failed
  2  usage error
""")


class Parser(argparse.ArgumentParser):
    """argparse with the error form of the house HIG: what, then the way to the help."""

    def error(self, message: str) -> None:  # type: ignore[override]
        print(f"{self.prog}: {_('error')}: {message}", file=sys.stderr)
        print(_("Help: %s --help") % self.prog, file=sys.stderr)
        sys.exit(2)


def fail(msg: str) -> int:
    print(f"{PROG}: {_('error')}: {msg}", file=sys.stderr)
    return 1


def sha256(path: str) -> str:
    with open(path, "rb") as fh:
        return hashlib.sha256(fh.read()).hexdigest()


def main(argv: list[str]) -> int:
    parser = Parser(prog=PROG, add_help=False, allow_abbrev=False)
    parser.add_argument("--allow-dirty", action="store_true")
    parser.add_argument("--out", metavar="DIR")
    parser.add_argument("-h", "--help", action="store_true")
    parser.add_argument("-V", "--version", action="store_true")
    args = parser.parse_args(argv)
    with open(os.path.join(ROOT, "VERSION"), encoding="ascii") as fh:
        version = fh.read().strip()
    if args.help:
        print(help_text(), end="")
        return 0
    if args.version:
        print(f"{PROG} {version}")
        return 0
    allow_dirty = args.allow_dirty
    out_dir = os.path.abspath(args.out) if args.out else os.path.join(ROOT, "dist")

    if not allow_dirty and git("status", "--porcelain", "--untracked-files=no").strip():
        return fail(_("working tree has uncommitted changes; commit first (or --allow-dirty)"))

    tracked = set(f for f in git("ls-files", "-z", "--", *FILES).split("\0") if f)
    for f in FILES:
        if f not in tracked:
            return fail(_("%s is not tracked") % f)

    upstream = [f for f in git("ls-files", "-z", "--", UPSTREAM).split("\0") if f]
    if not upstream:
        return fail(_("no tracked %s") % UPSTREAM)

    files = sorted({*FILES, *upstream})
    prefix = f"{NAME}-{version}"
    raw = io.BytesIO()
    with tarfile.open(fileobj=raw, mode="w", format=tarfile.PAX_FORMAT) as tar:
        parents = {os.path.dirname(f) for f in files} - {""}
        all_dirs = sorted({"/".join(d.split("/")[: i + 1]) for d in parents for i in range(d.count("/") + 1)})
        for d in ["", *all_dirs]:
            info = tarfile.TarInfo(f"{prefix}/{d}".rstrip("/"))
            info.type = tarfile.DIRTYPE
            info.mode = 0o755
            info.mtime = 0
            tar.addfile(info)
        for f in files:
            path = os.path.join(ROOT, f)
            with open(path, "rb") as fh:
                data = fh.read()
            info = tarfile.TarInfo(f"{prefix}/{f}")
            info.size = len(data)
            info.mode = 0o755 if os.stat(path).st_mode & 0o111 else 0o644
            info.mtime = 0
            tar.addfile(info, io.BytesIO(data))
    os.makedirs(out_dir, exist_ok=True)
    target = os.path.join(out_dir, f"{prefix}.tar")
    with open(target, "wb") as fh:
        fh.write(raw.getvalue())
    digest = sha256(target)
    with open(target + ".sha256", "w", encoding="ascii") as fh:
        fh.write(f"{digest}  {prefix}.tar\n")
    print(f"{digest}  {target}")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except subprocess.CalledProcessError as exc:
        sys.exit(fail(_("git failed (%s): %s") % (" ".join(exc.cmd[2:]), exc.stderr.strip() or _("exit %d") % exc.returncode)))
    except KeyboardInterrupt:
        print(f"\n{PROG}: {_('interrupted')}", file=sys.stderr)
        sys.exit(130)
