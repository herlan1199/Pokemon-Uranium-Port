LOCAL_PATH := $(call my-dir)/ruby
LOCAL_BUILD_PATH := $(call my-dir)/build-$(TARGET_ARCH_ABI)

# Parameterized prebuilt Ruby module. Both runtimes are packaged side by side.
MKXPZ_RUBY_MODULE ?= ruby
MKXPZ_RUBY_LIBRARY ?= $(LOCAL_BUILD_PATH)/lib/libruby.so
MKXPZ_RUBY_INCLUDE ?= $(LOCAL_BUILD_PATH)/include/ruby-3.1.0

include $(CLEAR_VARS)
LOCAL_MODULE := $(MKXPZ_RUBY_MODULE)

RUBY_INC := $(MKXPZ_RUBY_INCLUDE)
ifeq ($(MKXPZ_RUBY_MODULE),ruby)
RUBY_ARCH_INC := $(firstword $(wildcard $(RUBY_INC)/*-android*))
else
RUBY_ARCH_INC :=
endif

LOCAL_C_INCLUDES := $(RUBY_INC) $(RUBY_ARCH_INC)
LOCAL_EXPORT_C_INCLUDES := $(RUBY_INC) $(RUBY_ARCH_INC)
LOCAL_SRC_FILES := $(MKXPZ_RUBY_LIBRARY)
include $(PREBUILT_SHARED_LIBRARY)
