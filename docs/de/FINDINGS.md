# Befunde MacBook9,1

[English](../FINDINGS.md)

Die Messprotokolle stehen auf Englisch in [FINDINGS.md](../FINDINGS.md) und werden nicht
übersetzt: Sie sind Entwicklerwerk (Messwerte, Quelltextstellen, Registerinhalte) und ändern sich mit
jeder Messung. Diese Seite sagt, was dort steht und wie du es liest.

Die Seite entstand auf dem Test-MacBook9,1 am 2026-10-13 und später (Kernel 6.18 am 2026-10-20,
Kernel 7.3 am 2026-10-26). Jede Aussage trägt eine Marke: VERIFIED (gemessen oder im Quelltext
gezeigt), NOT VERIFIED oder REFUTED. Rohdaten (Journale, volle Firmware-Tabellen) bewahrt nur der
Betreuer; sie sind nicht Teil dieses Repositorys.

## Abschnitte

| Abschnitt | Worum es geht | Wirkt auf |
| --- | --- | --- |
| Display brightness | warum nur `acpi_video0` mit 91 Stufen erscheint und `acpi_backlight=native` hilft | Schritt `backlight-native` |
| NVMe Apple AP0256J | ein Energiezustand, eine I/O-Queue, `d3cold_allowed=0` hält den Root-Port in D0 | udev-Regel `60-macbook91-nvme-d3cold.rules` |
| Lid/wake sources | welche Quellen aufwecken, warum der Deckel sofort wieder weckt | Hook `macbook91-lid-wake` |
| PCIe ASPM | Firmware erklärt ASPM für nicht unterstützt; `pcie_aspm=force` im Verdacht | Warnung von `macbook91-hw-verify` |
| Keyboard, touchpad, light | `applespi`, ISO-Belegung, Tastatur- und Umgebungslicht | Schritt `keyboard-iso` |
| Brightness curve | CIE-L*-Kurve in 1001 Stufen | Modul `macbook91_backlight` |
| Kernel 6.18, Kernel 7.3 | welche Kernel-Serien die Module abdecken, applesmc gegen macsmc-acpi | [kernel-series.md](kernel-series.md) |
| Journal warnings | Warnungen im Kernel-Journal und ihre Bewertung | nur Befund |

Für den Betrieb brauchst du diese Seite nicht; die Nutzerseiten verweisen auf den einen Abschnitt, der
zu ihrer Aussage gehört.
