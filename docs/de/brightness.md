# Die Helligkeit ändern

[English](../brightness.md)

Das DKMS-Modul `macbook91_backlight` stellt ein Backlight-Gerät mit wahrnehmungsgerechter Kurve
(CIE L*, 1001 Stufen) über dem nativen `intel_backlight` bereit; KDE bevorzugt es gegenüber dem
linearen. F1 und F2 ändern die Helligkeit in 20 Stufen, die gleichmäßig aussehen, Umschalt+F1 und
Umschalt+F2 in Schritten von 1 %.

Es braucht `acpi_backlight=native` ([migrate.md](migrate.md)) und wirkt nach dem nächsten Neustart.
Um es ohne Neustart zu laden (NICHT GEPRÜFT für diese Version):

```fish
sudo modprobe macbook91_backlight
systemctl --user restart plasma-powerdevil
```
