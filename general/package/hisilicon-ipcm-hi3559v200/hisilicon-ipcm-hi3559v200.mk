HISILICON_IPCM_HI3559V200_VERSION = 1.0.1.3
HISILICON_IPCM_HI3559V200_SITE = $(HI3559_SDK_ROOT)/osdrv/components/ipcm
HISILICON_IPCM_HI3559V200_SITE_METHOD = local
HISILICON_IPCM_HI3559V200_LICENSE = Proprietary
HISILICON_IPCM_HI3559V200_REDISTRIBUTE = NO
HISILICON_IPCM_HI3559V200_DEPENDENCIES = linux

define HISILICON_IPCM_HI3559V200_BUILD_CMDS
	bash $(HISILICON_IPCM_HI3559V200_PKGDIR)/build-ipcm.sh "$(@D)" "$(LINUX_DIR)" "$(TARGET_CROSS)" "$(HI3559_SDK_ROOT)"
endef

define HISILICON_IPCM_HI3559V200_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/osdrv/components/ipcm/ipcm/out/node_0/hi_ipcm.ko $(TARGET_DIR)/lib/modules/$(LINUX_VERSION_PROBED)/extra/hi_ipcm.ko
	$(INSTALL) -D -m 0644 $(@D)/osdrv/components/ipcm/ipcm/out/node_0/hi_virt-tty.ko $(TARGET_DIR)/lib/modules/$(LINUX_VERSION_PROBED)/extra/hi_virt-tty.ko
	$(INSTALL) -D -m 0755 $(@D)/osdrv/components/ipcm/ipcm/out/node_0/sharefs $(TARGET_DIR)/usr/bin/sharefs
	$(INSTALL) -D -m 0755 $(@D)/osdrv/components/ipcm/ipcm/out/node_0/virt-tty $(TARGET_DIR)/usr/bin/virt-tty
endef

$(eval $(generic-package))
