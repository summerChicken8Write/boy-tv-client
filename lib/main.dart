import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'pages/anime_list_page.dart';
import 'services/config_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化 Hive，添加错误处理
  try {
  await ConfigService.init();
  } catch (e) {
    // 如果 Hive 初始化失败，打印错误但继续运行
    debugPrint('Hive 初始化失败: $e');
  }
  
  // 设置全屏模式（适合TV）
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
  
  // 使用 FlutterError.onError 捕获未处理的错误
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter 错误: ${details.exception}');
  };
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '动画TV',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AnimeListPage(),
    );
  }
}
