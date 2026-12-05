HISILICON_TRANSPORT_HI3559V200_VERSION = 1.0.1.3
HISILICON_TRANSPORT_HI3559V200_SITE = $(HI3559_SDK_ROOT)/amp/a7_linux
HISILICON_TRANSPORT_HI3559V200_SITE_METHOD = local
HISILICON_TRANSPORT_HI3559V200_LICENSE = Proprietary SDK
HISILICON_TRANSPORT_HI3559V200_REDISTRIBUTE = NO
HISILICON_TRANSPORT_HI3559V200_INSTALL_TARGET = NO
HISILICON_TRANSPORT_HI3559V200_INSTALL_STAGING = YES

define HISILICON_TRANSPORT_HI3559V200_INSTALL_STAGING_CMDS
	mkdir -p $(STAGING_DIR)/usr/lib/hi3559v200 $(STAGING_DIR)/usr/include/hi3559v200/transport
	for lib in hisyslink/ipcmsg/out/a7_linux/libipcmsg_a7_linux.a hisyslink/datafifo/out/a7_linux/libdatafifo_a7_linux.a mpp/lib/libmpi.a mpp/lib/libsecurec.a; do \
		test -s "$(@D)/$$lib" || exit 1; \
		$(INSTALL) -m 0644 "$(@D)/$$lib" $(STAGING_DIR)/usr/lib/hi3559v200/ || exit 1; \
	done
	cp -a $(@D)/hisyslink/ipcmsg/include $(STAGING_DIR)/usr/include/hi3559v200/transport/ipcmsg
	cp -a $(@D)/hisyslink/datafifo/include $(STAGING_DIR)/usr/include/hi3559v200/transport/datafifo
	cp -a $(@D)/mpp/include $(STAGING_DIR)/usr/include/hi3559v200/transport/mpp
endef

$(eval $(generic-package))
