include $(PLATFORM_PATH)/build/syncd-vs.mk
include $(PLATFORM_PATH)/build/sonic-version.mk
include $(PLATFORM_PATH)/build/docker-syncd-vs.mk
include $(PLATFORM_PATH)/build/docker-sonic-alpinevs.mk
include $(PLATFORM_PATH)/build/lemmingsai.mk
include $(PLATFORM_PATH)/build/pkt-handler.mk
include $(PLATFORM_PATH)/build/alpine-init.mk
include $(PLATFORM_PATH)/build/alpine-device.mk
include $(PLATFORM_PATH)/build/alpine-config.mk
include $(PLATFORM_PATH)/build/one-image.mk
include $(PLATFORM_PATH)/build/onie.mk
include $(PLATFORM_PATH)/build/kvm-image.mk
include $(PLATFORM_PATH)/build/raw-image.mk

# Define the group of Alpine Platform Packages
ALPINE_PACKAGES = $(ALPINE_INIT) $(ALPINE_DEVICE) $(ALPINE_CONFIG)

# Force the Images to depend on these packages
$(SONIC_ONE_IMAGE)_DEPENDS += $(ALPINE_PACKAGES)
$(SONIC_KVM_IMAGE)_DEPENDS += $(ALPINE_PACKAGES)
$(SONIC_RAW_IMAGE)_DEPENDS += $(ALPINE_PACKAGES)

# Inject lemming sai into syncd
$(SYNCD)_DEPENDS += $(LEMMINGSAI)
$(SYNCD)_UNINSTALLS += $(LEMMINGSAI)

# Ensure dependencies are built/available before your packages
$(ALPINE_INIT)_DEPENDS += $(SONIC_UTILITIES)
$(ALPINE_CONFIG)_DEPENDS += $(SONIC_UTILITIES)

SONIC_ALL += $(SONIC_ONE_IMAGE) $(SONIC_KVM_IMAGE) $(SYNCD_VS) $(SONIC_RAW_IMAGE) $(DOCKER_SONIC_ALPINEVS)
