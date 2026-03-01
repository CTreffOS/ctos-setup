################################################################################
#
# ctos_setup
#
################################################################################

CTOS_SETUP_VERSION = 1.0
CTOS_SETUP_SITE = $(BR2_EXTERNAL_TEST_PATH)/package/ctos_setup/src
CTOS_SETUP_SITE_METHOD = local

define CTOS_SETUP_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/etc/init.d/ $(@D)/S90setup
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/bin/ $(@D)/setup.sh
endef

$(eval $(generic-package))
