#!/bin/bash

# 快速切换源脚本
# 使用方法: ./switch_source.sh <源类型>
# 例如: ./switch_source.sh official
#      ./switch_source.sh tsinghua
#      ./switch_source.sh aliyun

if [ $# -eq 0 ]; then
    echo "用法: $0 <源类型>"
    echo ""
    echo "支持的源类型:"
    echo "  official  - 官方源 (pub.dev)"
    echo "  tsinghua  - 清华镜像源"
    echo "  aliyun    - 阿里云镜像源"
    echo ""
    echo "当前配置:"
    if [ -f .flutter_source ]; then
        echo "  $(cat .flutter_source)"
    else
        echo "  未设置 (默认使用系统配置)"
    fi
    exit 1
fi

SOURCE_TYPE=$(echo "$1" | tr '[:upper:]' '[:lower:]')

case $SOURCE_TYPE in
  official|pub)
    echo "official" > .flutter_source
    echo "✓ 已切换到官方源"
    ;;
  tsinghua|tuna)
    echo "tsinghua" > .flutter_source
    echo "✓ 已切换到清华镜像源"
    ;;
  aliyun)
    echo "aliyun" > .flutter_source
    echo "✓ 已切换到阿里云镜像源"
    ;;
  *)
    echo "错误: 未知的源类型 '$1'"
    echo "支持的类型: official, tsinghua, aliyun"
    exit 1
    ;;
esac

echo ""
echo "提示: 使用 './flutter_wrapper.sh <命令>' 来执行 Flutter 命令"
echo "      或者 'source setup_flutter_source.sh' 来在当前终端中设置环境变量"

