#!/bin/bash

# 获取脚本所在目录（项目根目录）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APK_DIR="$SCRIPT_DIR/build/app/outputs/flutter-apk"
APK_FILE="$APK_DIR/app-release.apk"

# 从 pubspec.yaml 读取版本号（格式：version: 1.1.1+2，我们只需要 1.1.1）
VERSION=$(grep "^version:" "$SCRIPT_DIR/pubspec.yaml" | sed -E 's/version:[[:space:]]*([0-9]+\.[0-9]+\.[0-9]+).*/\1/')

if [ -z "$VERSION" ]; then
    echo "✗ 无法从 pubspec.yaml 读取版本号"
    exit 1
fi

# 生成Git tag
TAG="release-v$VERSION"

# 尝试创建tag
if git tag -a "$TAG" -m "Release $VERSION"; then
    echo "✓ Git tag $TAG 创建成功"
else
    echo "✗ Git tag 创建失败"
    exit 1
fi