# mkxp-z Android - ndk-build (solo arm64-v8a, Android 7.0+)
APP_ABI      := arm64-v8a
APP_PLATFORM := android-24

# Release optimizations (was "debug" before, which disabled all optimizations)
APP_OPTIM := release

# Static libc++: every .so we ship is built by us, so all of them are
# 16 KB aligned. (The prebuilt libc++_shared.so of NDK r25 is not.)
APP_STL      := c++_static
APP_CPPFLAGS := -std=c++14 -frtti -fexceptions
APP_CFLAGS   := -O2 -fno-strict-aliasing -ffunction-sections -fdata-sections

# 16 KB page size support (Android 15+ devices with 16 KB pages).
# NDK r25 does not do this by default, so force 16 KB ELF segment alignment.
APP_LDFLAGS := -Wl,-z,max-page-size=16384 -Wl,--gc-sections
