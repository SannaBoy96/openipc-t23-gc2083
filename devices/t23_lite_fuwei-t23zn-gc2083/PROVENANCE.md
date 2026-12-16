# Provenance

## `general/package/ingenic-osdrv-t23/files/sensor/params/gc2083-t23.bin.base64`

The decoded `gc2083-t23.bin` is produced by the CI workflow from this text file.

Extracted from the user-supplied 8 MiB flash dump
(`DUMP 2.bin`, SHA256 `0B4DC60C5499E721E01902B39BB5E08957FF1F2977C85867BCBB10567B7249DB`)
at flash offset `0x6A00C`, length `0x2B0A0` (176288) bytes, SHA256
`aa53f50d5c8bfda6e1f0d2c35ad89db14e5dfa71987f6352748afa5478bb2d2d`.

The extraction is byte-exact: the 4 bytes at `0x6A008` in the dump (`4b ea 1f
bf`, little-endian `0xBF1FEA4B`) are the standard CRC32 of the extracted blob,
and the 4 bytes at `0x6A004` (`a0 b0 02 00`) are its length `0x2B0A0`.

Its header is the same `2.20 / header0` ISP-parameter format as the existing
OpenIPC T23 `*-t23.bin` files. It belongs to this camera's stock GC2083
tuning and is included **only for this private build**. It is not
source-built and must not be submitted upstream as-is; the OpenIPC firmware
tree rejects binaries without a buildable source path.

## Driver

`general/package/all-patches/ingenic-opensdk/0001-t23-gc2083.patch` ports
`kernel/sensors/t31/gc2083/gc2083.c` from OpenIPC/openingenic to T23. The
register tables and gain LUT are unchanged; only the MCLK/PLL setup follows
the T23 `sclka`/`mpll` pattern used by the existing T23 27 MHz sensors.
