# macbook91-hw-fixes

[English](README.md)

Hardware-Korrekturen für das Apple MacBook9,1 (A1534, 2016) unter CachyOS und Arch Linux, außer
Audio, Kamera und WLAN/Bluetooth: NVMe und Aufwecken per Deckel nach dem Ruhezustand, eine
wahrnehmungsgerechte Helligkeitskurve, eine Ladegrenze für den Akku, die ISO-Tastaturbelegung,
der Ruhezustand auf Platte und das Abstellen des Einschaltens durch Deckel oder Netzteil. Das Paket
braucht keines der Treiberpakete. Auf anderen Modellen tun seine Werkzeuge nichts und beenden sich
mit 3.

## Installieren

1. Lade alle Dateien des neuesten [Releases](https://github.com/Weegee/macbook91-hw-fixes-pub/releases/latest)
   in ein leeres Verzeichnis. Du brauchst außerdem `base-devel`, `dkms` und die Header jedes
   Kernels, den du nutzt.
2. Prüfe die Dateien. `--ignore-missing` verdeckt fehlende Dateien; baue also erst, wenn
   `PKGBUILD`, `macbook91-hw-fixes.install` und `macbook91-hw-fixes-VERSION.tar` alle `OK` melden:

   ```fish
   sha256sum -c --ignore-missing SHA256SUMS
   ```

3. Baue und installiere (nicht als root; das Passwort fragt `sudo` ab):

   ```fish
   makepkg -si
   ```

Andere Wege (Checkout, eigenes Repository) sowie Aktualisieren und Entfernen: [docs/de/install.md](docs/de/install.md).

## Erster Lauf

Sieh dir an, was die Migration ändern würde, wende den Standardschritt an (`acpi_backlight=native`),
starte neu und prüfe dann den Rechner:

```fish
macbook91-hw-migrate plan
sudo macbook91-hw-migrate apply
systemctl reboot
macbook91-hw-verify
```

`macbook91-hw-verify` gibt eine Zeile je Prüfung aus und endet mit dem Ergebnis (Auszug; die
Schlüsselwörter bleiben in jeder Sprache englisch):

```text
PASS dmi: Apple MacBook9,1
PASS backlight: native intel_backlight, 1389 levels, 0 switches the backlight off
PASS nvme: d3cold_allowed=0, its root port stays in D0 during suspend
RESULT pass=21 warn=2 fail=0
```

Die Werkzeuge sprechen deine Sprache, wenn ein Katalog dafür installiert ist (Deutsch: ja);
`LANGUAGE=en macbook91-hw-verify` erzwingt Englisch.

## Was im Paket steckt

| Teil | Was er tut | Seite |
| --- | --- | --- |
| `macbook91-hw-migrate` | setzt `acpi_backlight=native`; auf Wunsch die ISO-Tastaturbelegung, den Ruhezustand auf Platte und `AutoBoot` aus; jeder Schritt lässt sich zurücknehmen | [migrate](docs/de/migrate.md) |
| `macbook91-hw-verify` | prüft nur lesend Pakete, Module, Schritte, Helligkeit, Aufwecken, NVMe, Tastatur | [verify](docs/de/verify.md) |
| Modul `macbook91_backlight` | Helligkeit in 1001 gleichmäßigen Stufen (CIE L*), F1 und F2 | [brightness](docs/de/brightness.md) |
| Modul `macbook91-applesmc` | Ladegrenze des Akkus über `charge_control_end_threshold` | [charge limit](docs/de/charge-limit.md) |
| udev-Regel, Hook `macbook91-lid-wake` | NVMe bleibt im Ruhezustand in D0; ein Ruhezustand mit offenem Deckel weckt nicht sofort wieder auf | [verify](docs/de/verify.md) |
| Pacman-Hook `71-macbook91-hw-fixes-series.hook` | warnt nach einem Kernel-Update vor Kerneln, die die Module nicht abdecken | [kernel series](docs/de/kernel-series.md) |

## Weiterlesen

- [docs/de/install.md](docs/de/install.md), [docs/de/migrate.md](docs/de/migrate.md), [docs/de/verify.md](docs/de/verify.md),
  [docs/de/brightness.md](docs/de/brightness.md), [docs/de/charge-limit.md](docs/de/charge-limit.md),
  [docs/de/kernel-series.md](docs/de/kernel-series.md): eine Seite je Aufgabe.
- [docs/de/CHANGELOG.md](docs/de/CHANGELOG.md): was sich in den neuesten Versionen geändert hat.
- [docs/entwicklung/](docs/entwicklung/README.md): Teststand, Befunde und Bauhinweise für Entwickler.
- Fehler: der [Issue-Tracker](https://github.com/Weegee/macbook91-hw-fixes-pub/issues). Nenne `uname -r`,
  die Paketversion und die Ausgabe von `macbook91-hw-verify`.
- Treiberpakete: [Audio](https://github.com/Weegee/macbook91-cs4208-pub),
  [Kamera](https://github.com/Weegee/macbook91-facetimehd-pub),
  [WLAN und Bluetooth](https://github.com/Weegee/macbook91-wireless-pub).

## KI-Unterstützung

Claude (ein KI-Modell von Anthropic) hat Code, Tests und Dokumentation geschrieben; der Betreuer hat
die Richtung vorgegeben und entschieden. Hardware-Prüfungen zählen nur, soweit
`docs/test-status.json` sie als ausgeführt verzeichnet. Lies den Code, bevor du ein Kernel-Modul
lädst oder ein Skript als root ausführst.

## Lizenz

Eigene Arbeit steht unter GPL-3.0-or-later (`LICENSE`). Ausnahmen, mit Texten in `LICENSES/`: die
unveränderten `applesmc.c`-Kopien von Linux, ihr Patch und `kernel/macbook91_backlight.c` stehen
unter GPL-2.0-only; die Modul-Makefiles und `dkms.conf` unter `kernel/` unter GPL-2.0-or-later.
Dateien mit Kommentarsyntax nennen ihre Lizenz in einer Zeile `SPDX-License-Identifier`; Herkunft und
SHA256 der Upstream-Kopien stehen in `kernel/applesmc/UPSTREAM.lock`.
