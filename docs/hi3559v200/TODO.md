# Porting checklist

- [x] Identify SDK AMP architecture and reference memory profile.
- [x] Select Waybeam instead of Majestic.
- [ ] Verify SDK revision, licensing and authorized CI access.
- [ ] Audit HiMix100 toolchain and Linux MAPI ELF ABI.
- [x] Reproduce vendor Linux kernel build (CI 47354160491).
- [ ] Verify module ABI and runtime.
- [ ] Verify board DDR, flash layout, sensor and boot parameters against dump.
- [x] Add experimental Buildroot defconfig and build minimal musl rootfs (CI 47356792871, SquashFS XZ 916496 bytes, ARM EABI5 soft-float).
- [x] Cache Buildroot downloads and compiler outputs; export reusable SDK (CI 47364855699).
- [x] Integrate vendor kernel into Buildroot in private CI with reused external SDK (CI 47384328693).
- [ ] Persist integrated board configuration; validate DTB, boot layout and module ABI.
- [ ] Resolve OpenIPC GCC patch compatibility (CI currently isolates extra GCC patches).
- [ ] Build LiteOS media image and Linux IPCM/MAPI dependencies.
- [ ] Integrate Waybeam backend, first stream, WFB-NG and MSPOSD.
- [ ] Validate dual VENC, clean DVR, adaptive bitrate and latency.
- [ ] Validate complete images on hardware before release.

Record commits, CI results and limitations after each stage. Green CI is not hardware validation.
