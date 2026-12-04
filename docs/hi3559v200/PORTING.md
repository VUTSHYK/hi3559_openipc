# Hi3559V200 FPV port

Status: experimental; not boot-tested. Target: hi3559v200_fpv (not registered yet).

Architecture: Linux 4.9.37 vendor AMP kernel and Buildroot rootfs on CPU0; LiteOS media service on CPU1. Waybeam is the primary Linux video service; no Majestic. Use IPCM/MAPI/DATAFIFO for media transport. Preserve clean 1080p DVR on VENC1 and FPV on VENC0 (720p, 90 fps target, subject to testing). MSPOSD telemetry via WFB-NG; ground-side OSD preferred. Adaptive bitrate without FPS switching initially.

Build outputs: uImage, rootfs, separate LiteOS image. Preserve stock bootloader until board layout is verified. Never flash experimental images automatically.

SDK dependencies must be supplied through authorized private build inputs; do not publish vendor archives or binaries without redistribution review. Vendor HiMix100 and uClibc ABI must be audited before linking with OpenIPC musl programs. Prefer source-built compatible MAPI client; otherwise evaluate an isolated vendor-ABI process.

512 MiB reference SDK profile (not verified board capacity): IPCM/parameters/reserved 3 MiB, LiteOS SYS 29 MiB, Linux SYS 96 MiB, LiteOS MMZ 336 MiB, Linux MMZ 48 MiB. VB is a subset of media memory, not 512 MiB.
