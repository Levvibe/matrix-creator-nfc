# MATRIX Creator NFC

Use the MATRIX Creator's onboard PN512 NFC reader from a Raspberry Pi. This release includes the combined FPGA image, its matching HDL source, a Linux driver, a local Python scanner and client, and offline tests.

The combined image keeps the regular MATRIX register bus available and preserves the eight-channel microphone path. It accesses the PN512 through a Wishbone peripheral inside the FPGA. The kernel module communicates through the existing MATRIX kernel core. No jumper wires are needed.

| Start here | What it covers |
| --- | --- |
| [Install and try a tag](INSTALL.md) | Compatibility, trial, activation, read-only test, and rollback |
| [Firmware source and verification](FIRMWARE.md) | Checksums, HDL build, and hardware test history |
| [Python example](examples/watch.py) | Read Type A tag presentations from the local scanner |
| [Licenses and upstream sources](LICENSE.md) | Distribution terms and dependencies |

**Hardware-tested baseline:** MATRIX Creator on a Raspberry Pi 3 Model B, 32-bit Raspberry Pi OS Bookworm (armhf), kernel 6.12.62+rpt-rpi-v7. Pi 4B and other combinations are unverified for this release. See the [compatibility table](COMPATIBILITY.md).

This is an independent community project.
