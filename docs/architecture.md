# Architecture

This document describes the technical boundaries, execution model, and diagnostics design of **Andarium Virtual Device**.

## Design Goals

1. **Zero privilege escalation:** Operate strictly without `su`, custom `magisk`/KernelSU patches, or kernel exploits.
2. **Locked-bootloader compatibility:** Never require `fastboot flashing unlock` or OEM unlock toggles.
3. **No partition mutation:** Leave `boot`, `init_boot`, `vendor_boot`, `system`, `super`, and `vbmeta` completely untouched.
4. **No DSU dependency:** Avoid Dynamic System Updates and the reboot/slot allocation flow.
5. **Non-destructive rollback:** Stopping or removing the guest environment leaves the host Android installation and user data intact.

## High-Level Execution Layers

```text
+-------------------------------------------------------------------+
|  Guest Android 17 Userspace (Experimental PoC)                    |
|  - System server & framework services                             |
|  - System UI & basic apps (e.g., Calculator verified)             |
+-------------------------------------------------------------------+
|  Andarium Userspace Runtime & Compatibility Layer                 |
|  - Process / service orchestration (systemd 248.5 test env)       |
|  - Mocked device state backends (Battery / Storage — WIP)         |
|  - Boot log & logcat capture hooks                                |
+-------------------------------------------------------------------+
|  Host Android 15 Userspace (Stock, Unrooted)                      |
|  - SurfaceFlinger / display composition boundary                  |
|  - Standard app/shell sandboxing & cgroup/memory limits           |
+-------------------------------------------------------------------+
|  Stock Host Kernel + Verified Boot (vbmeta unmodified)            |
+-------------------------------------------------------------------+
```

## Key Subsystems

### 1. Host / Guest Isolation Boundary
- The guest environment executes strictly inside userspace boundaries granted to an unprivileged host context.
- Because the host kernel is never replaced, hardware access is mediated through standard userspace interfaces and compatibility shims rather than direct device-node ownership (`/dev/block/*`, raw DRM/KMS nodes, etc.).
- This guarantees that a guest crash cannot brick the host OS or corrupt persistent verified partitions.

### 2. Service & Environment Orchestration (`systemd` 248.5 Compatibility)
- In the current test environment, `systemd` 248.5 and companion userspace compatibility layers are used to organize runtime lifecycle, logging pipelines, and service supervision for the isolated environment.
- Services that normally depend on privileged Android init or vendor HALs are either deferred, isolated, or targeted for mock providers.

### 3. Graphics & UI Path
- Current state on **Samsung Galaxy S21 (Android 15 host)**:
  - Guest **Android 17** boots and reaches a usable UI state.
  - Core lightweight applications (verified with Calculator) launch and respond normally.
- Current limitation:
  - Direct GPU passthrough without root/vendor-driver modifications is restricted by host SELinux policies and graphics HAL isolation. Frame pacing and hardware acceleration tuning remain open roadmap items.

### 4. Device State Virtualization (Battery, Storage, Camera)
Because guest Android expects system services for power, storage, and media hardware, missing or restricted host bindings must be mocked or bridged:

| Subsystem | Current Status | Notes |
| :--- | :--- | :--- |
| **Display / UI** | Working (PoC) | Basic System UI & Calculator verified on S21 |
| **Battery / Power** | Pending (Mock) | Virtualized battery/thermal service planned |
| **Storage** | Pending (Mock) | Dynamic scoped storage mapping under design |
| **Camera HAL** | Pending | Requires unprivileged bridge or virtual camera backend |
| **GPU Acceleration** | In Progress | Tuning rendering path and reducing CPU fallback overhead |

### 5. Observability & Boot Diagnostics
Debugging an isolated Android userspace without root relies heavily on read-only host telemetry:
- **`logcat`:** Captured across boot transitions to spot crashing services, missing HAL interfaces, and permission denials.
- **`dumpsys SurfaceFlinger`:** Used to inspect active layers, display configuration, and compositor health.
- **Memory telemetry (`/proc/meminfo`, `dumpsys meminfo`):** Tracks combined host + guest RAM pressure and informs future `zram` tuning.
- **Kernel identity (`uname -a`, `/proc/version`):** Correlates host kernel capabilities with runtime behavior across devices.

See [`tools/collect_boot_report.sh`](../tools/collect_boot_report.sh) for the automated collector implementing these checks.

## Security & Privacy Considerations

- Andarium intentionally does **not** weaken Verified Boot (`vbmeta`) or SELinux enforcing mode on the host.
- Diagnostic scripts are read-only and avoid reading personal user content directories.
- Users sharing reports publicly should review and redact any device serial numbers, account identifiers, or local IP addresses if present in raw `logcat` excerpts.
