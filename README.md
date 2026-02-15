# 动画TV客户端

一个运行在酷开7（Android 8）系统中的Flutter安卓电视应用，用于播放动画片。

## 功能特性

- 📺 动画列表浏览（支持分页）
- 📋 剧集列表查看
- ▶️ 全屏视频播放（基于WebView）
- 🎮 遥控器操作支持
  - 上下左右：导航选择
  - 确定键：选择/播放/暂停
  - 返回键：返回上一页
- 🔄 自动播放下一集

## 系统要求

- Android 8.0 (API 26) 或更高版本
- 支持Android TV设备（如酷开7系统）

## 安装和运行

1. 确保已安装Flutter SDK（3.10.8或更高版本）

2. 安装依赖：
```bash
flutter pub get
```

3. 配置API服务器地址：
   - 默认地址：`http://localhost:8080`
   - 如需修改，请编辑 `lib/services/api_service.dart` 中的 `baseUrl`

4. 运行应用：
```bash
flutter run
```

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── models/                  # 数据模型
│   ├── anime.dart          # 动画模型
│   └── episode.dart        # 剧集模型
├── pages/                   # 页面
│   ├── anime_list_page.dart # 动画列表页
│   ├── episode_list_page.dart # 剧集列表页
│   └── player_page.dart     # 播放页
└── services/                # 服务
    └── api_service.dart     # API服务
```

## API接口

应用需要后端API支持，接口规范如下：

### 获取动画列表
```
GET /api/v1/client/animes?page=1&pageSize=15
```

### 获取剧集列表
```
GET /api/v1/client/episodes?animeId={animeId}
```

### 获取剧集详情
```
GET /api/v1/client/episodes/{episodeId}
```

## 遥控器操作说明

### 动画列表页
- **上下键**：选择动画
- **左右键**：翻页
- **确定键**：进入剧集列表
- **返回键**：退出应用

### 剧集列表页
- **上下键**：选择剧集
- **确定键**：开始播放
- **返回键**：返回动画列表

### 播放页
- **确定键**：播放/暂停切换
- **返回键**：返回剧集列表

## 技术栈

- Flutter 3.10.8+
- http: ^1.2.0 - HTTP请求
- webview_flutter: ^4.4.2 - WebView播放器
- webview_flutter_android: ^3.12.0 - Android WebView支持

## 注意事项

1. 确保后端API服务正在运行
2. 播放链接需要是有效的B站播放器URL格式
3. 自动播放下一集功能依赖于JavaScript检测，可能在某些情况下需要手动操作
4. 应用已配置为Android TV模式，支持遥控器操作

## 开发说明

### 修改API地址

编辑 `lib/services/api_service.dart`：
```dart
static const String baseUrl = 'http://your-api-server:port/api/v1/client';
```

### 调试

- 使用 `flutter run` 运行应用
- 使用 `flutter run --release` 构建发布版本
- 查看日志：`flutter logs`

## License

This project is private and proprietary.
