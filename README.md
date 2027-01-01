# Andarium Virtual Device

> **Rootless, non-destructive userspace isolation for booting newer Android versions on stock Android devices — alongside a custom Linux 6.6 bring-up for MediaTek MT6768.**

[![Platform](https://img.shields.io/badge/Platform-Android%2015%2B-3DDC84?logo=android&logoColor=white)](https://developer.android.com/)
[![Root](https://img.shields.io/badge/Root-Not%20Required-brightgreen)](#how-this-differs-from-dsu--traditional-emulators)
[![Bootloader](https://img.shields.io/badge/Bootloader-Locked%20Compatible-blue)](#how-this-differs-from-dsu--traditional-emulators)
[![Kernel](https://img.shields.io/badge/Kernel-Linux%206.6%20WIP%20(MT6768)-orange)](docs/kernel-6.6-a31-notes.md)
[![Status](https://img.shields.io/badge/Status-Experimental%20PoC-yellow)](#known-limitations--roadmap)
[![License](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

---

## Overview

**Andarium Virtual Device** (`andarium-virtual-device`) is an experimental research project exploring two complementary tracks in Android systems engineering:

1. **Rootless Userspace Virtualization (Primary Track):** Booting an isolated **Android 17** guest environment directly on top of a stock, unrooted **Samsung Galaxy S21** running **Android 15** — with a **locked bootloader**, **no DSU (Dynamic System Updates)**, **no partition modifications**, **no `vbmeta` patching**, and **zero user data loss**.
2. **Linux 6.6 Custom Kernel Bring-Up (Parallel Track):** Maintaining and debugging a custom **Linux 6.6** kernel for the **Samsung Galaxy A31 (MT6768 / Helio P65)**, currently at iteration **v82** (including post-hard-brick recovery from **v70**).

> **Status Disclaimer:** This repository is a **working proof of concept (PoC)**, not a daily-driver ROM or production hypervisor. Basic Android 17 boot and core UI/app execution (e.g., Calculator) are verified on Galaxy S21. Hardware passthrough features such as full GPU acceleration, Camera HAL bridging, and accurate battery/storage virtualization are still under active development.

---

## How This Differs from DSU & Traditional Emulators

| Approach | Root Required | Bootloader Unlock | Touches `vbmeta` / Partitions | Data Loss Risk | Host Android Remains Running |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Custom ROM / GSI** | Usually | Yes | Yes | High (wipe required) | No |
| **DSU (Dynamic System Updates)** | No | Yes (typically) | Allocates dynamic partition | Low–Medium | No (reboots device) |
| **Full VM / QEMU (Software)** | No | No | No | None | Yes (heavy overhead) |
| **Andarium Virtual Device** | **No** | **No** | **No** | **None** | **Yes (isolated userspace)** |

Instead of replacing the host kernel or writing to protected block devices, Andarium runs the guest Android userspace inside an unprivileged, sandboxed compatibility layer coordinated with host userspace primitives (`systemd` 248.5 tooling/compatibility layers in test environments, scoped logging, and virtualized state mocks).

---

## Device Compatibility Matrix

| Device | SoC | Host OS | Track | Verified State | Pending / Broken |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Samsung Galaxy S21** | Exynos 2100 / Snapdragon 888 (stock) | Android 15 (locked, unrooted) | Guest Android 17 | Boot successful, system UI renders, Calculator works | Battery/storage mock services, Camera HAL, GPU acceleration tuning |
| **Samsung Galaxy A31** | MediaTek MT6768 (Helio P65) | Custom bring-up | Linux 6.6 Kernel | Iteration **v82** active; recovered from hard brick at **v70** | Stabilization, peripheral drivers, upstream sync (see [kernel notes](docs/kernel-6.6-a31-notes.md)) |

---

## Quick Start / Architecture

### Architecture Overview

```mermaid
flowchart TB
    subgraph Host["Host Android 15 (Stock, Locked Bootloader, Unrooted)"]
        HW["SoC Hardware (CPU / RAM / Display / Modem)"]
        HK["Stock Host Kernel & Verified Boot (vbmeta untouched)"]
        HS["Host Services & SurfaceFlinger"]
        HW --> HK --> HS
    end

    subgraph Sandbox["Andarium Isolated Userspace Layer (No Root, No Partition Writes)"]
        RT["Userspace Runtime & Compatibility Layer\n(systemd 248.5 / env orchestration)"]
        LOG["Log Capture & Diagnostics\n(boot logs, logcat, memory telemetry)"]
        MOCK["Device State Mocks (WIP)\n(Battery, Storage, Sensors)"]
        RT --> LOG
        RT --> MOCK
    end

    subgraph Guest["Guest Environment: Android 17 (PoC)"]
        SYS["Android 17 Framework & System Server"]
        UI["System UI & Basic Apps (e.g., Calculator)"]
        SYS --> UI
    end

    HS <-->|"Unprivileged IPC / Display Output"| RT
    RT --> SYS
    MOCK -.->|"Virtualized Signals (planned)"| SYS
```

For a deep dive into the boundary between host and guest, IPC assumptions, and diagnostic tooling, see [`docs/architecture.md`](docs/architecture.md).

### Collecting a Boot & Diagnostic Report

You can use the included safe, read-only ADB script to capture a standardized diagnostic report from a connected device (no root, no writes to device partitions):

```bash
chmod +x tools/collect_boot_report.sh
./tools/collect_boot_report.sh
```

Optionally specify a device serial and custom output directory:

```bash
./tools/collect_boot_report.sh -s <ADB_SERIAL> -o ./reports
```

The script collects:
- Basic device & build metadata (`getprop` subset)
- Kernel version (`uname -a` / `/proc/version`)
- Memory footprint (`/proc/meminfo` & `dumpsys meminfo`)
- Graphics compositor summary (`dumpsys SurfaceFlinger`)
- Recent `logcat` snapshot (bounded, safe for sharing in issues)

Once generated, attach or paste the summary into a new issue using the [Device Report template](.github/ISSUE_TEMPLATE/device_report.md).

---

## Repository Structure

```text
andarium-virtual-device/
├── .github/
│   └── ISSUE_TEMPLATE/
│       └── device_report.md      # Community boot/compatibility report template
├── docs/
│   ├── architecture.md           # Technical design of the rootless isolation layer
│   └── kernel-6.6-a31-notes.md   # Linux 6.6 bring-up log for Galaxy A31 (MT6768)
├── tools/
│   └── collect_boot_report.sh    # Safe, read-only ADB diagnostics collector
├── .gitignore                    # Excludes logs, reports, build artifacts, secrets
├── LICENSE                       # MIT License
└── README.md
```

---

## Known Limitations & Roadmap

### What Works Today
- [x] Booting **Android 17** guest userspace on stock **Samsung Galaxy S21** (Android 15, unrooted, locked bootloader).
- [x] Basic UI rendering and core app launch (verified with Calculator).
- [x] Non-destructive execution (zero partition/DSU/`vbmeta` modifications, host data untouched).
- [x] Safe ADB telemetry collection script for community issue reporting.
- [x] Hard-brick recovery workflow documented and active **Linux 6.6** development resumed through **v82** on Galaxy A31.

### In Progress / Planned
- [ ] **GPU Acceleration:** Reduce software-rendering overhead and improve frame pacing under host compositor constraints.
- [ ] **RAM / zram Tuning:** Optimize guest memory pressure, page reclaiming, and host coexistence limits.
- [ ] **Battery & Storage Mock Services:** Replace stubbed/missing power and dynamic storage interfaces with stable virtualized providers.
- [ ] **Camera HAL Bridging:** Investigate unprivileged frame forwarding or virtual camera backend options.
- [ ] **Linux 6.6 (MT6768) Stabilization:** Document and verify regressions/fixes post-v82 in [`docs/kernel-6.6-a31-notes.md`](docs/kernel-6.6-a31-notes.md).
- [ ] **Expanded Device Matrix:** Validate boot reports from additional locked Android 15+ devices via community submissions.

---

## Contributing

Boot reports and kernel debugging notes are welcome:
1. Run `./tools/collect_boot_report.sh` against your test device.
2. Open an issue with the **Device Boot Report** template.
3. For documentation or script improvements, submit a pull request keeping changes minimal, safe, and non-destructive.

> Please **never** commit personal `logcat` dumps containing private accounts, IMEI/serial numbers, or proprietary vendor blobs without redaction.

---

## License

This project is licensed under the [MIT License](LICENSE).
