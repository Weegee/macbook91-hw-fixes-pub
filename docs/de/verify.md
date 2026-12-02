# Den Zustand des Rechners prüfen

[English](../verify.md)

```fish
macbook91-hw-verify
```

Der Befehl liest nur (als root kommt das NVMe-Gesundheitsprotokoll dazu) und prüft Pakete,
DKMS-Module, Ladegrenze, Migrationsschritte, Helligkeit, Aufwecken, NVMe, Tastatur, Licht und die
Einrichtung des Ruhezustands auf Platte. `--deep` führt zusätzlich die Prüfwerkzeuge der
installierten Treiberpakete aus.

Ausgabe auf dem Testgerät (Kernel 7.3.3-1-cachyos, Paket 20261102.01-1, 2026-11-09, englische
Sprache). Zeilen sind dort ausgelassen, wo `[...]` steht; die volle Ausgabe hat 29 Zeilen:

```text
PASS dmi: Apple MacBook9,1
PASS package: macbook91-hw-fixes 20261102.01-1
[...]
PASS dkms: macbook91-backlight installed for 7.3.3-1-cachyos
WARN dkms: macbook91-applesmc not built: kernel 7.3.3-1-cachyos (Linux 7.3) is not a series macbook91-applesmc has a source for (6.18 7.2), so the charge limit of this package is not built for it. [...]
[...]
WARN charge limit: this package's charge limit is not built for kernel 7.3.3-1-cachyos; a limit set earlier presumably stays in the SMC; boot the LTS kernel (linux-cachyos-lts) to read or change it
PASS migration: backlight-native applied
INFO migration: hibernate not applied (optional)
PASS backlight: native intel_backlight, 1389 levels, 0 switches the backlight off
PASS nvme: d3cold_allowed=0, its root port stays in D0 during suspend
[...]
RESULT pass=21 warn=2 fail=0
```

Beide Warnungen meldeten die fehlende Ladegrenze auf Kernel 7.3.3, bevor Linux 7.3 festgelegt war
([kernel-series.md](kernel-series.md)).

## Aufwecken und NVMe

- Die udev-Regel `60-macbook91-nvme-d3cold.rules` hält den PCIe-Port der NVMe im Ruhezustand in D0
  (ein bekannter Umweg gegen eine NVMe, die nach dem Aufwachen fehlt). Sie wirkt gleich nach der
  Installation.
- Der Sleep-Hook `macbook91-lid-wake` verhindert, dass ein Ruhezustand mit offenem Deckel sofort
  wieder aufwacht, wenn der Deckel zugeklappt wurde. Bei offenem Deckel weckt der Einschaltknopf den
  Rechner (Tastatur und Touchpad können ihn unter Linux nicht wecken), bei geschlossenem das
  Aufklappen.
- `pcie_aspm=force` auf der Kernel-Kommandozeile ergibt ein `WARN`: Die Firmware erklärt ASPM für
  nicht unterstützt, und die Option steht im Verdacht, harte Abstürze auszulösen (NICHT GEPRÜFT).

## In Skripten nutzen

- Je Prüfung eine Zeile mit `PASS`, `WARN`, `FAIL` oder `INFO`, dann `RESULT pass=N warn=N fail=N`.
  Diese Schlüsselwörter und die RESULT-Zeile bleiben in jeder Sprache englisch; der Text danach ist
  übersetzt. Exit 0 ohne `FAIL`, 1 mit einem, 2 bei falscher Verwendung, 3 auf einem anderen Modell.
- Fehler lauten `Programm: Fehler: was passiert ist, warum, was hilft` auf stderr (englisch:
  `program: error: ...`); eine falsche Verwendung endet mit 2 und der Zeile `Hilfe: Programm --help`.
- Farbe nur auf einem Terminal, nur an den Schlüsselwörtern. `--color=auto|always|never`,
  `--no-color` und die Variablen `MACBOOK91_HW_VERIFY_COLOR`, `NO_COLOR`, `FORCE_COLOR` steuern sie;
  die Reihenfolge ist `--color`, `MACBOOK91_HW_VERIFY_COLOR`, `NO_COLOR`, `FORCE_COLOR`, `TERM=dumb`,
  Terminalprüfung.
- Die Sprache kommt aus `LANGUAGE`, `LC_ALL`, `LC_MESSAGES` oder `LANG`; ohne Katalog erscheint
  der englische Text.
