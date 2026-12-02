# Die Ladegrenze lesen und setzen

[English](../charge-limit.md)

Das DKMS-Modul `macbook91-applesmc` ersetzt den Kernel-Treiber `applesmc` durch denselben Quelltext
plus einen eigenen Patch. Es bietet den SMC-Schlüssel `BCLM` als `charge_control_end_threshold` des
Akkus an; die Grenze lässt sich also auch in den Plasma-Einstellungen setzen (**Energieverwaltung**;
die Plasma-Oberfläche selbst ist NICHT GEPRÜFT). Gemessen: Über der Grenze hört das Laden sofort auf.

Lies die Grenze in Prozent. Die Datei gibt es nur auf Kerneln, für die das Modul gebaut ist
([kernel-series.md](kernel-series.md)); bevor Linux 7.3 festgelegt war, meldete Kernel 7.3.3, dass die
Datei fehlt (GEPRÜFT 2026-11-09):

```fish
cat /sys/class/power_supply/BAT0/charge_control_end_threshold
```

Setze die Grenze; ersetze PROZENT durch einen Wert von 10 bis 100 (NICHT GEPRÜFT für diese Version,
es ändert den Akku):

```fish
echo PROZENT | sudo tee /sys/class/power_supply/BAT0/charge_control_end_threshold
```

Berichten zufolge behält der SMC den Wert bis zu einem SMC-Reset, auch über Neustarts (NICHT GEPRÜFT
auf dem Test-MacBook9,1). Mit dem Entfernen des Pakets fällt die Grenze auf 100 % zurück.

Auf jedem anderen Kernel bietet dieses Paket keine Ladegrenze, aber eine früher gesetzte bleibt
vermutlich bestehen; der Pacman-Hook und `macbook91-hw-verify` warnen dann. Setze die Grenze vor dem
Wechsel auf eine neue Kernel-Serie auf 100 %, oder starte den LTS-Kernel (`linux-cachyos-lts`), um sie
zu ändern.
