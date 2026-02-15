#!/bin/bash

# APK 重命名脚本
# 从 pubspec.yaml 读取版本号，重命名 APK 文件

# 获取脚本所在目录（项目根目录）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APK_DIR="$SCRIPT_DIR/build/app/outputs/flutter-apk"
APK_FILE="$APK_DIR/app-release.apk"

# 检查 APK 文件是否存在
if [ ! -f "$APK_FILE" ]; then
    echo "✗ 未找到 APK 文件: $APK_FILE"
    exit 1
fi

# 从 pubspec.yaml 读取版本号（格式：version: 1.1.1+2，我们只需要 1.1.1）
VERSION=$(grep "^version:" "$SCRIPT_DIR/pubspec.yaml" | sed -E 's/version:[[:space:]]*([0-9]+\.[0-9]+\.[0-9]+).*/\1/')

if [ -z "$VERSION" ]; then
    echo "✗ 无法从 pubspec.yaml 读取版本号"
    exit 1
fi

# 项目名称
APP_NAME="Boy-Tv-Client"

# 生成新文件名
NEW_FILE_NAME="${APP_NAME}_v${VERSION}.apk"
NEW_APK_FILE="$APK_DIR/$NEW_FILE_NAME"

# 如果目标文件已存在，先删除
if [ -f "$NEW_APK_FILE" ]; then
    rm "$NEW_APK_FILE"
    echo "已删除旧文件: $NEW_FILE_NAME"
fi

# 重命名文件
mv "$APK_FILE" "$NEW_APK_FILE"

if [ $? -eq 0 ]; then
    echo "✓ APK 已重命名为: $NEW_FILE_NAME"
    echo "  文件路径: $NEW_APK_FILE"
else
    echo "✗ APK 重命名失败"
    exit 1
fi

