import 'package:flutter/services.dart';

const _channel = MethodChannel('umra/share');

/// Открывает системное окно «Поделиться» со всеми приложениями телефона.
Future<void> shareText(String text) =>
    _channel.invokeMethod<void>('text', text);
