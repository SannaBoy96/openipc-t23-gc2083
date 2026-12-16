# T23 + GC2083 OpenIPC profile

Private OpenIPC/builder device profile for the Fuwei/Houwei T23ZN camera
identified from the supplied 8 MiB flash dump. Nothing here has been built or
tested on hardware yet.

## Layout

```
.github/workflows/build.yml         Linux CI build + artifact upload
devices/t23_lite_fuwei-t23zn-gc2083/
  README.md                        full build, flash and bring-up notes
  PROVENANCE.md                    origin of the extracted params binary
  br-ext-chip-ingenic/configs/     board defconfig
  general/package/all-patches/     T31 -> T23 GC2083 driver port
  general/package/ingenic-osdrv-t23/files/sensor/
                                   gc2083.yaml + gc2083-t23.bin.base64
  general/overlay/usr/share/openipc/customizer.sh
  general/scripts/excludes/        t23_lite.list
```

## Build on GitHub

1. Create a new empty GitHub repository.
2. Push this directory to it as its root:

   ```sh
   cd openipc-t23-gc2083
   git init
   git add .
   git commit -m 'Add T23 + GC2083 device profile'
   git remote add origin https://github.com/<you>/<repo>.git
   git push -u origin main
   ```

3. The `Build OpenIPC for Fuwei/Houwei T23ZN` workflow runs on every push to
   `main`. You can also start it manually from the Actions tab with
   **Run workflow**. The manual run has a `firmware_ref` input: leave it blank
   for OpenIPC/firmware HEAD, or pin a commit/tag if a later upstream change
   makes the driver patch stop applying.
4. When it finishes, download `t23_lite_fuwei-t23zn-gc2083` from the run's
   **Artifacts** section. It contains:
   - `openipc.t23-nor-lite.tgz` — separate `uImage.t23` and
     `rootfs.squashfs.t23` (fixed-slot package);
   - `openipc.t23-nor-lite-split.tgz` — combined `firmware.bin.t23`;
   - the loose `firmware.bin`, `uImage` and `rootfs.squashfs` for inspection.

The workflow installs the repo's own dependency list, clones
`OpenIPC/firmware`, copies this profile over it, decodes the base64 params
blob into `gc2083-t23.bin`, runs `make BOARD=t23_lite_fuwei-t23zn-gc2083`,
and verifies the MD5 files inside each archive before uploading. A failed
size check fails the job — do not flash an artifact from a red run.

## Local build

The same profile can be applied by hand on any Linux host; see the
`devices/t23_lite_fuwei-t23zn-gc2083/README.md` for the commands and the
flashing precautions. Do not flash until the image has built cleanly and a
UART/serial recovery path is available.
