#!/bin/bash

# Flutter 源切换脚本
# 使用方法：
#   source setup_flutter_source.sh          # 使用官方源
#   source setup_flutter_source.sh tsinghua # 使用清华镜像源
#   source setup_flutter_source.sh aliyun  # 使用阿里云镜像源

SOURCE_TYPE=${1:-official}

case $SOURCE_TYPE in
  official|pub)
    echo "切换到官方源..."
    export PUB_HOSTED_URL=https://pub.dev
    export FLUTTER_STORAGE_BASE_URL=https://storage.googleapis.com
    ;;
  tsinghua|tuna)
    echo "切换到清华镜像源..."
    export PUB_HOSTED_URL=https://mirrors.tuna.tsinghua.edu.cn/dart-pub
    export FLUTTER_STORAGE_BASE_URL=https://mirrors.tuna.tsinghua.edu.cn/flutter
    ;;
  aliyun)
    echo "切换到阿里云镜像源..."
    export PUB_HOSTED_URL=https://pub.flutter-io.cn
    export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
    ;;
  *)
    echo "未知的源类型: $SOURCE_TYPE"
    echo "支持的类型: official (默认), tsinghua, aliyun"
    return 1 2>/dev/null || exit 1
    ;;
esac

echo "当前配置:"
echo "  PUB_HOSTED_URL=$PUB_HOSTED_URL"
echo "  FLUTTER_STORAGE_BASE_URL=$FLUTTER_STORAGE_BASE_URL"
echo ""
echo "提示: 使用 'source setup_flutter_source.sh <源类型>' 来切换源"
echo "      这些环境变量只在当前终端会话中有效"

