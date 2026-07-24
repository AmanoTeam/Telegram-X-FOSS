#!/bin/bash
set -e

# == Setup SDK & NDK ==
if [[ "$1" == "--skip-sdk-setup" ]]; then
  # shellcheck source=set-env.sh
  source "$(pwd)/scripts/set-env.sh"
else
  # shellcheck source=setup-sdk.sh
  source "$(pwd)/scripts/setup-sdk.sh"
fi

if [[ -f local.properties ]]; then
  echo -e "${STYLE_INFO}local.properties already exists.${STYLE_END}"
fi

# == Setup thirdparty libraries ==

# Patch ffmpeg: detect the libc aligned allocators despite --malloc-prefix, which FFmpeg master requires for asm
patch-ffmpeg-impl.sh

# Patch td submodule: add TD_BUILD_JAVA / TD_JSON_JAVA options and Java JNI example build
patch-td-impl.sh

# Patch webrtc: use SSL_CIPHER_get_name, as LibreSSL lacks SSL_CIPHER_standard_name
patch-webrtc-impl.sh

# Prebuild td: generate Java TDLib API sources (host build via TD_BUILD_JAVA)
build-td-impl.sh

# Patch missing standard-library includes required by gcc (stricter than clang)
patch-gcc-includes-impl.sh

# == Copy local.properties ===

if [[ ! -f local.properties ]]; then
  cat > local.properties <<EOF
sdk.dir=$ANDROID_SDK_ROOT
org.gradle.workers.max=$CPU_COUNT
EOF
fi

echo -e "${STYLE_INFO}Configure finished!${STYLE_END}"

