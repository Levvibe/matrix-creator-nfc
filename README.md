# MATRIX Creator NFC

Use the MATRIX Creator's onboard PN512 NFC reader from a Raspberry Pi. This release includes the combined FPGA image, its matching HDL source, a Linux driver, a local Python scanner and client, and offline tests.

The combined image keeps the regular MATRIX register bus available and preserves the eight-channel microphone path. It accesses the PN512 through a Wishbone peripheral inside the FPGA. The kernel module communicates through the existing MATRIX kernel core. No jumper wires are needed.

| Start here | What it covers |
| --- | --- |
| [Quick start](QUICKSTART.md) | Check the baseline, verify the release, build and stage the driver |
| [Install and try a tag](INSTALL.md) | Compatibility, trial, activation, read-only test, and rollback |
| [Firmware source and verification](FIRMWARE.md) | Checksums, HDL build, and hardware test history |
| [Python example](examples/watch.py) | Read Type A tag presentations from the local scanner |
| [Licenses and upstream sources](LICENSE.md) | Distribution terms and dependencies |

**Hardware-tested baseline:** MATRIX Creator on a Raspberry Pi 3 Model B, 32-bit Raspberry Pi OS Bookworm (armhf), kernel 6.12.62+rpt-rpi-v7. Pi 4B and other combinations are unverified for this release. See the [compatibility table](COMPATIBILITY.md).

**New to MATRIX Creator?** The companion [MATRIX Creator Pi Stack](https://github.com/Levvibe/matrix-creator-pi-stack) includes the stock setup and hardware checks. NFC requires the exact compatible stock baseline; check it before staging.

## Call for testers

Reports from Pi 4B, 64-bit Bookworm and other configurations are welcome. [Open an issue](https://github.com/Levvibe/matrix-creator-nfc/issues/new) with your Pi model, OS architecture, kernel, and the preflight or hardware check results. Remove private information from logs. Please do not bypass guards or activate an unverified configuration.

This is an independent community project.
