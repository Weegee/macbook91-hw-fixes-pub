# Migrationsschritte anwenden und zurücknehmen

[English](../migrate.md)

`macbook91-hw-migrate` ändert die Kernel-Kommandozeile und zugehörige Dateien. Jeder Schritt wird
unter `/var/lib/macbook91-hw-fixes/` gesichert (die Sicherungen bleiben nach `rollback`) und fasst
nur Dateien in der erwarteten Form an; alles andere meldet er als `foreign` und lässt es unberührt.

| Schritt | Was er tut | Standard |
| --- | --- | --- |
| `backlight-native` | Kernel-Parameter `acpi_backlight=native`: volle, feine Helligkeit, 0 = aus | ja |
| `keyboard-iso` | `applespi iso_layout=1`, nur für eine ISO-Tastatur (zum Beispiel deutsch) | nein |
| `hibernate` | Auslagerungsdatei auf dem Btrfs-Subvolume `@swap` hinter zram, `resume=` und `resume_offset=` | nein |
| `autoboot-off` | NVRAM-Variable `AutoBoot=%00`: Deckel und Netzteil schalten den Mac nicht mehr ein | nein |

## Den Standardschritt anwenden

NICHT GEPRÜFT für diese Version: Schritt 2 und 3 ändern das System und liefen für Release
20261102.01 nicht erneut.

1. Zeige, was `apply` ändern würde; der Befehl ändert nichts:

   ```fish
   macbook91-hw-migrate plan
   ```

2. Wende den Standardschritt an. Füge für eine ISO-Tastatur `keyboard-iso` an den Befehl an:

   ```fish
   sudo macbook91-hw-migrate apply
   ```

3. Starte neu, damit der Kernel-Parameter wirkt:

   ```fish
   systemctl reboot
   ```

4. Prüfe das Ergebnis; `RESULT` sollte `fail=0` melden ([verify.md](verify.md)):

   ```fish
   macbook91-hw-verify --deep
   ```

`macbook91-hw-migrate status` zeigt je Schritt `ID  STATE  description`. `STATE` ist `applied`,
`pending`, `optional`, `done`, `partial`, `foreign` oder `unsupported` und bleibt in jeder Sprache
englisch, weil Skripte es lesen.

## Den Ruhezustand auf Platte einrichten

Ruhezustand auf Platte und Fortsetzen liefen auf dem Testgerät nie: jeder Befehl hier ist NICHT
GEPRÜFT (`docs/test-status.json`: `hibernate` BLOCKED, der Test braucht jemanden am Gerät für die
LUKS-Passphrase). Nur die hermetischen Tests der Migration liefen. Die Auslagerungsdatei hat die
Größe des Arbeitsspeichers und Priorität -2; beim Fortsetzen fragt das Initramfs wie beim Start
nach der LUKS-Passphrase.

> **Warnung:** Starte nach dem Ruhezustand auf Platte keinen anderen Eintrag (Snapshot, LTS-Kernel,
> anderes System). Der gesicherte Zustand der Sitzung geht sonst verloren. Setze von dem Eintrag
> fort, aus dem du den Ruhezustand eingeleitet hast.

```fish
sudo macbook91-hw-migrate apply hibernate
systemctl reboot
systemctl hibernate
```

Starte vor dem ersten Ruhezustand auf Platte neu; er funktioniert erst danach.

## Das Einschalten durch Deckel und Netzteil abstellen

Die Firmware schaltet ein MacBook womöglich ein, wenn der Deckel aufgeht oder das Netzteil
angeschlossen wird. `autoboot-off` schreibt die Apple-Variable `AutoBoot=%00`. NICHT GEPRÜFT: ob
die Firmware des MacBook9,1 sie beachtet. Was sonst im NVRAM steht: [nvram.md](nvram.md).

1. Wende den Schritt an (er schreibt ins NVRAM):

   ```fish
   sudo macbook91-hw-migrate apply autoboot-off
   ```

2. Schalte aus, öffne dann den Deckel oder schließe das Netzteil an und prüfe, ob der Mac aus
   bleibt.

`sudo macbook91-hw-migrate rollback autoboot-off` schreibt `%03`, die Apple-Vorgabe. Es nimmt nur
zurück, was `apply` getan hat: ein von Hand gesetzter Wert erscheint als `done` und bleibt. Der
Schritt wurde nur gegen eine Nachbildung des Variablenverzeichnisses geprüft, nie gegen echtes
NVRAM.

## Schritte zurücknehmen

NICHT GEPRÜFT für diese Version: Diese Befehle ändern das System.

```fish
sudo macbook91-hw-migrate rollback
sudo macbook91-hw-migrate rollback backlight-native
sudo macbook91-hw-migrate rollback hibernate
```

Der erste nimmt alle Schritte zurück (danach neu starten), die anderen je einen Schritt.

## Mehr Hilfe

`macbook91-hw-migrate --help` zeigt eine Seite, `--help all` die volle Hilfe mit Ausgabeformat und
jedem Exit-Status.
