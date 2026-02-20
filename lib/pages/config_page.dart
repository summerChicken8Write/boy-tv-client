import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/config_service.dart';

class ConfigPage extends StatefulWidget {
  const ConfigPage({super.key});

  @override
  State<ConfigPage> createState() => _ConfigPageState();
}

class _ConfigPageState extends State<ConfigPage> {
  final TextEditingController _hostController = TextEditingController();
  final TextEditingController _portController = TextEditingController();
  final FocusNode _hostFocusNode = FocusNode();
  final FocusNode _portFocusNode = FocusNode();
  final FocusNode _saveFocusNode = FocusNode();
  final FocusNode _resetFocusNode = FocusNode();

  int _selectedIndex = 0;
  bool _isSaving = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _loadConfig();
    // 设置焦点以接收遥控器按键
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _hostFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _hostFocusNode.dispose();
    _portFocusNode.dispose();
    _saveFocusNode.dispose();
    _resetFocusNode.dispose();
    super.dispose();
  }

  void _loadConfig() {
    setState(() {
      _hostController.text = ConfigService.getHost();
      _portController.text = ConfigService.getPort();
    });
  }

  Future<void> _saveConfig() async {
    if (_hostController.text.trim().isEmpty ||
        _portController.text.trim().isEmpty) {
      setState(() {
        _message = '主机和端口不能为空';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _message = '';
    });

    try {
      await ConfigService.setHost(_hostController.text.trim());
      await ConfigService.setPort(_portController.text.trim());
      setState(() {
        _message = '保存成功！';
        _isSaving = false;
      });

      // 2秒后清除消息
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _message = '';
          });
        }
      });
    } catch (e) {
      setState(() {
        _message = '保存失败: $e';
        _isSaving = false;
      });
    }
  }

  Future<void> _resetConfig() async {
    setState(() {
      _isSaving = true;
      _message = '';
    });

    try {
      await ConfigService.resetToDefault();
      _loadConfig();
      setState(() {
        _message = '已重置为默认值';
        _isSaving = false;
      });

      // 2秒后清除消息
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _message = '';
          });
        }
      });
    } catch (e) {
      setState(() {
        _message = '重置失败: $e';
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('服务器配置', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 环境提示
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.blue[900]?.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[700]!, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '配置说明：',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• 默认服务器：${ConfigService.getDefaultHost()}:9000\n'
                    '• 如需切换环境，可在下方自定义主机/端口并保存',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            // 主机输入框
            Focus(
              focusNode: _hostFocusNode,
              onFocusChange: (hasFocus) {
                if (hasFocus) setState(() => _selectedIndex = 0);
              },
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent) {
                  if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                    _portFocusNode.requestFocus();
                    return KeyEventResult.handled;
                  }
                  if (event.logicalKey == LogicalKeyboardKey.select ||
                      event.logicalKey == LogicalKeyboardKey.enter) {
                    // 选中主机输入框时，弹出键盘
                    SystemChannels.textInput.invokeMethod('TextInput.show');
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.ignored;
              },
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color:
                        _selectedIndex == 0 ? Colors.blue : Colors.grey[700]!,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: _hostController,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  decoration: InputDecoration(
                    labelText: '主机地址',
                    labelStyle: const TextStyle(color: Colors.white70),
                    hintText: ConfigService.getDefaultHost(),
                    hintStyle: TextStyle(color: Colors.grey[600]),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // 端口输入框
            Focus(
              focusNode: _portFocusNode,
              onFocusChange: (hasFocus) {
                if (hasFocus) setState(() => _selectedIndex = 1);
              },
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent) {
                  if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                    _hostFocusNode.requestFocus();
                    return KeyEventResult.handled;
                  }
                  if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                    _saveFocusNode.requestFocus();
                    return KeyEventResult.handled;
                  }
                  if (event.logicalKey == LogicalKeyboardKey.select ||
                      event.logicalKey == LogicalKeyboardKey.enter) {
                    // 选中端口输入框时，弹出键盘
                    SystemChannels.textInput.invokeMethod('TextInput.show');
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.ignored;
              },
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color:
                        _selectedIndex == 1 ? Colors.blue : Colors.grey[700]!,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: _portController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  decoration: InputDecoration(
                    labelText: '端口',
                    labelStyle: const TextStyle(color: Colors.white70),
                    hintText: '8080',
                    hintStyle: TextStyle(color: Colors.grey[600]),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            // 消息提示
            if (_message.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: _message.contains('成功') || _message.contains('重置')
                      ? Colors.green[900]
                      : Colors.red[900],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _message,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            // 保存按钮
            Focus(
              focusNode: _saveFocusNode,
              onFocusChange: (hasFocus) {
                if (hasFocus) setState(() => _selectedIndex = 2);
              },
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent) {
                  if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                    _portFocusNode.requestFocus();
                    return KeyEventResult.handled;
                  }
                  if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                    _resetFocusNode.requestFocus();
                    return KeyEventResult.handled;
                  }
                  if (event.logicalKey == LogicalKeyboardKey.select ||
                      event.logicalKey == LogicalKeyboardKey.enter) {
                    _saveConfig();
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.ignored;
              },
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color:
                        _selectedIndex == 2 ? Colors.blue : Colors.transparent,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveConfig,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          '保存配置',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 重置按钮
            Focus(
              focusNode: _resetFocusNode,
              onFocusChange: (hasFocus) {
                if (hasFocus) setState(() => _selectedIndex = 3);
              },
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent) {
                  if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                    _saveFocusNode.requestFocus();
                    return KeyEventResult.handled;
                  }
                  if (event.logicalKey == LogicalKeyboardKey.select ||
                      event.logicalKey == LogicalKeyboardKey.enter) {
                    _resetConfig();
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.ignored;
              },
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color:
                        _selectedIndex == 3 ? Colors.blue : Colors.transparent,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _resetConfig,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[800],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    '重置为默认值',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            // 当前配置信息
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '当前配置',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '主机: ${ConfigService.getHost()}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '端口: ${ConfigService.getPort()}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'API地址: http://${ConfigService.getHost()}:${ConfigService.getPort()}/api/v1/client',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
