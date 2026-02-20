#!/bin/bash

# Flutter 命令包装脚本
# 自动使用项目配置的源执行 Flutter 命令
# 使用方法: ./flutter_wrapper.sh <flutter命令>
# 例如: ./flutter_wrapper.sh pub get
#      ./flutter_wrapper.sh run

# 获取脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 检查是否有 .flutter_source 配置文件
if [ -f "$SCRIPT_DIR/.flutter_source" ]; then
    SOURCE_TYPE=$(cat "$SCRIPT_DIR/.flutter_source" | tr -d '\n' | tr '[:upper:]' '[:lower:]')
else
    # 默认使用官方源
    SOURCE_TYPE="official"
fi

# 根据配置设置环境变量
case $SOURCE_TYPE in
  official|pub)
    export PUB_HOSTED_URL=https://pub.dev
    export FLUTTER_STORAGE_BASE_URL=https://storage.googleapis.com
    ;;
  tsinghua|tuna)
    export PUB_HOSTED_URL=https://mirrors.tuna.tsinghua.edu.cn/dart-pub
    export FLUTTER_STORAGE_BASE_URL=https://mirrors.tuna.tsinghua.edu.cn/flutter
    ;;
  aliyun)
    export PUB_HOSTED_URL=https://pub.flutter-io.cn
    export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
    ;;
  *)
    echo "警告: 未知的源类型 '$SOURCE_TYPE'，使用默认官方源"
    export PUB_HOSTED_URL=https://pub.dev
    export FLUTTER_STORAGE_BASE_URL=https://storage.googleapis.com
    ;;
esac

# 执行 Flutter 命令
echo "使用源: $SOURCE_TYPE"
flutter "$@"

