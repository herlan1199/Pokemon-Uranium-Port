L_PATH := $(call my-dir)

# Include dependecies
include $(L_PATH)/SDL2/Android.mk 
include $(L_PATH)/SDL2_image/Android.mk
include $(L_PATH)/SDL2_ttf/Android.mk
include $(L_PATH)/SDL2_sound.mk
include $(L_PATH)/libogg.mk
include $(L_PATH)/libvorbis.mk
include $(L_PATH)/libtheora.mk
include $(L_PATH)/openal.mk
include $(L_PATH)/pixman.mk
include $(L_PATH)/physfs.mk
include $(L_PATH)/uchardet.mk
include $(L_PATH)/libiconv.mk
include $(L_PATH)/openssl.mk
# Ruby 3.1 runtime + default mkxp-z engine.
MKXPZ_RUBY_MODULE := ruby
MKXPZ_RUBY_LIBRARY := $(L_PATH)/build-$(TARGET_ARCH_ABI)/lib/libruby.so
MKXPZ_RUBY_INCLUDE := $(L_PATH)/build-$(TARGET_ARCH_ABI)/include/ruby-3.1.0
include $(L_PATH)/ruby.mk
MKXPZ_ENGINE_MODULE := mkxp-z
MKXPZ_ENGINE_RUBY := ruby
MKXPZ_ENGINE_LEGACY := 0
include $(L_PATH)/mkxp-z.mk

# Independent Ruby 1.8.7 runtime + a separately linked copy of mkxp-z.
# This is a different ELF dependency graph, not a replacement for Ruby 3.1.
MKXPZ_RUBY_MODULE := ruby18
MKXPZ_RUBY_LIBRARY := $(L_PATH)/build-$(TARGET_ARCH_ABI)/lib/libruby18.so
MKXPZ_RUBY_INCLUDE := $(L_PATH)/build-$(TARGET_ARCH_ABI)/include/ruby18
include $(L_PATH)/ruby.mk
MKXPZ_ENGINE_MODULE := mkxp-z-ruby18
MKXPZ_ENGINE_RUBY := ruby18
MKXPZ_ENGINE_LEGACY := 1
include $(L_PATH)/mkxp-z.mk
