#!/usr/bin/env bash
set -euo pipefail
sdk=$1
vendor=$2
prefix=$3
out=$4
libs=$5
ndk="$sdk/middleware/ndk"
mpp="$vendor/amp/a7_linux/mpp"
transport="$vendor/amp/a7_linux/hisyslink"
test -s "$sdk/osdrv/platform/liteos/config.mk"
for spec in 'vcap/mapi_vcap_client.c g_pthRawDump 2' 'vproc/mapi_vproc_client.c pthreadDumpYUV 5' 'venc/mapi_venc_client.c tProcVDataThread 2' 'aenc/mapi_aenc_client.c tProcADataThread 1' 'msg/msg_client.c g_mediaReceivePid 1'; do
    read -r file field count <<< "$spec"
    src="$ndk/code/mediaclient/$file"
    old=$(grep -Fc "$field = -1;" "$src" || true)
    fixed=$(grep -Fc "$field = (pthread_t)-1;" "$src" || true)
    if [[ "$old" == "$count" && "$fixed" == 0 ]]; then
        sed -i "s/$field = -1;/$field = (pthread_t)-1;/g" "$src"
    else
        test "$old" = 0 && test "$fixed" = "$count"
    fi
done
mkdir -p "$out/lib" "$out/include"
make -C "$ndk/code/mediaclient" -j1 HIARCH=hi3559v200 MAPI_CPU_TYPE=dual OSTYPE=linux CFG_OS_TYPE=linux_liteos SDK_ROOT="$sdk" CROSS="$prefix" CROSS_COMPILE="$prefix" CC="$prefix"gcc AR="$prefix"ar MPP_HEADER_LINUX="$mpp/include" MPP_HEADER_LITEOS="$vendor/amp/a7_liteos/mpp/include" IPCMSG_HEADER_LINUX="$transport/ipcmsg/include" DATAFIFO_HEADER_LINUX="$transport/datafifo/include" REL_LIB="$out/lib" REL_INC="$out/include"
mapfile -t archives < <(find "$out/lib" -name '*.a' -type f | sort)
test "${#archives[@]}" -gt 0
printf 'int main(void) { return 0; }\n' > "$out/probe.c"
"$prefix"gcc "$out/probe.c" -Wl,--start-group -Wl,--whole-archive "${archives[@]}" -Wl,--no-whole-archive "$libs/libipcmsg_a7_linux.a" "$libs/libdatafifo_a7_linux.a" "$libs/libmpi.a" "$libs/libsecurec.a" -Wl,--end-group -pthread -lrt -ldl -lm -o "$out/probe"
"$prefix"readelf -h -A -l -d "$out/probe" > "$out/elf.txt"

# Audit every staged transport archive and the final Linux executable.
for lib in libipcmsg_a7_linux.a libdatafifo_a7_linux.a libmpi.a libsecurec.a; do
    "$prefix"readelf -h -A "$libs/$lib" > "$out/$lib.elf.txt"
    awk '/Machine:/ { seen++; if ($NF != "ARM") bad=1 } END { exit (!seen || bad) }' "$out/$lib.elf.txt"
    if grep -q 'Tag_ABI_VFP_args: VFP registers' "$out/$lib.elf.txt"; then
        echo "Unexpected hard-float calling convention: $lib" >&2
        exit 1
    fi
done
grep -Eq 'Machine:[[:space:]]+ARM' "$out/elf.txt"
grep -Eq 'Requesting program interpreter: /lib/ld-musl-arm[^]]*' "$out/elf.txt"
if grep -q 'Tag_ABI_VFP_args: VFP registers' "$out/elf.txt"; then
    echo "Unexpected hard-float MAPI executable" >&2
    exit 1
fi
cat "$out/elf.txt"

# Explicit runtime smoke test, never executed on the build host.
cat > "$out/mapi-smoke.c" <<'EOF'
#include <stdio.h>
#include <unistd.h>
extern int HI_MAPI_Sys_Init(void);
extern int HI_MAPI_Sys_Deinit(void);
int main(void)
{
    int rc;
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(15);
    puts("MAPI Sys_Init");
    rc = HI_MAPI_Sys_Init();
    printf("Sys_Init: 0x%08x\n", (unsigned)rc);
    if (rc != 0) return 1;
    rc = HI_MAPI_Sys_Deinit();
    printf("Sys_Deinit: 0x%08x\n", (unsigned)rc);
    alarm(0);
    return rc != 0;
}
EOF
"$prefix"gcc "$out/mapi-smoke.c" -Wl,--start-group "${archives[@]}" "$libs/libipcmsg_a7_linux.a" "$libs/libdatafifo_a7_linux.a" "$libs/libmpi.a" "$libs/libsecurec.a" -Wl,--end-group -pthread -lrt -ldl -lm -o "$out/mapi-smoke"
"$prefix"readelf -h -A -l -d "$out/mapi-smoke" > "$out/mapi-smoke.elf.txt"
