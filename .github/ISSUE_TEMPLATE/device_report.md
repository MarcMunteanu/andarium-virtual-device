---
name: Device Boot Report
about: Submit a compatibility or boot report from a real Android device
title: "[Device Report] <Manufacturer Model> — Host Android <X> / Guest <Y>"
labels: ["device-report", "compatibility"]
assignees: []
---

### Device Information
- **Manufacturer / Model:** (e.g., Samsung Galaxy S21)
- **Codename / SoC:** (e.g., `o1s` / Exynos 2100 or Snapdragon 888)
- **Host Android Version & Build:** (e.g., Android 15, stock)
- **Root / Bootloader Status:**
  - [ ] Unrooted
  - [ ] Bootloader locked
  - [ ] No DSU / no partition modifications
- **Guest / Target Tested:** (e.g., Android 17 PoC / Linux 6.6 custom kernel)

### Boot & Feature Status
| Component | Status (`Working` / `Partial` / `Broken` / `Not Tested`) | Notes |
| :--- | :---: | :--- |
| Boot to UI | | |
| Basic Apps (e.g., Calculator) | | |
| Display / GPU Acceleration | | |
| Memory / Stability | | |
| Battery / Power State | | |
| Storage | | |
| Camera | | |

### Steps / Environment Summary
Describe the runtime setup briefly (e.g., `systemd` version, compatibility flags, kernel iteration if testing MT6768).

### Diagnostic Report
Run `./tools/collect_boot_report.sh` and attach or paste the **redacted** output below.

> **Privacy reminder:** Remove personal serial numbers, account emails, or private paths before submitting.

<details>
<summary>Paste redacted report excerpt</summary>

```text
(paste output here)
```

</details>
