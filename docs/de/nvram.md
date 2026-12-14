# NVRAM-Variablen des MacBook9,1

[English](../nvram.md)

Alle 54 EFI-Variablen, die am 2026-12-13 auf dem Testgerät vorhanden waren, ihr Zweck und welche
dieses Paket ändert. Nur `AutoBoot` lohnt eine Einstellung:
[migrate.md](migrate.md#das-einschalten-durch-deckel-und-netzteil-abstellen).

Zeige deine an (nur Namen, ändert nichts):

```fish
ls /sys/firmware/efi/efivars/
```

> **Warnung:** Lösche und bearbeite Variablen nicht von Hand. Manche Firmware beendet ihren
> Selbsttest beim Start nicht mehr, wenn eine Variable fehlt [8], und mehrere enthalten
> Seriennummern.

## Alle Variablen

`Attr` ist das erste Attributbyte: `07` liegt im NVRAM, `06` wird bei jedem Start neu erzeugt,
eine Änderung hielte also nicht (ANGENOMMEN nach der UEFI-Definition). `Bytes` sind die Daten ohne
die 4 Attributbytes. `GUID` zeigt die ersten 8 Zeichen. Als ANGENOMMEN markierte Zwecke stammen
aus dem Namen.

| Variable | GUID | Attr | Bytes | Zweck | Ändern | Beleg |
| --- | --- | --- | --- | --- | --- | --- |
| `AutoBoot` | `7c436110` | 07 | 1 | Einschalten bei Deckel oder Netzteil; `00` aus, `03` Vorgabe | **angeboten**: `autoboot-off` | [1]; auf 9,1 NICHT GEPRÜFT |
| `SystemAudioVolume` | `7c436110` | 07 | 1 | Lautstärke des Startklangs, Bit 7 = stumm | nicht angeboten (siehe unten) | [2] [3] |
| `SystemAudioVolumeDB` | `7c436110` | 07 | 1 | Systemlautstärke in dB | nein | [2] |
| `ALS_Data` | `7c436110` | 07 | 8 | vermutlich Daten des Umgebungslichtsensors | nein | ANGENOMMEN |
| `mca-info0` | `7c436110` | 07 | 126 | vermutlich Aufzeichnung eines Hardwarefehlers (MCA) | nein | ANGENOMMEN |
| `AAPL,PathProperties0000` | `4d1ede05` | 07 | 298 | Geräteeigenschaften, die die Firmware dem System übergibt | nein | [4] |
| `FirmwareFeatures`, `FirmwareFeaturesMask` | `4d1ede05` | 06 | 4 | Bitfeld der Firmware-Fähigkeiten und Maske | nein | [5] |
| `ExtendedFirmwareFeatures`, `ExtendedFirmwareFeaturesMask` | `4d1ede05` | 06 | 8 | dasselbe, 64 Bit | nein | [5] |
| `HW_BID` | `4d1ede05` | 06 | 20 | Board-ID | nein | [2] |
| `HW_BREV` | `4d1ede05` | 06 | 1 | vermutlich Board-Revision | nein | ANGENOMMEN |
| `MLB`, `HW_MLB` | `4d1ede05` | 06 | 17 | Seriennummer der Hauptplatine (persönlich) | nein | [2] |
| `ROM`, `HW_ROM` | `4d1ede05` | 06 | 6 | Hardwarekennung (persönlich) | nein | [2] |
| `SSN` | `4d1ede05` | 06 | 13 | Seriennummer des Geräts (persönlich) | nein | ANGENOMMEN |
| `BBIF` | `4d1ede05` | 06 | 1 | unbekannt | nein | UNGEPRÜFT |
| `gfx-saved-config-restore-status`, `GR_CAUSE` | `4d1ede05` | 06 | 8 | vermutlich Grafikdiagnose | nein | ANGENOMMEN |
| `HardwareBootMode` | `4d1ede05` | 06 | 4 | unbekannt | nein | UNGEPRÜFT |
| `HW_ICT` | `4d1ede05` | 06 | 132 | unbekannt | nein | UNGEPRÜFT |
| `PRTCCounter` | `4d1ede05` | 06 | 4 | vermutlich Zähler zur Uhr | nein | ANGENOMMEN |
| `Boot0000`, `Boot0001`, `Boot0002`, `BootOrder` | `8be4df61` | 07 | var. | UEFI-Starteinträge und ihre Reihenfolge | mit `efibootmgr`, nicht hier | UEFI; ANGENOMMEN |
| `BootCurrent` | `8be4df61` | 06 | 2 | Eintrag dieses Starts | nein | UEFI; ANGENOMMEN |
| `ConIn`, `ConOut` | `8be4df61` | 07 | var. | Konsolengeräte der Firmware | nein | UEFI; ANGENOMMEN |
| `ConInDev`, `ConOutDev`, `ErrOutDev` | `8be4df61` | 06 | var. | mögliche Konsolengeräte | nein | UEFI; ANGENOMMEN |
| `Lang`, `PlatformLang` | `8be4df61` | 07 | var. | Sprache der Firmware | nein | UEFI; ANGENOMMEN |
| `LangCodes`, `PlatformLangCodes` | `8be4df61` | 06 | var. | Sprachen, die die Firmware kennt | nein | UEFI; ANGENOMMEN |
| `BootCampProcessorPstates` | `8be4df61` | 06 | 2 | vermutlich Prozessordaten für Boot Camp | nein | ANGENOMMEN |
| `epid_provisioned` | `8be4df61` | 07 | 4 | vermutlich Stand der Intel-EPID-Einrichtung | nein | ANGENOMMEN |
| `battery-health` | `735b3b05` | 07 | 338 | JSON-Aufzeichnung zum Akku, vermutlich von macOS | nein | ANGENOMMEN |
| `KeyboardBacklightLevel` | `a076d2af` | 07 | 2 | vermutlich gespeicherte Stufe der Tastaturbeleuchtung | nein | ANGENOMMEN |
| `MemoryConfig` | `c94f8c4d` | 07 | 3699 | vermutlich gespeicherte Speicherkalibrierung der Firmware | nein | ANGENOMMEN |
| `MTC` | `eb704011` | 07 | 4 | monotoner Zähler der Firmware | nein | [6] |
| `MokTimeout` | `605dab50` | 07 | 4 | Wartezeit der Schlüsselverwaltung von shim | nein | ANGENOMMEN |
| `LimineLastBootedEntry` | `03884334`, `513ee0d0` | 07 | var. | vom Bootloader Limine gemerkter Eintrag | nein | ANGENOMMEN |
| `LoaderDevicePartUUID`, `LoaderEntries`, `LoaderEntrySelected`, `LoaderFeatures`, `LoaderInfo`, `LoaderTimeExecUSec`, `LoaderTimeInitUSec` | `4a67b082` | 06 | var. | Bootloader-Schnittstelle: Angaben des Bootloaders an systemd | nein | [7] |
| `LoaderSystemToken` | `4a67b082` | nicht gelesen | 32 | geheimer Zufallsstartwert | nein | [7] |

## Variablen, die erst beim Setzen entstehen

| Variable (`7c436110`) | Zweck | Ändern | Beleg |
| --- | --- | --- | --- |
| `StartupMute` | `01` schaltet den Startklang stumm, `00` oder fehlend spielt ihn | nicht angeboten | [2] |
| `BootAudio` | älterer Schalter für den Startklang | nicht angeboten | ANGENOMMEN |
| `boot-args` | Argumente für den macOS-Kernel | unter Linux wirkungslos | ANGENOMMEN |

## Warum sich der Startklang hier nicht abschalten lässt

Beim MacBook9,1 versorgt die Firmware den Lautsprecherverstärker anscheinend nur, wenn sie den
Startklang spielt. Ist er stumm, bleiben die eingebauten Lautsprecher unter Linux angeblich still
[3] (Bericht aus der Gemeinschaft, auf dem Testgerät NICHT GEPRÜFT). Bleiben deine Lautsprecher
still, prüfe, dass der Startklang nicht stummgeschaltet ist.

## Format und Rückweg

Eine efivarfs-Datei enthält 4 Attributbytes und danach die Daten und wird in einem `write()`
geschrieben [8]. Apples Firmware zeigt ein zusätzliches Attributbit `0x80000000`; der Kernel lehnt
ein Schreiben damit ab [9], eine unverändert zurückkopierte Datei scheitert also. Schreibe
`07 00 00 00` und die Daten.

- `AutoBoot`: `sudo macbook91-hw-migrate rollback autoboot-off`.
- Von Hand gesetztes `AutoBoot`: dieselben Bytes mit `03` als Daten sind die Apple-Vorgabe.
- Alles auf einmal: ein NVRAM-Reset (Wahltaste+Befehlstaste+P+R beim Einschalten). Dass er
  `AutoBoot` zurücksetzt, berichtet [1], auf diesem Modell NICHT GEPRÜFT.

[1]: https://eclecticlight.co/2025/02/03/how-to-change-lid-behaviour-on-macbook-air-and-pro/
[2]: https://dortania.github.io/docs/release/Configuration.html
[3]: https://gist.github.com/jaderfeijo/9822c817665d075ca02c1beaa4e607df
[4]: https://github.com/torvalds/linux/blob/master/drivers/firmware/efi/apple-properties.c
[5]: https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Apple/IndustryStandard/AppleFeatures.h
[6]: https://github.com/tianocore/edk2/blob/master/MdeModulePkg/Universal/MonotonicCounterRuntimeDxe/MonotonicCounter.c
[7]: https://systemd.io/BOOT_LOADER_INTERFACE/
[8]: https://docs.kernel.org/filesystems/efivarfs.html
[9]: https://github.com/torvalds/linux/blob/master/fs/efivarfs/file.c
