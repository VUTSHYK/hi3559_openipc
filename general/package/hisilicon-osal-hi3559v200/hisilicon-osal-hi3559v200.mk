HISILICON_OSAL_HI3559V200_VERSION = 1.0.1.3
HISILICON_OSAL_HI3559V200_SITE = $(HI3559_SDK_ROOT)/amp/a7_linux
HISILICON_OSAL_HI3559V200_SITE_METHOD = local
HISILICON_OSAL_HI3559V200_LICENSE = Proprietary
HISILICON_OSAL_HI3559V200_REDISTRIBUTE = NO
HISILICON_OSAL_HI3559V200_DEPENDENCIES = linux

define HISILICON_OSAL_HI3559V200_BUILD_CMDS
	rm -f $(@D)/osal/linux/kernel/hi_osal.ko
	cd $(@D)/osal/linux/kernel && $(TARGET_MAKE_ENV) $(MAKE) -C $(LINUX_DIR) M=$(@D)/osal/linux/kernel ARCH=arm CROSS_COMPILE="$(TARGET_CROSS)" PARAM_FILE=vendor-config HICHIP=0x3516C500 PWD=$(@D)/osal/linux/kernel MPP_CFLAGS="-DHI_RELEASE -DUSER_BIT_32 -DKERNEL_BIT_32 -Wno-error=implicit-function-declaration" modules
	test -s $(@D)/osal/linux/kernel/hi_osal.ko
endef

define HISILICON_OSAL_HI3559V200_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/osal/linux/kernel/hi_osal.ko $(TARGET_DIR)/lib/modules/$(LINUX_VERSION_PROBED)/extra/hi_osal.ko
endef

$(eval $(generic-package))
