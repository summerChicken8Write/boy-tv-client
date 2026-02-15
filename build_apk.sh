#!/bin/bash

# Flutter APK 构建并自动重命名脚本

echo "开始构建 APK..."
flutter build apk --release

if [ $? -eq 0 ]; then
    echo ""
    echo "构建完成，开始重命名 APK..."
    ./rename_apk.sh
else
    echo "✗ 构建失败"
    exit 1
fi

