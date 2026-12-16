# OpenIPC for the Fuwei/Houwei T23ZN (T23 + GC2083)

Private, device-specific OpenIPC/builder profile derived from the supplied
8 MiB flash dump (`DUMP 2.bin`). **No image has been built or run on hardware.**
Read the whole file before flashing anything.

## What the dump showed

| Item | Value |
| --- | --- |
| SoC | Ingenic T23 (`ISVP`, `Board: ISVP (Ingenic XBurst T23 SoC)`) |
| Sensor | GalaxyCore GC2083, I2C `0x37`, MIPI 2-lane, env `sensor=gc2083` |
| Stock stream | `init_vw=2304;init_vh=1296;fps=15` (vendor's max capability) |
| Flash | 8 MiB NOR, active layout `256K(boot),544K(tag),2176K(kernel),4160K(rootfs),832K(system),192K(config),32K(bk)` |
| U-Boot | `U-Boot 2013.07-svn4316 (Nov 14 2025 - 21:11:57)`, password-protected (`houweiebjz`, `ubootpwd`) |
| Identity | `FWIFZRT_release_202501071554_houwei_houwei-VirtualBox`, `ver=CAMERA_SOC_T23ZN___V` |

Stock U-Boot boots the kernel from `0xC8000` (the `kernel` mtd partition). The
root partition the running kernel uses is the `rootfs` partition at `0x2E8000`.
No partition is named `env`, so OpenIPC's `sysupgrade` treats this as a
**fixed-slot** board: `firmware.bin` is split and written to the `kernel` and
`rootfs` slots, and the settings stay where they are.

## What is in this profile

- `br-ext-chip-ingenic/configs/t23_lite_fuwei-t23zn-gc2083_defconfig` —
  `t23_lite_defconfig` plus `BR2_OPENIPC_SNS_MODEL="gc2083"`.
- `general/package/all-patches/ingenic-opensdk/0001-t23-gc2083.patch` — ports
  OpenIPC/openingenic's `kernel/sensors/t31/gc2083/gc2083.c` to T23. Register
  tables and gain LUT are unchanged; only the MCLK setup is changed from the
  T31 `vpll`/27 MHz path to the T23 `sclka`/`mpll` path used by the existing
  T23 27 MHz sensor drivers. Adds `kernel/sensors/t23/gc2083/Kbuild`, so
  `SNS=gc2083` builds `sensor_gc2083_t23.ko`.
- `general/package/ingenic-osdrv-t23/files/sensor/gc2083.yaml` — I2C sensor
  descriptor matching the existing T23 sensor YAML files.
- `general/package/ingenic-osdrv-t23/files/sensor/params/gc2083-t23.bin.base64`
  — the GC2083 ISP tuning extracted from the dump, stored as text so it can be
  kept in a source repository. The CI workflow decodes it to `gc2083-t23.bin`
  before the build. See `PROVENANCE.md`.
- `general/overlay/usr/share/openipc/customizer.sh` — sets `sensor=gc2083`,
  shared T23 `osmem`/`rmem`, and enables an H.264 stream with OSD.
  IR-cut, LEDs, speaker, Wi-Fi and PTZ pins are deliberately **not** set:
  they were not identified in the dump. The camera ships unclaimed — setting
  a root password and accepting the Majestic EULA is the owner's job.
- `general/scripts/excludes/t23_lite.list` — drops unneeded USB/Wi-Fi modules
  and other sensors' params to keep the squashfs small.
- `PROVENANCE.md` — origin of the extracted binary and the driver port.

`load_ingenic` is untouched: with no case arm for `gc2083` it already passes
`isp_clk=200000000` to `tx-isp` and loads `sensor_gc2083_t23` with no extra
parameters; the driver's default `data_interface` is MIPI.

## Building (Linux required)

This workspace has no `git`, `wsl` or `docker`, so the build must run on a
Linux host, VM, or CI runner. From a Linux machine:

```sh
git clone --depth=1 https://github.com/OpenIPC/builder.git
cd builder
cp -r /path/to/openipc-t23-gc2083/devices/t23_lite_fuwei-t23zn-gc2083 devices/
./builder.sh t23_lite_fuwei-t23zn-gc2083
```

Or without `builder.sh`:

```sh
git clone --depth=1 https://github.com/OpenIPC/firmware.git openipc
cp -afv openipc-t23-gc2083/devices/t23_lite_fuwei-t23zn-gc2083/* openipc/
cd openipc
make BOARD=t23_lite_fuwei-t23zn-gc2083
```

The build prints a size line for the kernel and squashfs. For 8 MiB NOR the
caps are 2048 KB kernel and 5120 KB squashfs; the fixed-slot U-Boot on this
camera reads at most `BR2_OPENIPC_NOR_KERNEL_READ_SIZE` (default 2048 KB) from
the kernel slot, and `CHECK_KERNEL_READ` enforces that. If either check fails,
do not flash — prune the excludes list rather than raising a cap.

Artifacts land in `output/images/`:
- `openipc.t23-nor-lite.tgz` — separate `uImage.t23` and `rootfs.squashfs.t23`
  (the fixed-slot package).
- `openipc.t23-nor-lite-split.tgz` — combined `firmware.bin.t23`.

Both have `.md5sum` files inside. Verify them after any download or copy.

## Flashing

**Do not flash an untested image to a camera without a UART/serial recovery
path.** U-Boot here is password-protected and the dump contains no usable
password, so a bad flash may brick the device unless serial access or an
external flash programmer is available. Read OpenIPC's
[flashing](https://github.com/OpenIPC/wiki/blob/master/en/equipment-flashing.md)
and [UART](https://github.com/OpenIPC/wiki/blob/master/en/serial_pins_uart.md)
pages first.

On a camera already running OpenIPC, `sysupgrade` handles the fixed-slot
layout from either archive above; inspect its output before letting it reboot.
For a first install from stock firmware, `sysupgrade` is not present — use the
UART/TFTP or programmer route documented on the wiki, and keep a copy of the
original 8 MiB dump as a fallback.

After the first successful boot, confirm on the camera:

```sh
cat /proc/cmdline                    # mtdparts must list kernel and rootfs
ipcinfo -v; ipcinfo -s               # T23 and gc2083
cat /proc/jz/sinfo/info
lsmod | grep -E 'tx_isp|gc2083'      # tx-isp-t23 and sensor_gc2083_t23
dmesg | grep -i -E 'gc2083|isp|mclk' # sensor probe, MCLK 27 MHz
fw_printenv sensor                   # gc2083
```

Only then claim the camera and accept the EULA.

## Known limitations

- **1080p only.** The ported driver exposes `1920x1080@25fps`, the mode in
  OpenIPC's GC2083 drivers. The stock env's `2304x1296` is the sensor's
  capability, not a mode this driver registers. 1296p would need register
  tables from a board that actually runs it.
- **MCLK/reset GPIO are inherited defaults** (27 MHz, `reset_gpio=GPIO_PA(18)`,
  `pwdn_gpio=-1`) from the existing OpenIPC sensor drivers. They were not
  measured on this board. If the sensor does not probe, these are the first
  values to check against a schematic or the stock kernel.
- The `osmem`/`rmem` values in `customizer.sh` are copied from the other T23
  profiles. The stock U-Boot strings show hard-coded `mem=`/`rmem=` in
  `bootargs`, so those variables may have no effect until the bootargs are
  changed to reference them. Verify with `cat /proc/cmdline` after boot.
- **The ISP params binary is not source-built.** It is copied from the dump
  and is valid for this private build only. It cannot be submitted upstream
  as-is; the params file would need to come from the camera vendor or be
  generated by a tool with source.
- **The driver patch targets an OpenIPC-owned package** (`ingenic-opensdk`).
  Upstreaming it belongs in OpenIPC/linux; this profile applies it locally via
  `BR2_GLOBAL_PATCH_DIR`.
- **No hardware testing, no UART capture, no build.** Everything above is
  derived from the dump and the current OpenIPC sources. Treat the first boot
  as a bring-up session, not an install.
