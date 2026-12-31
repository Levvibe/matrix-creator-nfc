# Quick start

**Already have the Creator working?** Start at step 2. **Starting with a fresh
Raspberry Pi OS install?** Start at step 1.

## 1. Prepare the MATRIX Creator

Use a spare SD card. The hardware-tested NFC setup is a Raspberry Pi 3 Model B
Rev 1.2, 32-bit Raspberry Pi OS Bookworm (armhf), kernel
`6.12.62+rpt-rpi-v7`.

The companion [MATRIX Creator Pi Stack](https://github.com/Levvibe/matrix-creator-pi-stack)
provides the stock driver, HAL, hardware checks and rollback instructions.
It has a standalone installer validated offline. A fresh stock installation
alone does **not** establish NFC compatibility: the NFC release requires the
exact original initializer and FPGA fingerprint. If the new stock install
fails that check, keep it working as stock and do not change the guards.

## 2. Get and check the NFC release

On the Pi, install the prerequisites from [INSTALL.md](INSTALL.md), then:

```sh
git clone https://github.com/Levvibe/matrix-creator-nfc.git
cd matrix-creator-nfc
bash setup.sh verify-release
bash setup.sh preflight
```

Every preflight check must pass before building/staging. If file permissions
prevent reading the fingerprint, retry the read-only check with
`sudo bash setup.sh preflight`. A mismatch is a compatibility result, not a
reason to bypass the check.

## 3. Build and stage

Obtain the MATRIX kernel core source that matches the installed driver. For
a matching installation prepared with the companion repository, the source is
in its `creator-upstream/matrixio-kernel-modules/src` directory.
Use the actual path to the source for your installed core:

```sh
bash setup.sh build /path/to/matrixio-kernel-modules/src
sudo bash setup.sh stage /absolute/path/printed/by/build/matrix_nfc.ko
```

Staging does not activate NFC or change the boot choice. The build checks the
MATRIX symbol ABI and the stage command retains the exact stock fingerprint
and candidate hash checks.

## 4. Trial, verify and activate

Follow [the supervised trial](INSTALL.md#3-trial-activate-and-check) in the
installation guide. It temporarily loads the candidate, checks the microphone
path and restores the stock firmware. Only after a successful trial should you
enable NFC. Test a tag you own; verify detection, removal, re-presentation
and microphone operation after reboot.

[Rollback instructions](INSTALL.md#roll-back) restore the stock configuration.
Never bypass ABI, checksum or rescue checks.

## Troubleshooting

- **Wrong Pi / OS / kernel:** check [compatibility](COMPATIBILITY.md).
- **Missing MATRIX devices:** follow the companion [stock setup](https://github.com/Levvibe/matrix-creator-pi-stack/blob/main/STOCK-SETUP.md).
- **Fingerprint mismatch:** the NFC image is not validated for that initializer.
  Leave stock working and report the model, kernel and failing check in an
  [issue](https://github.com/Levvibe/matrix-creator-nfc/issues/new).
- **Build failure:** check the exact running kernel headers and matching source.
- **Trial failure:** keep stock firmware and review the trial service logs.
