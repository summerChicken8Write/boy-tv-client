# Flutter 源切换脚本使用说明

本项目提供了几个脚本来方便切换 Flutter 的镜像源，**只影响当前项目**，不会影响其他项目。

## 快速开始

### 方法 1: 使用 switch_source.sh（推荐）

快速切换源并保存配置：

```bash
# 切换到官方源
./switch_source.sh official

# 切换到清华镜像源
./switch_source.sh tsinghua

# 切换到阿里云镜像源
./switch_source.sh aliyun
```

切换后，使用 `flutter_wrapper.sh` 来执行 Flutter 命令：

```bash
# 获取依赖
./flutter_wrapper.sh pub get

# 运行应用
./flutter_wrapper.sh run

# 构建应用
./flutter_wrapper.sh build
```

### 方法 2: 使用 setup_flutter_source.sh

在当前终端会话中设置环境变量：

```bash
# 使用官方源
source setup_flutter_source.sh

# 使用清华镜像源
source setup_flutter_source.sh tsinghua

# 使用阿里云镜像源
source setup_flutter_source.sh aliyun
```

设置后，直接使用 `flutter` 命令即可：

```bash
flutter pub get
flutter run
```

**注意**: 这种方式只在当前终端会话中有效，关闭终端后需要重新设置。

## 脚本说明

### 1. `switch_source.sh`
- **功能**: 快速切换源并保存到 `.flutter_source` 文件
- **用法**: `./switch_source.sh <源类型>`
- **特点**: 配置会保存，下次使用 `flutter_wrapper.sh` 时会自动使用

### 2. `flutter_wrapper.sh`
- **功能**: 自动读取 `.flutter_source` 配置并使用对应源执行 Flutter 命令
- **用法**: `./flutter_wrapper.sh <flutter命令>`
- **特点**: 自动应用项目配置的源

### 3. `setup_flutter_source.sh`
- **功能**: 在当前终端会话中设置环境变量
- **用法**: `source setup_flutter_source.sh [源类型]`
- **特点**: 只影响当前终端会话

## 支持的源

- **official** / **pub**: 官方源 (pub.dev)
- **tsinghua** / **tuna**: 清华镜像源
- **aliyun**: 阿里云镜像源

## 使用示例

### 场景 1: 首次设置并使用

```bash
# 1. 切换到清华镜像源（如果网络较慢）
./switch_source.sh tsinghua

# 2. 获取依赖
./flutter_wrapper.sh pub get

# 3. 运行应用
./flutter_wrapper.sh run
```

### 场景 2: 临时使用官方源

```bash
# 在当前终端中设置
source setup_flutter_source.sh official

# 直接使用 flutter 命令
flutter pub get
```

### 场景 3: 查看当前配置

```bash
./switch_source.sh
# 会显示当前配置的源类型
```

## 注意事项

1. `.flutter_source` 文件已添加到 `.gitignore`，不会提交到版本控制
2. 每个项目可以独立配置不同的源
3. 如果 `.flutter_source` 不存在，`flutter_wrapper.sh` 默认使用官方源
4. `setup_flutter_source.sh` 使用 `source` 命令执行，不是直接执行

## 故障排除

如果遇到网络问题：

1. 尝试切换不同的源：
   ```bash
   ./switch_source.sh tsinghua  # 或 aliyun
   ./flutter_wrapper.sh pub get
   ```

2. 检查网络连接：
   ```bash
   ping pub.dev
   ping mirrors.tuna.tsinghua.edu.cn
   ```

3. 清理缓存后重试：
   ```bash
   ./flutter_wrapper.sh clean
   ./flutter_wrapper.sh pub get
   ```

