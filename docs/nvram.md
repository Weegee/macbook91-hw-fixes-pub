# NVRAM variables of the MacBook9,1

[Deutsch](de/nvram.md)

All 54 EFI variables found on the test machine on 2026-12-13, what they are for and which one
this package changes. Only `AutoBoot` is worth a setting:
[migrate.md](migrate.md#stop-the-mac-from-switching-on-by-itself).

List yours (names only, changes nothing):

```fish
ls /sys/firmware/efi/efivars/
```

> **Warning:** Do not delete or edit variables by hand. Some firmware no longer finishes its
> start-up test after a variable is gone [8], and several variables hold serial numbers.

## All variables

`Attr` is the first attribute byte: `07` is stored in NVRAM, `06` is rebuilt at each start, so a
change would not last (ASSUMED from the UEFI definition). `Bytes` is the data without the 4
attribute bytes. `GUID` shows its first 8 characters. Purposes marked ASSUMED come from the name.

| Variable | GUID | Attr | Bytes | Purpose | Change | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| `AutoBoot` | `7c436110` | 07 | 1 | power on when the lid opens or power connects; `00` off, `03` default | **offered**: `autoboot-off` | [1]; NOT VERIFIED on 9,1 |
| `SystemAudioVolume` | `7c436110` | 07 | 1 | startup chime volume, bit 7 = muted | not offered (see below) | [2] [3] |
| `SystemAudioVolumeDB` | `7c436110` | 07 | 1 | system volume in dB | no | [2] |
| `ALS_Data` | `7c436110` | 07 | 8 | presumably ambient light sensor data | no | ASSUMED |
| `mca-info0` | `7c436110` | 07 | 126 | presumably a machine check record | no | ASSUMED |
| `AAPL,PathProperties0000` | `4d1ede05` | 07 | 298 | device properties the firmware hands to the OS | no | [4] |
| `FirmwareFeatures`, `FirmwareFeaturesMask` | `4d1ede05` | 06 | 4 | bit field of firmware capabilities and its mask | no | [5] |
| `ExtendedFirmwareFeatures`, `ExtendedFirmwareFeaturesMask` | `4d1ede05` | 06 | 8 | the same, 64 bits | no | [5] |
| `HW_BID` | `4d1ede05` | 06 | 20 | board ID | no | [2] |
| `HW_BREV` | `4d1ede05` | 06 | 1 | presumably board revision | no | ASSUMED |
| `MLB`, `HW_MLB` | `4d1ede05` | 06 | 17 | logic board serial number (personal) | no | [2] |
| `ROM`, `HW_ROM` | `4d1ede05` | 06 | 6 | hardware identifier (personal) | no | [2] |
| `SSN` | `4d1ede05` | 06 | 13 | system serial number (personal) | no | ASSUMED |
| `BBIF` | `4d1ede05` | 06 | 1 | unknown | no | UNVERIFIED |
| `gfx-saved-config-restore-status`, `GR_CAUSE` | `4d1ede05` | 06 | 8 | presumably graphics diagnostics | no | ASSUMED |
| `HardwareBootMode` | `4d1ede05` | 06 | 4 | unknown | no | UNVERIFIED |
| `HW_ICT` | `4d1ede05` | 06 | 132 | unknown | no | UNVERIFIED |
| `PRTCCounter` | `4d1ede05` | 06 | 4 | presumably a clock counter | no | ASSUMED |
| `Boot0000`, `Boot0001`, `Boot0002`, `BootOrder` | `8be4df61` | 07 | var. | UEFI boot entries and their order | with `efibootmgr`, not here | UEFI; ASSUMED |
| `BootCurrent` | `8be4df61` | 06 | 2 | entry used for this boot | no | UEFI; ASSUMED |
| `ConIn`, `ConOut` | `8be4df61` | 07 | var. | firmware console devices | no | UEFI; ASSUMED |
| `ConInDev`, `ConOutDev`, `ErrOutDev` | `8be4df61` | 06 | var. | possible console devices | no | UEFI; ASSUMED |
| `Lang`, `PlatformLang` | `8be4df61` | 07 | var. | firmware language | no | UEFI; ASSUMED |
| `LangCodes`, `PlatformLangCodes` | `8be4df61` | 06 | var. | languages the firmware knows | no | UEFI; ASSUMED |
| `BootCampProcessorPstates` | `8be4df61` | 06 | 2 | presumably processor data for Boot Camp | no | ASSUMED |
| `epid_provisioned` | `8be4df61` | 07 | 4 | presumably Intel EPID provisioning state | no | ASSUMED |
| `battery-health` | `735b3b05` | 07 | 338 | JSON record about the battery, presumably left by macOS | no | ASSUMED |
| `KeyboardBacklightLevel` | `a076d2af` | 07 | 2 | presumably the stored keyboard light level | no | ASSUMED |
| `MemoryConfig` | `c94f8c4d` | 07 | 3699 | presumably saved memory training of the firmware | no | ASSUMED |
| `MTC` | `eb704011` | 07 | 4 | monotonic counter of the firmware | no | [6] |
| `MokTimeout` | `605dab50` | 07 | 4 | timeout of the shim key manager | no | ASSUMED |
| `LimineLastBootedEntry` | `03884334`, `513ee0d0` | 07 | var. | entry the Limine boot loader remembers | no | ASSUMED |
| `LoaderDevicePartUUID`, `LoaderEntries`, `LoaderEntrySelected`, `LoaderFeatures`, `LoaderInfo`, `LoaderTimeExecUSec`, `LoaderTimeInitUSec` | `4a67b082` | 06 | var. | boot loader interface: what the loader reports to systemd | no | [7] |
| `LoaderSystemToken` | `4a67b082` | not read | 32 | secret random seed material | no | [7] |

## Variables that exist only once set

| Variable (`7c436110`) | Purpose | Change | Evidence |
| --- | --- | --- | --- |
| `StartupMute` | `01` mutes the startup chime, `00` or absent plays it | not offered | [2] |
| `BootAudio` | older switch for the chime | not offered | ASSUMED |
| `boot-args` | arguments for the macOS kernel | no effect on Linux | ASSUMED |

## Why the startup chime cannot be switched off here

On the MacBook9,1 the firmware appears to power the speaker amplifier only when it plays the chime.
With the chime muted, the internal speakers reportedly stay silent under Linux [3] (a community
report, NOT VERIFIED on the test machine). If your speakers are silent, check that the chime is
not muted.

## Format and way back

An efivarfs file holds 4 attribute bytes and then the data, and is written in one `write()` [8].
Apple's firmware shows an extra attribute bit `0x80000000`; the kernel rejects a write that
contains it [9], so copying a file back unchanged fails. Write `07 00 00 00` plus the data.

- `AutoBoot`: `sudo macbook91-hw-migrate rollback autoboot-off`.
- `AutoBoot` set by hand: the same bytes with `03` as data are the Apple default.
- Everything at once: an NVRAM reset (Option+Command+P+R at power-on). That it resets `AutoBoot`
  is reported by [1], NOT VERIFIED on this model.

[1]: https://eclecticlight.co/2025/02/03/how-to-change-lid-behaviour-on-macbook-air-and-pro/
[2]: https://dortania.github.io/docs/release/Configuration.html
[3]: https://gist.github.com/jaderfeijo/9822c817665d075ca02c1beaa4e607df
[4]: https://github.com/torvalds/linux/blob/master/drivers/firmware/efi/apple-properties.c
[5]: https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Apple/IndustryStandard/AppleFeatures.h
[6]: https://github.com/tianocore/edk2/blob/master/MdeModulePkg/Universal/MonotonicCounterRuntimeDxe/MonotonicCounter.c
[7]: https://systemd.io/BOOT_LOADER_INTERFACE/
[8]: https://docs.kernel.org/filesystems/efivarfs.html
[9]: https://github.com/torvalds/linux/blob/master/fs/efivarfs/file.c
