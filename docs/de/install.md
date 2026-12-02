# Installieren, aktualisieren und entfernen

[English](../install.md)

## Voraussetzungen

- Ein MacBook9,1 mit CachyOS oder einem anderen Arch-basierten System.
- `base-devel`, `dkms` und die Header jedes Kernels, den du nutzt: das Paket baut zwei
  DKMS-Module. Es zieht `linux-cachyos-lts-headers` und damit `linux-cachyos-lts` nach.
- Für den Checkout-Weg: ein Git-Checkout, kein entpacktes Tarball, denn `make dist` braucht Git.

## Aus den Release-Dateien installieren

Der kurze Weg steht in der README. Einzelheiten:

- `makepkg` braucht `PKGBUILD`, `macbook91-hw-fixes.install` und das Tarball
  `macbook91-hw-fixes-VERSION.tar`; `SHA256SUMS` nennt die zu prüfenden Dateien.
- `sha256sum -c --ignore-missing SHA256SUMS` kann mit 0 enden, obwohl die Install-Datei oder das
  Tarball fehlt. Baue erst, wenn alle drei `OK` melden. Erwartete Ausgabe (`.SRCINFO` entfällt,
  weil GitHub sie als `default.SRCINFO` ausliefert):

  ```text
  PKGBUILD: OK
  macbook91-hw-fixes.install: OK
  STATUS.txt: OK
  macbook91-hw-fixes-VERSION.tar: OK
  ```

- Nennt ein Release ein fertig gebautes Paket, installiere es mit `sudo pacman -U PAKET`
  (PAKET ist der Dateiname). Die Pakete sind nicht signiert.
- Mit einem eigenen Pacman-Repository nimmst du das Paket wie gewohnt dort auf.

## Aus einem Checkout bauen

Die Release-Dateien der ausgecheckten Version liegen in `release/VERSION/`; kopiere sie in ein leeres
Verzeichnis und folge dem Release-Weg. Um stattdessen aus dem Quellbaum zu bauen, im Wurzelverzeichnis
des Checkouts (`make arch-pkg` ruft `make dist` selbst auf; das Paket landet in `build/arch/`):

```fish
make dist && make arch-pkg
sudo pacman -U build/arch/macbook91-hw-fixes-*.pkg.tar.zst
```

## Aktualisieren und entfernen

NICHT GEPRÜFT für diese Version: Diese Befehle ändern das System und liefen für Release 20261102.01
nicht erneut.

Aus einem neueren Build aktualisieren und danach zeigen, was die neue Version ändern würde:

```fish
sudo pacman -U macbook91-hw-fixes-*.pkg.tar.zst
macbook91-hw-migrate plan
```

Angewendete Migrationsschritte bleiben nach dem Entfernen bestehen; nimm sie daher zuerst zurück
([migrate.md](migrate.md#schritte-zurücknehmen)) und entferne dann das Paket:

```fish
sudo pacman -R macbook91-hw-fixes
```

Mit dem Paket verschwindet auch die Ladegrenze; der Akku lädt danach wieder bis 100 %.
