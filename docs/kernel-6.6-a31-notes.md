# Linux 6.6 Bring-Up Notes — Samsung Galaxy A31 (`MT6768` / Helio P65)

> Parallel hardware/kernel research track alongside `andarium-virtual-device`.

## Target Platform

| Field | Value |
| :--- | :--- |
| **Device** | Samsung Galaxy A31 |
| **SoC** | MediaTek MT6768 (Helio P65) |
| **Kernel Branch** | Linux 6.6 (custom port / WIP) |
| **Current Iteration** | **v82** |
| **Notable Milestone** | Hard-brick recovery completed at **v70** |
| **Overall Status** | Active debugging & stabilization (not for daily use) |

## Iteration Summary

| Iteration | Status | Notes |
| :--- | :--- | :--- |
| `v1 – v69` | Archived | Early bring-up, defconfig alignment, DTS/driver integration experiments. |
| `v70` | **Hard Brick → Recovered** | Boot failure triggered hard brick condition; device recovered and recovery procedure verified before continuing. |
| `v71 – v81` | Iterative Debugging | Post-recovery bring-up adjustments, boot stability checks, and regression isolation. |
| `v82` | **Current** | Active baseline for ongoing Linux 6.6 debugging on MT6768. |

## Post-v70 Recovery Checklist

Whenever testing high-risk kernel changes (early init, clock/regulator trees, storage controller drivers, or PMIC bindings):

1. Keep a known-good stock/previous boot image backed up locally **before** flashing.
2. Document the exact commit/defconfig delta between iteration `N-1` and `N`.
3. Never change multiple critical subsystems (e.g., clocks + PMIC + UFS/eMMC) in a single untested build.
4. Capture `uname -a`, `dmesg` / `pstore` (if available), and `logcat` immediately on any partial boot.

## Iteration Log Template

Copy the block below for each new build (`v83`, `v84`, ...):

```markdown
### vXX — YYYY-MM-DD
- **Base / Commit:** `<hash or tag>`
- **Goal:** Short description of what changed in this build.
- **Defconfig / DTS Changes:**
  - `...`
- **Test Result:** `No boot | Bootloop | Early boot | Partial OS | Stable`
- **Logs / Observations:**
  - Key panic/hang point, `pstore`/`last_kmsg` excerpt, or driver probe status.
- **Next Action:**
  - Concrete single hypothesis for `vXX+1`.
```

## Open Tracking Items (MT6768 / Linux 6.6)

- [ ] Consolidate clean minimal diff against upstream Linux 6.6 base.
- [ ] Document verified working peripherals vs. stubbed/disabled drivers for `v82`.
- [ ] Record exact power/PMIC and display panel init parameters that are confirmed safe post-v70.
- [ ] Evaluate compatibility hooks for running isolated userspace tests on top of this kernel once stable.

## Safety Warning

Kernel development on MediaTek devices carries a real risk of soft or hard bricks. All builds documented here are strictly experimental and intended for developers with recovery procedures and full backups in place.
