# docker image for alpine virtual switch based sonic docker image

DOCKER_SONIC_ALPINEVS = docker-sonic-alpinevs.gz
$(DOCKER_SONIC_ALPINEVS)_PATH = $(PLATFORM_PATH)/dockers/docker-sonic-alpinevs
$(DOCKER_SONIC_ALPINEVS)_DEPENDS += $(SYNCD_VS) \
                              $(LEMMINGSAI) \
                              $(PKT_HANDLER) \
                              $(PYTHON3_SWSSCOMMON) \
                              $(SONIC_DEVICE_DATA) \
                              $(LIBYANG) \
                              $(LIBYANG3) \
                              $(LIBYANG_CPP) \
                              $(LIBYANG_PY3) \
                              $(SONIC_UTILITIES_DATA) \
                              $(SONIC_HOST_SERVICES_DATA) \
                              $(SYSMGR) \
                              $(SONIC_P4RT) \
                              $(SONIC_TELEMETRY) \
                              $(SONIC_MGMT_FRAMEWORK) \
                              $(SONIC_MGMT_COMMON) 

$(DOCKER_SONIC_ALPINEVS)_PYTHON_WHEELS += $(SONIC_PY_COMMON_PY3) \
                                    $(SONIC_PLATFORM_COMMON_PY3) \
                                    $(SONIC_YANG_MODELS_PY3) \
                                    $(SONIC_YANG_MGMT_PY3) \
                                    $(SONIC_UTILITIES_PY3) \
                                    $(SONIC_HOST_SERVICES_PY3)

ifeq ($(INSTALL_DEBUG_TOOLS), y)
$(DOCKER_SONIC_ALPINEVS)_DEPENDS += $(LIBSWSSCOMMON_DBG) \
                              $(LIBSAIREDIS_DBG) \
                              $(SYNCD_VS_DBG)
endif

$(DOCKER_SONIC_ALPINEVS)_FILES += $(CONFIGDB_LOAD_SCRIPT) \
                            $(ARP_UPDATE_SCRIPT) \
                            $(ARP_UPDATE_VARS_TEMPLATE) \
                            $(BUFFERS_CONFIG_TEMPLATE) \
                            $(QOS_CONFIG_TEMPLATE) \
                            $(SONIC_VERSION) \
                            $(UPDATE_CHASSISDB_CONFIG_SCRIPT) \
                            $(COPP_CONFIG_TEMPLATE)

$(DOCKER_SONIC_ALPINEVS)_LOAD_DOCKERS += $(DOCKER_SWSS_LAYER_TRIXIE)
SONIC_DOCKER_IMAGES += $(DOCKER_SONIC_ALPINEVS)
SONIC_TRIXIE_DOCKERS += $(DOCKER_SONIC_ALPINEVS)

# Set dataplane mode to 'single' or 'dual' for the single/dual docker mode
ALPINEVS_DATAPLANE_MODE ?= single
ifneq ($(filter $(ALPINEVS_DATAPLANE_MODE),single dual),$(ALPINEVS_DATAPLANE_MODE))
$(error Unsupported ALPINEVS_DATAPLANE_MODE '$(ALPINEVS_DATAPLANE_MODE)'. Expected 'single' or 'dual')
endif

export docker_sonic_alpinevs_dataplane_mode := $(ALPINEVS_DATAPLANE_MODE)
$(DOCKER_SONIC_ALPINEVS)_J2_VARS += docker_sonic_alpinevs_dataplane_mode=$(ALPINEVS_DATAPLANE_MODE)

ALPINEVS_DOCKER_STAGING_DIR := $(PLATFORM_PATH)/dockers/docker-sonic-alpinevs/bin
ALPINEVS_CONFIG_SRC := $(PLATFORM_PATH)/platform/services/config/alpinevs-config.sh
ALPINEVS_INIT_SRC := $(PLATFORM_PATH)/dockers/docker-sonic-alpinevs/alpinevs-init.sh
ALPINEVS_ADMIN_USERNAME_FILE := $(ALPINEVS_DOCKER_STAGING_DIR)/sonic-admin.username
ALPINEVS_ADMIN_PASSWORD_HASH := $(ALPINEVS_DOCKER_STAGING_DIR)/sonic-admin.password.hash

LIBSAI_GRPC_DIR := $(PLATFORM_PATH)/dataplane/libsai
LUCIUS_STAGED_BIN := $(ALPINEVS_DOCKER_STAGING_DIR)/lucius
LUCIUS_BAZEL_BIN := $(PLATFORM_PATH)/dataplane/lemming/bazel-bin/dataplane/standalone/lucius/lucius_/lucius

ALPINEVS_DOCKER_STAGE_FILES := \
	$(ALPINEVS_DOCKER_STAGING_DIR)/alpinevs-config.sh \
	$(ALPINEVS_DOCKER_STAGING_DIR)/alpinevs-init.sh \
	$(ALPINEVS_ADMIN_USERNAME_FILE) \
	$(ALPINEVS_ADMIN_PASSWORD_HASH)

ifeq ($(ALPINEVS_DATAPLANE_MODE),single)
ALPINEVS_DOCKER_STAGE_FILES += \
	$(LUCIUS_STAGED_BIN)

.PHONY: $(LUCIUS_STAGED_BIN)
$(LUCIUS_STAGED_BIN): | $(ALPINEVS_DOCKER_STAGING_DIR)
	$(MAKE) -C $(LIBSAI_GRPC_DIR) lucius-bin
	cp $(LUCIUS_BAZEL_BIN) $@
	chmod ug+w $@
endif
 
$(ALPINEVS_DOCKER_STAGING_DIR):
	mkdir -p $@

.PHONY: $(ALPINEVS_ADMIN_USERNAME_FILE) $(ALPINEVS_ADMIN_PASSWORD_HASH)

$(ALPINEVS_ADMIN_USERNAME_FILE): export ALPINEVS_ADMIN_USERNAME := $(DEFAULT_USERNAME)
$(ALPINEVS_ADMIN_USERNAME_FILE): | $(ALPINEVS_DOCKER_STAGING_DIR)
	@umask 077; printf '%s\n' "$$ALPINEVS_ADMIN_USERNAME" > "$@"

$(ALPINEVS_ADMIN_PASSWORD_HASH): export ALPINEVS_ADMIN_PASSWORD := $(DEFAULT_PASSWORD)
$(ALPINEVS_ADMIN_PASSWORD_HASH): | $(ALPINEVS_DOCKER_STAGING_DIR)
	@umask 077; \
	if [ -n "$$ALPINEVS_ADMIN_PASSWORD" ]; then \
		printf '%s' "$$ALPINEVS_ADMIN_PASSWORD" | openssl passwd -6 -stdin > "$@"; \
	else \
		printf '%s\n' '!' > "$@"; \
	fi

$(ALPINEVS_DOCKER_STAGING_DIR)/alpinevs-config.sh: \
		$(ALPINEVS_CONFIG_SRC) | $(ALPINEVS_DOCKER_STAGING_DIR)
	cp -L $< $@

$(ALPINEVS_DOCKER_STAGING_DIR)/alpinevs-init.sh: \
		$(ALPINEVS_INIT_SRC) | $(ALPINEVS_DOCKER_STAGING_DIR)
	cp -L $< $@

$(addprefix $(TARGET_PATH)/,$(DOCKER_SONIC_ALPINEVS)): $(ALPINEVS_DOCKER_STAGE_FILES)
