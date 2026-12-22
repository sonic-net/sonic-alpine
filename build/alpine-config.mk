# Platform config services for Alpine
ALPINE_CONFIG = alpine-config_1.0_$(CONFIGURED_ARCH).deb
$(ALPINE_CONFIG)_SRC_PATH = $(PLATFORM_PATH)/platform/services/config

# Define the build rule
$(ALPINE_CONFIG):
	$(DEB_BUILDER) -v $(ALPINE_CONFIG) -s $($(ALPINE_CONFIG)_SRC_PATH)

# Register the deb so the build system treats it like a real package
SONIC_DPKG_DEBS += $(ALPINE_CONFIG)

