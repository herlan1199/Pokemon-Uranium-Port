LOCAL_PATH := $(call my-dir)/ruby
LOCAL_BUILD_PATH := $(call my-dir)/build-$(TARGET_ARCH_ABI)

include $(CLEAR_VARS)

LOCAL_MODULE := ruby

# Ruby 1.8.7 (generado por build-ruby18.sh)
RUBY_INC := $(LOCAL_BUILD_PATH)/include/ruby18

LOCAL_C_INCLUDES := $(RUBY_INC)
LOCAL_EXPORT_C_INCLUDES := $(RUBY_INC)

LOCAL_SRC_FILES := $(LOCAL_BUILD_PATH)/lib/libruby.so

include $(PREBUILT_SHARED_LIBRARY)
