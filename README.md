# Repos Added For Plasma-Sensor-Mods And Windowedplasmoid.

✨ CachyOS & Arch

✨ Leap 16.0 & 16.1

✨ Mageia Cauldron

✨ Tumbleweed

✨ All repos contain Plasma Sensor Modifications And Windowedplasmoid packages.



## 🔗 [Arch & Mageia Cauldron  Package Repo](https://download.opensuse.org/repositories/home:/Yankee495/)



## 🔗 [Tumbleweed & Leap Package Repo](https://download.opensuse.org/repositories/home:/Yankee495:/branches:/openSUSE:/Factory/)



# plasma-sensor-mods

> **Note:** These build scripts are written for **CachyOS / Arch Linux**. However, if you know how to apply standard `-p1` patches, you can build them on any Linux distribution.

Two companion enhancements for **KDE Plasma 6 System Monitor** (`plasma-systemmonitor` and desktop/windowed sensor widgets)—install **either one independently** or **both together**:

1. **3-Decimal Sensor Precision + Integer RPMs (`libksysguard`)**
2. **Full Intel Arc (`i915` & `Xe`) GPU Sensors (`ksystemstats`)**

## 🔗 Related Projects

- **[windowedplasmoid](https://github.com/yankee495/windowedplasmoid)** — Run KDE Plasma 6 widgets as standalone, resizable windows with per-widget **Color Schemes**, **Plasma SVG Styles**, **System Monitor presets**, **frameless floating mode**, and **per-widget blur**.


---

## ✨ What Each Modification Does

### 1. 3-Decimal Sensor Precision & Clean RPMs (`libksysguard`)
- **3 Decimal Places by Default:** Stops KDE widgets from rounding **Volts (`V`)**, **Watts (`W`)**, and **Amperes (`A`)** to a single decimal place (for example, displaying `0.968 V` or `1.272 V` instead of `1.0 V` or `1.3 V`).
- **Integer Fan RPMs:** Removes the unnecessary `.0` decimal from fan speed readings (`2043 RPM` instead of `2043.0 RPM`).
- **Why It Matters:** Essential when tuning undervolts, idle Vcore drops, or monitoring exact board/GPU power draw.
- *Submitted upstream as KDE Bug/MR [`#528611`](https://kde.org).*

### 2. Full Intel Arc (`i915` & `Xe`) GPU Sensors (`ksystemstats`)
- **Unlocks Missing Hardware Sensors:** Exposes the full set of hwmon sensors for **Intel Arc A-Series (e.g., A750)**, **B-Series (e.g., B580)**, and **Intel iGPUs** across both the **`i915`** and **`Xe`** kernel drivers.
- **Automatic Daemon Restart:** Automatically restarts `plasma-ksystemstats.service` after installation so the new sensors appear immediately in System Monitor.

---

## 📦 Repository Contents

| File | Purpose |
| :--- | :--- |
| `libksysguard-higher-electrical-precision-rpm-fix.sh` | Clones Arch's `libksysguard`, applies the 3-digit precision & RPM patch, compiles, and installs |
| `libksysguard-precision-with-rpm.patch` | Patch adding 3-decimal precision (`V`, `W`, `A`) and integer `RPM` formatting |
| `ksystemstats-intel-i915-xe-power-fix.sh` | Clones Arch's `ksystemstats`, applies both `i915` and `Xe` GPU sensor patches, compiles, and installs |
| `ksystemstats-i915-power.patch` | Adds missing Intel GPU sensors for the `i915` driver |
| `ksystemstats-xe-power.patch` | Adds missing Intel GPU sensors for the `Xe` driver |

---

## 🚀 Building & Installing (CachyOS / Arch Linux)

Make sure both build scripts are executable:

```bash
chmod +x *.sh
```

### Option A: Install 3-Decimal Precision + Clean RPMs Only
```bash
./libksysguard-higher-electrical-precision-rpm-fix.sh
```
Then log out and back in (or restart Plasma Shell) to load the updated `libksysguard` library:
```bash
systemctl --user restart plasma-plasmashell.service
```

### Option B: Install Intel Arc (`i915` & `Xe`) GPU Sensors Only
```bash
./ksystemstats-intel-i915-xe-power-fix.sh
```
*(The script automatically restarts `plasma-ksystemstats.service` when finished.)*

### Option C: Install Both
Run both scripts in order, then restart `plasma-plasmashell.service`:

```bash
./libksysguard-higher-electrical-precision-rpm-fix.sh
./ksystemstats-intel-i915-xe-power-fix.sh
systemctl --user restart plasma-plasmashell.service
```

> **Note on System Updates:** Because these scripts patch official Arch/CachyOS packages (`pkgrel` bumped with `.1`), if a future KDE Plasma system update overwrites `libksysguard` or `ksystemstats`, simply re-run the script(s) to rebuild against the latest version.

---

## 📄 License

GPL-2.0-or-later (matching upstream KDE `libksysguard` and `ksystemstats`).

✨ Example Widgets.

Example using i915 with ARC A750.
![Example using i915 with ARC A750.](i915_Sensors_Screenshot.jpg)


Example using Xe with ARC A750.
![Example using Xe with ARC A750.](Xe_Sensors_Screenshot.jpg)
