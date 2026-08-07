# Re-enable or document SCM SCL011 USB 04E6:5292 on current macOS

## Summary

The legacy SCM Microsystems SCL011 (`04E6:5292`) is listed as disabled in `src/supported_readers.txt`, while the closely related `04E6:5293` remains enabled and receives the SCL011 timeout workaround.

I tested a narrowly scoped CCID 1.8.2 bundle on an Apple Silicon Mac running macOS 15.7.7. Adding `04E6:5292` to the generated `Info.plist` made the reader work through Apple's PC/SC framework and AusweisApp 2.5.4.

Reproducer, installer, and complete patch: https://github.com/soerendohmen/scl011-macos-driver

## Hardware and software

- Reader: SCM Microsystems Inc. SCL011 / “SCL01x Contactless Reader”
- USB ID: `04E6:5292`
- Firmware: 1.09
- Mac: Apple Silicon
- macOS: 15.7.7
- CCID: 1.8.2, commit `5da2b4c8de069d0159b820345ae73e77c3b7fd15`
- Application: AusweisApp 2.5.4

## Result

- macOS loaded the separate IFD bundle.
- `SCardListReaders` returned `SCM Microsystems Inc. SCL011 Contactless Reader`.
- `SCardConnect` and `SCardStatus` succeeded with a German ID card.
- AusweisApp detected and used the reader.
- A controlled comparison with `src/ccid.c` and `src/ccid.h` completely unchanged produced the same successful result after restarting the Apple smart-card service and reconnecting the reader.

## Patch outline

1. Include `04E6:5292` in the generated reader list.
2. No SCL011-specific timeout or protocol patch is required.

Would you accept a pull request re-enabling this USB ID, or was it disabled for a known compatibility or safety reason that should instead be documented?
