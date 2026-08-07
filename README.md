# SCL011 community driver for macOS

[Deutsche Anleitung](README.de.md)

An unofficial, source-built PC/SC driver bundle for the legacy SCM Microsystems / Identiv SCL011 contactless smart-card reader:

- USB vendor ID: `04E6`
- USB product ID: `5292`
- macOS USB name: `SCL01x Contactless Reader`

The current upstream CCID device list keeps this exact USB ID disabled. This project builds a narrowly scoped driver bundle that claims only `04E6:5292`, while leaving Apple's system CCID driver untouched. Testing confirmed that no SCL011-specific timeout or protocol patch is required; the upstream driver code remains unchanged.

## Verified configuration

| Component | Tested value |
|---|---|
| Computer | Apple Silicon Mac |
| macOS | 15.7.7 |
| Reader firmware | 1.09 |
| Upstream CCID | 1.8.2, commit `5da2b4c8` |
| Application | AusweisApp 2.5.4 |
| Result | Reader and German ID card detected successfully |

The comparison was repeated with a fresh Apple smart-card service process. PC/SC enumeration, connection, card status, and AusweisApp all succeeded with only the USB ID enabled. See [upstream issue #195](https://github.com/LudovicRousseau/CCID/issues/195).

Other versions may work, but have not yet been confirmed.

## Security model

- The CCID source is fetched from the upstream repository at a pinned commit and compiled locally.
- The generated bundle contains only the SCL011 `04E6:5292` device entry.
- Apple's driver in `/usr/libexec` is not modified.
- Administrator access is used only to copy or remove this project's bundle under `/usr/local/libexec/SmartCardServices/drivers`.
- The bundle is ad-hoc signed locally. It is not notarized by Apple.

Review the scripts before running them. This is an unsupported community workaround, not an Identiv, Apple, Governikus, or German-government product.

## Requirements

- macOS on Apple Silicon or Intel
- [Homebrew](https://brew.sh/)
- Xcode Command Line Tools
- Internet access while building

## Install

```sh
git clone https://github.com/sorendohmen/scl011-macos-driver.git
cd scl011-macos-driver
./install.sh
```

After installation, unplug the reader, wait five seconds, reconnect it, and restart AusweisApp.

## Verify

Place a card on the reader and run:

```sh
./verify.sh
```

The probe lists PC/SC readers and reports whether a card answered. It does not print or store card contents.

## Uninstall

```sh
./uninstall.sh
```

## Troubleshooting

- Confirm that macOS sees USB ID `04E6:5292` in System Information.
- Connect the reader directly if a dock causes USB disconnects.
- Restart AusweisApp after installing the driver.
- Run `./verify.sh` before troubleshooting the application.
- A major macOS update may require rebuilding and reinstalling the bundle.

## License

The scripts and probe in this repository are MIT licensed. The downloaded upstream CCID driver remains covered by its own LGPL-2.1-or-later license.
