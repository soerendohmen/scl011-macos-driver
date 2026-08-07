# SCL011-Community-Treiber für macOS

Ein inoffizieller, lokal gebauter PC/SC-Treiber für den älteren kontaktlosen Kartenleser SCM Microsystems / Identiv SCL011:

- USB-Herstellerkennung: `04E6`
- USB-Gerätekennung: `5292`
- USB-Name unter macOS: `SCL01x Contactless Reader`

Die aktuelle Geräteliste des Open-Source-CCID-Treibers führt genau diese USB-Kennung als deaktiviert. Dieses Projekt baut ein eng begrenztes Treiberpaket, das ausschließlich `04E6:5292` übernimmt. Apples eingebauter CCID-Treiber bleibt unverändert. Der Vergleichstest hat bestätigt, dass keine SCL011-spezifische Zeitlimit- oder Protokolländerung erforderlich ist; der eigentliche Upstream-Treibercode bleibt unverändert.

## Erfolgreich getestete Konfiguration

| Bestandteil | Getesteter Wert |
|---|---|
| Computer | Mac mit Apple Silicon |
| macOS | 15.7.7 |
| Leser-Firmware | 1.09 |
| CCID-Quellcode | 1.8.2, Commit `5da2b4c8` |
| Anwendung | AusweisApp 2.5.4 |
| Ergebnis | Leser und deutscher Personalausweis erfolgreich erkannt |

Der Vergleich wurde mit einem frisch gestarteten Apple-Smartcard-Dienst wiederholt. PC/SC-Erkennung, Verbindung, Kartenstatus und AusweisApp funktionierten, obwohl ausschließlich die USB-Kennung aktiviert war. Siehe [Upstream-Ticket #195](https://github.com/LudovicRousseau/CCID/issues/195).

Andere Versionen können funktionieren, wurden bislang aber nicht bestätigt.

## Sicherheitskonzept

- Der CCID-Quellcode wird von seinem offiziellen Repository mit festgelegtem Commit geladen und lokal kompiliert.
- Das erzeugte Paket enthält ausschließlich die Gerätekennung des SCL011 `04E6:5292`.
- Apples Treiber unter `/usr/libexec` wird nicht verändert.
- Administratorrechte werden nur benötigt, um dieses Treiberpaket unter `/usr/local/libexec/SmartCardServices/drivers` zu installieren oder zu entfernen.
- Das Paket wird lokal mit einer Ad-hoc-Signatur versehen und ist nicht von Apple notarisiert.

Bitte die Skripte vor der Ausführung prüfen. Dies ist ein nicht unterstützter Community-Workaround und kein Produkt von Identiv, Apple, Governikus oder einer deutschen Behörde.

## Voraussetzungen

- macOS auf Apple Silicon oder Intel
- [Homebrew](https://brew.sh/)
- Xcode Command Line Tools
- Internetzugang während des Builds

## Installation

```sh
git clone https://github.com/sorendohmen/scl011-macos-driver.git
cd scl011-macos-driver
./install.sh
```

Danach den Leser abziehen, fünf Sekunden warten, wieder anschließen und die AusweisApp neu starten.

## Prüfung

Eine Karte auf den Leser legen und ausführen:

```sh
./verify.sh
```

Die Prüfung listet die PC/SC-Leser auf und meldet, ob eine Karte geantwortet hat. Karteninhalte werden weder angezeigt noch gespeichert.

## Deinstallation

```sh
./uninstall.sh
```

## Fehlerbehebung

- In den macOS-Systeminformationen prüfen, ob die USB-Kennung `04E6:5292` erscheint.
- Bei USB-Abbrüchen den Leser testweise ohne Dock anschließen.
- Die AusweisApp nach der Treiberinstallation neu starten.
- Vor der Fehlersuche in der Anwendung `./verify.sh` ausführen.
- Nach einem größeren macOS-Update kann ein erneuter Build nötig sein.

## Lizenz

Die Skripte und das Prüfprogramm dieses Repositorys stehen unter der MIT-Lizenz. Für den heruntergeladenen CCID-Treiber gilt weiterhin dessen eigene LGPL-2.1-or-later-Lizenz.
