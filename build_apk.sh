#!/bin/bash

# Flutter APK 构建并自动重命名脚本

# 临时设置 JAVA_HOME 为 Android Studio 自带的 Java 21（满足 Gradle 要求的 Java 17+）
export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
export PATH="$JAVA_HOME/bin:$PATH"

# 解决部分镜像不支持 pub 安全公告接口导致的 404（_fetchAdvisories）
# 优先使用 flutter 官方的中国镜像；如果你网络可直连，也可以改成 https://pub.dev
export PUB_HOSTED_URL="https://pub.flutter-io.cn"

echo "使用 Java 版本:"
java -version

echo "拉取依赖..."
flutter pub get || exit 1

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

