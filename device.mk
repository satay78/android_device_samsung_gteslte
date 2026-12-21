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

LOCAL_PATH := device/samsung/gteslte

# Soong
PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

$(call inherit-product, $(SRC_TARGET_DIR)/product/languages_full.mk)

# Audio
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths_0.xml \
    $(LOCAL_PATH)/configs/audio/audio_effects.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects.xml

# RIL: strdup8to16 for the stock libsec-ril.so (removed from libcutils after Android 10)
PRODUCT_PACKAGES += \
    libcutils_shim \
    libsecril_shim

# GPS
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/gps/gps_t377w.xml:$(TARGET_COPY_OUT_VENDOR)/etc/gps_t377w.xml \
    $(LOCAL_PATH)/configs/gps/gps_t377w.conf:$(TARGET_COPY_OUT_VENDOR)/etc/gps_t377w.conf \
    $(LOCAL_PATH)/configs/gps/gps_t377w.conf:$(TARGET_COPY_OUT_SYSTEM)/etc/gps.conf

# Init
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/ramdisk/etc/init.target.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.gteslte.target.rc \
    $(LOCAL_PATH)/configs/init/tabe-debug-switches.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/tabe-debug-switches.rc \
    $(LOCAL_PATH)/configs/init/adb_root_default.rc:$(TARGET_COPY_OUT_SYSTEM)/etc/init/adb_root_default.rc

# Boot animation
TARGET_BOOTANIMATION_PRELOAD := true
TARGET_BOOTANIMATION_TEXTURE_CACHE := true
TARGET_SCREEN_HEIGHT := 1280
TARGET_SCREEN_WIDTH := 800

# Bluetooth
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/bluetooth/bt_vendor.conf:system/etc/bluetooth/bt_vendor.conf

PRODUCT_PACKAGES += \
    libbt-vendor-stock

# Camera
PRODUCT_PACKAGES += \
    camera.universal3475 \
    Aperture

# Graphics
# Device uses high-density artwork where available
PRODUCT_AAPT_CONFIG := large normal
PRODUCT_AAPT_PREF_CONFIG := xhdpi
# A list of dpis to select prebuilt apk, in precedence order.
PRODUCT_AAPT_PREBUILT_DPI := xhdpi hdpi

# Keylayouts
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/keylayout/gpio_keys.kl:system/usr/keylayout/gpio_keys.kl \
    $(LOCAL_PATH)/keylayout/sec_touchscreen.kl:system/usr/keylayout/sec_touchscreen.kl

# Permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.bluetooth_le.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth_le.xml \
    frameworks/native/data/etc/android.hardware.camera.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.xml \
    frameworks/native/data/etc/android.hardware.camera.flash-autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.flash-autofocus.xml \
    frameworks/native/data/etc/android.hardware.sensor.accelerometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.accelerometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.proximity.xml \
    frameworks/native/data/etc/android.hardware.telephony.gsm.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.telephony.gsm.xml \
    frameworks/native/data/etc/android.software.midi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.midi.xml \
    frameworks/native/data/etc/handheld_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/handheld_core_hardware.xml \
    frameworks/native/data/etc/android.hardware.ethernet.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.ethernet.xml

# Ramdisk
PRODUCT_PACKAGES += \
    init.target.rc

# Radio
PRODUCT_PACKAGES += \
    libprotobuf-cpp-full \
    libsecril-client \
    modemloader \
    libxml2 \
    rild \
    libril \
    libreference-ril \
    libsecril-client-sap \
    android.hardware.radio@1.1 \
    android.hardware.radio.deprecated@1.0

PRODUCT_COPY_FILES += \
    device/samsung/universal3475-common/configs/init/rild.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/rild.legacy.rc

# Overlays
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay

# Vendor security patch level (vendor blobs from G550FYXXU1CRF1)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.lineage.build.vendor_security_patch=2018-04-01

# Wi-fi
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/wifi/cred.conf:system/etc/wifi/cred.conf \
    $(LOCAL_PATH)/configs/wifi/wpa_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/wpa_supplicant_overlay.conf \
    $(LOCAL_PATH)/configs/wifi/p2p_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/p2p_supplicant_overlay.conf \
    $(LOCAL_PATH)/configs/wifi/filter_ie:system/etc/wifi/filter_ie

# Properties
-include $(LOCAL_PATH)/system_prop.mk

# Call the proprietary setup before the common vendor package so this
# device's stock T377W Wi-Fi files win duplicate destinations.
$(call inherit-product, vendor/samsung/gteslte/gteslte-vendor.mk)

# Inherit from universal3475-common
$(call inherit-product, device/samsung/universal3475-common/device-common.mk)

# Inherit from universal3475-common (Android Go configs)
$(call inherit-product, device/samsung/universal3475-common/device-common_go.mk)
# Keep legacy android_usb and adbd enabled on every split partition.
PRODUCT_SYSTEM_PROPERTIES += persist.sys.usb.config=mtp,adb
PRODUCT_PRODUCT_PROPERTIES += persist.sys.usb.config=mtp,adb
PRODUCT_VENDOR_PROPERTIES += persist.sys.usb.config=mtp,adb
PRODUCT_SYSTEM_EXT_PROPERTIES += persist.sys.usb.config=mtp,adb
PRODUCT_ODM_PROPERTIES += persist.sys.usb.config=mtp,adb
PRODUCT_ODM_DLKM_PROPERTIES += persist.sys.usb.config=mtp,adb
PRODUCT_VENDOR_DLKM_PROPERTIES += persist.sys.usb.config=mtp,adb
# ART JIT needs memfd_create, which the 3.10 kernel lacks.
PRODUCT_VENDOR_PROPERTIES += \
    dalvik.vm.usejit=false \
    dalvik.vm.usejitprofiles=false
