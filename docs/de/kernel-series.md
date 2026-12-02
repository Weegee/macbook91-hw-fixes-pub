# Kernel-Serien

[English](../kernel-series.md)

Unterstützt werden der CachyOS-LTS-Kernel (`linux-cachyos-lts`), der Standard, und die aktuelle Serie
von `linux-cachyos`, soweit die Module sie unterstützen. Ist auch `linux-cachyos-headers` installiert,
baut DKMS zusätzlich für `linux-cachyos`.

- `macbook91-applesmc` (die Ladegrenze) wird nur für die Serien gebaut, die in
  `kernel/applesmc/UPSTREAM.lock` festgelegt sind.
- `macbook91_backlight` wird für jeden Kernel gebaut; `kernel/TESTED-SERIES` nennt die Serien, auf
  denen es geprüft wurde.

Nach jeder Kernel-Installation und jedem Kernel-Update prüft der Pacman-Hook
`71-macbook91-hw-fixes-series.hook` die installierten Kernel. Bei einer Serie ohne applesmc-Quelltext
warnt er auf stderr: dort keine Ladegrenze dieses Pakets, den LTS-Kernel starten. Bei einer Serie,
auf der das Backlight nicht getestet wurde, gibt er einen Hinweis aus. Hat DKMS eines der beiden
Module für einen Kernel nicht gebaut, etwa weil dessen Header fehlen, warnt er und nennt den Befehl,
der es neu baut. Der Hook baut nichts und hält die Transaktion nie an. Seine Meldungen sind
übersetzt; die Beschreibung des Hooks in Pacmans Ausgabe bleibt englisch, weil Pacman Hook-Texte
nicht übersetzt.

Linux 7.3 (festgelegt ab v7.3.5 am 2026-11-23): CachyOS 7.3.0 schaltete applesmc ab und lieferte einen
eigenen Apple-SMC-Treiber, `macsmc-acpi`; der Kernel 7.3.5-2 hat `CONFIG_SENSORS_APPLESMC=m` wieder
und liefert `applesmc` und `macsmc-acpi` nebeneinander (GEPRÜFT: Kernel-Konfiguration und
Modulbaum auf dem Testgerät, 2026-11-23). Der Patch der Ladegrenze passt auf v7.3.5 mit Fuzz 0, und der
gepatchte Quelltext baut gegen die Header von 7.3.5-2 (GEPRÜFT offline, nicht installiert). NICHT
GEPRÜFT: dass der DKMS-Build auf 7.3.5 lädt, dass die Ladegrenze dort funktioniert und welcher der
beiden Treiber den SMC zuerst bindet. Beide können die SMC-Ports gleichzeitig ohne gemeinsame Sperre
ansteuern (`docs/FINDINGS.md`, Abschnitt Kernel 7.3); ob `macsmc-acpi` auf 7.3 am Laden gehindert
werden soll, ist offen. `macbook91-hw-verify` warnt, wenn beide Treiber geladen sind.

Frage von Hand, ob ein Kernel einen applesmc-Quelltext hat (Exit 0 wenn abgedeckt, 1 wenn nicht;
GEPRÜFT 2026-11-09 auf Kernel 7.3.3, Exit 1), und prüfe alle installierten Kernel wie der Hook:

```fish
/usr/lib/macbook91-hw-fixes/kernel-series --applesmc "$(uname -r)"
/usr/lib/macbook91-hw-fixes/kernel-series --hook
```
