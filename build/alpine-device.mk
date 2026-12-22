# Platform device services for Alpine
ALPINE_DEVICE = alpine-device_1.0_$(CONFIGURED_ARCH).deb
$(ALPINE_DEVICE)_SRC_PATH = $(PLATFORM_PATH)/platform/device

# Define the build rule
$(ALPINE_DEVICE):
	$(DEB_BUILDER) -v $(ALPINE_DEVICE) -s $($(ALPINE_DEVICE)_SRC_PATH)

# Register the deb so the build system treats it like a real package
SONIC_DPKG_DEBS += $(ALPINE_DEVICE)

