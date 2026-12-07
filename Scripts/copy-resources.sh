#!/bin/sh
set -eu
# 厂商使用主 bundle 查找图片，只从 SPM 构建产物复制，避免依赖源码位置。
source_root="${BUILT_PRODUCTS_DIR:?}/FLSAnalyticsSDK_FLSAnalyticsSDK.bundle"
destination="${TARGET_BUILD_DIR:?}/${UNLOCALIZED_RESOURCES_FOLDER_PATH:?}"
for name in RangersAppLog.bundle RangersAppLogDevTools.bundle; do
    test -d "$source_root/$name" || { echo "缺少 SPM 资源：$source_root/$name" >&2; exit 1; }
    mkdir -p "$destination/$name"
    /usr/bin/rsync -a --delete "$source_root/$name/" "$destination/$name/"
done
