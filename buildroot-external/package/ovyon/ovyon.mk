################################################################################
#
# ovyonos
#
################################################################################

OVYON_VERSION = 1.0.0
OVYON_LICENSE = Apache License 2.0
# ovyon_LICENSE_FILES = $(BR2_EXTERNAL_OVYONOS_PATH)/../LICENSE
OVYON_SITE = $(BR2_EXTERNAL_OVYONOS_PATH)/package/OVYON
ovyon_SITE_METHOD = local
OVYON_VERSION_URL = "https://version.ovyon.io/"
ifeq ($(BR2_PACKAGE_OVYON_CHANNEL_STABLE),y)
OVYON_VERSION_CHANNEL = "stable"
else ifeq ($(BR2_PACKAGE_OVYON_CHANNEL_BETA),y)
OVYON_VERSION_CHANNEL = "beta"
else ifeq ($(BR2_PACKAGE_OVYON_CHANNEL_DEV),y)
OVYON_VERSION_CHANNEL = "dev"
endif

OVYON_CONTAINER_IMAGES_ARCH = supervisor dns audio cli multicast observer core

define OVYON_CONFIGURE_CMDS
	# Deploy only landing page for "core" by setting version to "landingpage"
	curl -s $(OVYON_VERSION_URL)$(OVYON_VERSION_CHANNEL)".json" | jq '.core = "landingpage"' > $(@D)/version.json
endef

define OVYON_BUILD_CMDS
	$(Q)mkdir -p $(@D)/images
	$(Q)mkdir -p $(OVYON_DL_DIR)
	$(foreach image,$(OVYON_CONTAINER_IMAGES_ARCH),\
		$(BR2_EXTERNAL_OVYONOS_PATH)/package/OVYON/fetch-container-image.sh \
			$(BR2_PACKAGE_OVYON_ARCH) $(BR2_PACKAGE_OVYON_MACHINE) $(@D)/version.json $(image) "$(OVYON_DL_DIR)" "$(@D)/images"
	)
endef

OVYON_INSTALL_IMAGES = YES

define OVYON_INSTALL_IMAGES_CMDS
	$(BR2_EXTERNAL_OVYONOS_PATH)/package/OVYON/create-data-partition.sh "$(@D)" "$(BINARIES_DIR)" "$(OVYON_VERSION_CHANNEL)" "$(DOCKER_ENGINE_VERSION)"
endef

$(eval $(generic-package))
