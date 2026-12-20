#
# Copyright (C) 2018 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# Inherit from universal3475-common
include device/samsung/universal3475-common/BoardConfigCommon.mk
# Match v6.27 kernel compiler on gteslte; the 4.8 arm-eabi prebuilt is present locally.
KERNEL_TOOLCHAIN := $(shell pwd)/prebuilts/gcc/linux-x86/arm/arm-eabi-4.8/bin
KERNEL_TOOLCHAIN_PREFIX := arm-eabi-
# gteslte kernel uses the 32-bit binder protocol (CONFIG_ANDROID_BINDER_IPC_32BIT=y).
TARGET_USES_64_BIT_BINDER := false

LOCAL_PATH := device/samsung/gteslte

BOARD_SEPOLICY_DIRS += $(LOCAL_PATH)/sepolicy

TARGET_OTA_ASSERT_DEVICE := gteslte,gtesltetmo,gtesltebmc

# Bluetooth
BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := $(LOCAL_PATH)/bluetooth

# The stock T377W HAL is supplied by vendor/samsung/gteslte.

# Include path
TARGET_SPECIFIC_HEADER_PATH += $(LOCAL_PATH)/include

# Display
TARGET_SCREEN_DENSITY := 213

# Network Routing
TARGET_NEEDS_NETD_DIRECT_CONNECT_RULE := true

# RIL
BOARD_MODEM_TYPE := tss310
BOARD_PROVIDES_LIBRIL := true
BOARD_NEEDS_ROAMING_PROTOCOL_FIELD := true

# Init
TARGET_INIT_VENDOR_LIB := libinit_gteslte

# Partitions
BOARD_HAS_NO_MISC_PARTITION:= false
TARGET_USERIMAGES_USE_EXT4 := true
#TARGET_USERIMAGES_USE_F2FS := true
BOARD_BOOTIMAGE_PARTITION_SIZE := 13631488
BOARD_CACHEIMAGE_PARTITION_SIZE := 202211328
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 15728640
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2147483648
BOARD_USERDATAIMAGE_PARTITION_SIZE := 4831838208
BOARD_FLASH_BLOCK_SIZE := 4096

# Kernel
TARGET_KERNEL_CONFIG := lineage-gteslte_defconfig

# LineageOS 17.1 builds the kernel's host tools with prebuilt clang and links them with
# lld through HOSTCFLAGS="-fuse-ld=lld" (vendor/lineage/config/BoardConfigKernel.mk).
# The crDroid 6 override HOSTCFLAGS= CPATH= (for its prebuilt gcc glibc 2.17 sysroot)
# empties that flag, so clang looks for the host ld, which the build forbids.

# Recovery
# Ship recovery.img whole instead of a recovery-from-boot patch: imgdiff -b cannot build the
# boot-to-recovery patch for this LineageOS 17.1 build ("Failed to set bonus data").
BOARD_USES_FULL_RECOVERY_IMAGE := true

# Shim
TARGET_LD_SHIM_LIBS += \
    /system/lib/libcamera_client.so|/vendor/lib/libcamera_client_shim.so \
    /system/lib/libstagefright.so|/system/lib/libstagefright_shim.so \
    /system/lib/libexynoscameraexternal.so|/vendor/lib/libcamera_client_shim.so \
    /system/lib/libexynoscameraexternal.so|/vendor/lib/libexynoscamera_shim.so

# Legacy BLOB Support
TARGET_PROCESS_SDK_VERSION_OVERRIDE += \
    /system/vendor/bin/hw/rild=27
