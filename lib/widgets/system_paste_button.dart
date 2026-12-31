import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Системная кнопка «Вставить» (`UIPasteControl`), только для iOS.
///
/// Обычной кнопке iPhone сначала показывает вопрос «Разрешить вставку?», а
/// отказ неотличим от пустого буфера. Системная вставляет сразу. Надпись на
/// языке телефона ставит сама iOS; пока вставлять нечего, кнопка неактивна.
class SystemPasteButton extends StatelessWidget {
  final Color backgroundColor;
  final Color foregroundColor;
  final ValueChanged<String> onPaste;

  const SystemPasteButton({
    super.key,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPaste,
  });

  @override
  Widget build(BuildContext context) => UiKitView(
    viewType: 'umra/paste_button',
    creationParams: {
      'background': backgroundColor.toARGB32(),
      'foreground': foregroundColor.toARGB32(),
    },
    creationParamsCodec: const StandardMessageCodec(),
    gestureRecognizers: {
      Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
    },
    onPlatformViewCreated: (id) => MethodChannel(
      'umra/paste_button_$id',
    ).setMethodCallHandler((call) async => onPaste(call.arguments as String)),
  );
}
