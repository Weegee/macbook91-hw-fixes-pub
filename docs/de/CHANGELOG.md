# Änderungsprotokoll

[English](../CHANGELOG.md)

Versionen haben die Form JJJJMMTT.NN (Release-Datum, NN zählt die Releases des Tages). Das Release-Tag
ist v<Version>. Die Aufzeichnung je Release (was gemessen wurde, die Paketprüfsumme) steht in
`release/<Version>/STATUS.txt`.

Diese Seite übersetzt die neuesten Versionen. Der vollständige Verlauf steht auf Englisch in
[CHANGELOG.md](../CHANGELOG.md); ältere Einträge werden nicht übersetzt.

## 20261215.01 (2026-12-15)

**`macbook91-hw-verify` meldet kein `FAIL` mehr für Warnungen anderer Treiber, die `nvme` nennen.**

- `macbook91-hw-verify`: Die Prüfung auf NVMe-Kernelfehler zählt nur noch die Zeilen, die der
  nvme-Treiber schreibt. Warnungen anderer Treiber, deren Modulliste `nvme` nennt, ergeben kein
  `FAIL` mehr.

## 20261214.01 (2026-12-14)

**Neuer optionaler Migrationsschritt `autoboot-off` und eine Seite zu den NVRAM-Variablen. Ein
einfaches `apply` setzt weiterhin nur den Backlight-Parameter.**

- `macbook91-hw-migrate`: neuer optionaler Schritt `autoboot-off` setzt die NVRAM-Variable
  `AutoBoot` auf `%00`, damit Deckel und Netzteil den Mac nicht mehr einschalten sollen (Wirkung
  auf dem MacBook9,1 NICHT GEPRÜFT); `rollback` schreibt `%03`. Ein echtes NVRAM-Schreiben ist
  nicht geprüft.
- `status` zeigt eine vierte Zeile; `rollback` ohne Schrittnamen nimmt auch `autoboot-off` zurück.
- Neue Seite `docs/de/nvram.md`: die NVRAM-Variablen des MacBook9,1.
- Das Paket hängt jetzt von `e2fsprogs` ab (`chattr`).

## 20261202.02 (2026-12-02)

**Die Werkzeuge sprechen Deutsch, wenn ein deutscher Katalog installiert ist. Englisch bleibt die
Vorgabe und der Quelltext; `PASS`, `WARN`, `FAIL`, `INFO`, `RESULT` und die Zustände von
`macbook91-hw-migrate status` bleiben in jeder Sprache englisch.**

- Meldungen, Hilfe und Berichte von `macbook91-hw-verify`, `macbook91-hw-migrate` und dem
  kernel-series-Hook sind übersetzbar (gettext, Domain `macbook91-hw-fixes`, Katalog `po/de.po`).
  Die Sprache kommt aus `LANGUAGE`, `LC_ALL`, `LC_MESSAGES` oder `LANG`; ohne Katalog erscheint der
  englische Text.
- Deutsche README und Nutzerseiten: `README.de.md`, `docs/de/`.
- Das Paket braucht beim Bauen jetzt `gettext` (`msgfmt`); das PKGBUILD nennt es in `makedepends`.

## 20261202.01 (2026-12-02)

**`macbook91-hw-verify` und der kernel-series-Hook melden mehr Probleme, und das Installationsskript
meldet eine fehlgeschlagene NVMe-Einstellung. Module, udev-Regel, Sleep-Hook, Migrationsschritte und
Exit-Status sind unverändert.**

- `macbook91-hw-verify`: `pcie_aspm=force` auf der Kernel-Kommandozeile ist jetzt ein `WARN` statt
  eines `INFO`: Die Firmware erklärt ASPM für nicht unterstützt, und die Option steht im Verdacht,
  zwei harte Abstürze ausgelöst zu haben (NICHT GEPRÜFT). Außerdem warnt es, wenn `applesmc` und
  `macsmc_acpi` beide geladen sind (Linux 7.3), weil beide den SMC ohne gemeinsame Sperre steuern.
  Ein `WARN` ändert den Exit-Status nicht.
- kernel-series-Hook: warnt, wenn DKMS `macbook91-applesmc` oder `macbook91_backlight` für einen
  installierten Kernel nicht gebaut hat, etwa weil dessen Header fehlen, und nennt den Befehl, der
  es neu baut.
- Installationsskript: meldet einen fehlgeschlagenen Schreibzugriff auf `d3cold_allowed` der NVMe,
  statt zu schweigen.
- Tests: Die Helligkeitskurve von `macbook91_backlight` wird jetzt im Userspace getestet.
- Nicht auf einem MacBook getestet: Das Hardware-Gate dieses Releases ist NOT_RUN.

## 20261123.01 (2026-11-23)

**Die Ladegrenze ist auf Linux 7.3 wieder verfügbar (festgelegt ab v7.3.5), und das installierte Paket
enthält jetzt alle Seiten aus `docs/`. Backlight-Modul, Hook-Datei, udev-Regel, Migrationsschritte
und ihre Exit-Status sind unverändert.**

- applesmc: DKMS baut `macbook91-applesmc` für die Serie 7.3 aus dem festgelegten Quelltext v7.3.5
  mit dem Patch der Ladegrenze. CachyOS 7.3.5-2 hat `applesmc` wieder, neben dem eigenen
  `macsmc-acpi`. NICHT GEPRÜFT: dass das Modul auf 7.3.5 lädt, dass die Ladegrenze dort funktioniert
  und welcher der beiden Treiber den SMC zuerst bindet ([kernel-series.md](kernel-series.md),
  `docs/FINDINGS.md`, Abschnitt Kernel 7.3).
- kernel-series-Hook: Auf 7.3 warnt er nicht mehr, dass die Ladegrenze fehlt.
- Paket: Die Seiten aus `docs/`, das Änderungsprotokoll, `test-status.json`, `coverage.json` und
  `docs/entwicklung/README.md` werden unter `/usr/share/doc/macbook91-hw-fixes/docs/` installiert,
  damit die Links der installierten README funktionieren. `FINDINGS.md` zog dorthin um.
- Doku: Die Aussagen über die fehlende Ladegrenze auf 7.3.3 sind als überholt gekennzeichnet.
- Tests: Die Serienprüfungen behandeln 7.3 als festgelegt.
- Repository: `packaging/promote-release.sh` färbt seine Schlüsselwörter auf einem Terminal ein
  (`NO_COLOR` und `FORCE_COLOR` gelten); ohne Farbe bleibt der Text gleich.

## 20261119.01 (2026-11-19)

**Die README ist kürzer und die Nutzerseiten zogen nach `docs/` um; `macbook91-hw-migrate --help`
passt auf eine Seite. Module, Hook-Datei, udev-Regel, Migrationsschritte und ihre Exit-Status sind
unverändert.**

- README: auf 88 Zeilen gekürzt, eine Seite je Aufgabe. Die Einzelheiten zogen nach
  `docs/install.md`, `docs/migrate.md`, `docs/verify.md`, `docs/brightness.md`,
  `docs/charge-limit.md` und `docs/kernel-series.md`; die Entwicklerhinweise stehen in
  `docs/entwicklung/README.md`. `docs/PLAN.md` entfällt, `docs/FINDINGS.md` nennt nur noch den
  eingestellten Plan.
- `macbook91-hw-migrate --help` zeigt jetzt eine kurze Hilfe auf einer Seite (Aufruf, Beispiele,
  Befehle, Optionen, Dateien, Exit-Status). `--help all` gibt wie bisher die volle Hilfe aus: Schritte,
  Ausgabeformat von `status`, alle Exit-Status. Nichts, was Skripte auswerten, hat sich geändert.
- Tests: Die Prüfung des applesmc-Builds entfällt mit einer Meldung auf einer Kernel-Serie ohne
  festgelegten applesmc-Quelltext (Linux 7.3, mit Absicht); eine neue Prüfung deckt die beiden
  Hilfeseiten ab.
- Repository: Der alte Resume-Runner und die `graft`-Cache-Einträge sind aus dem Baum entfernt; beide
  gehören nicht zum Paket.
