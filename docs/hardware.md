# Hardware

The cloud runs on one laptop with one external SSD. This page records what that hardware is and how healthy it was when the build started. Nothing here identifies the individual unit: serial numbers and device IDs stay off GitHub.

## Host

| Item | Value |
|---|---|
| OS | Ubuntu 26.04, kernel 7.0, Secure Boot on |
| CPU and memory | Intel i5-13420H, 64 GB RAM |
| GPU | NVIDIA RTX 4050 Laptop, 6 GB |
| Internal SSD | 1 TB NVMe, holds the OS and, from Phase 2, the encrypted backup |

## External drive (the vault)

| Item | Value |
|---|---|
| Enclosure | PiBOX INSPIRE, JMicron JMS583 USB-to-NVMe bridge (USB ID `152d:0583`), firmware 4401 |
| SSD inside | Micron MTFDKBA512TFH, 512 GB NVMe (an OEM laptop drive) |
| Link | USB 3.2 Gen 1 (5 Gbit/s) capable. Day 2 tests ran through a USB 2.0 hub at 480 Mbit/s, about 42 MB/s |
| Naming | Scripts use the drive's `/dev/disk/by-id/` name, never `/dev/sdX`, which changes between plug-ins |

### Health baseline, 31 December 2026

Read with `smartctl -d sntjmicron`. The JMS583 only passes NVMe health data through when the kernel's `uas` driver is off for it; see [Reading SMART through the enclosure](#reading-smart-through-the-enclosure).

| Field | Value | Meaning |
|---|---|---|
| Overall self-assessment | PASSED | |
| Critical Warning | 0x00 | No warning flags |
| Media and Data Integrity Errors | 0 | No unrecoverable data errors |
| Available Spare | 100% (threshold 5%) | Full reserve of spare blocks |
| Percentage Used | 24% | A quarter of the rated write endurance is used |
| Data written / read | 97.6 TB / 38.1 TB | The drive had a full earlier life |
| Power-on hours / power cycles | 2,902 / 8,395 | |
| Unsafe shutdowns | 334 | From its earlier life in a laptop |
| Temperature | 43 °C (warning 80 °C) | |
| Self-test log | Short and extended passed | |

**Verdict:** healthy and fit for the vault, but second-hand. That is one more reason the plan keeps a verified, encrypted backup on a separate disk. Percentage Used is re-read monthly; a jump, a non-zero Critical Warning or any media error means replacing the drive.

### Full read test, 31 December 2026

Every block read once with `gnudd if=<drive> of=/dev/null bs=16M iflag=direct`, while watching the kernel log.

| Result | Value |
|---|---|
| Bytes read | 512,110,190,592 (the whole drive) |
| Time and speed | 12,223 s (3 h 24 min) at 41.9 MB/s, the USB 2.0 hub's limit |
| I/O errors | 0 |
| USB resets or disconnects | 0 for the drive |

## Reading SMART through the enclosure

With the default `uas` driver, `smartctl -d sntjmicron` fails with `Read NVMe Identify Controller failed`. Turning UAS off for this bridge until the next reboot makes it work:

```bash
udisksctl unmount -b /dev/sdX1 && udisksctl power-off -b /dev/sdX
echo '152d:0583:u' | sudo tee /sys/module/usb_storage/parameters/quirks
# unplug, wait 5 s, plug in again
sudo smartctl -d sntjmicron -a /dev/disk/by-id/<drive>
```

The setting is lost on reboot, and the drive is slower without UAS, so it is used only for health reads.

## Notes for Ubuntu 26.04

`dd` is the uutils (Rust) version, which fails on this drive with `IO error: Invalid input` when `iflag=direct` is used. The GNU version is installed as `gnudd` and works.
