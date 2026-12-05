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

## Integrated AMP milestone
- [x] Build modified vendor LiteOS media image via Buildroot generic package alongside Linux 4.9.37 and OpenIPC rootfs (CI 47392062338, artifact 15871638391).
- [ ] Audit inherited media changes; retain fixes and make experimental camera OSD optional.
- [ ] Build IPCM Linux modules against integrated kernel; audit MAPI client musl ABI.
- [ ] Validate AMP memory map, DTB, boot and hardware runtime.

## IPCM Buildroot milestone

- [x] Source-built IPCM package and module installation into SquashFS (private CI run 47494131024).
- [x] IPCM provider export check and Linux 4.9.37 vermagic check.
- [ ] Resolve virt-tty module dependency metadata and verify depmod/load order.
- [ ] Integrate IPCMSG and DATAFIFO source builds with musl.
- [ ] Validate AMP communication on hardware; no boot validation yet.

## MAPI package milestone
- [x] Linux MAPI source compile and whole-archive link probe (vendor CI 47554420844).
- [x] Validate new staging-only Buildroot MAPI package in private integrated CI (47563343430).
- [ ] Replace vendor transport archives with source builds and verify runtime ABI.

- [ ] Validate staging-only vendor transport dependency; SDK hisyslink directories contain headers, archives and samples, not library implementation sources.
