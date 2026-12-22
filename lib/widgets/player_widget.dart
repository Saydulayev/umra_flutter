import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/platform_icons.dart';
import 'package:just_audio/just_audio.dart';
import 'package:vibration/vibration.dart';
import '../services/audio_service.dart';
import '../providers/theme_provider.dart';
import '../utils/responsive_metrics.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_logger.dart';

class PlayerWidget extends StatefulWidget {
  final String fileName;

  const PlayerWidget({super.key, required this.fileName});

  @override
  State<PlayerWidget> createState() => _PlayerWidgetState();
}

class _PlayerWidgetState extends State<PlayerWidget> {
  late AudioPlayer _audioPlayer;
  // true только после успешной инициализации плеера. Если загрузка аудио
  // упала (например, из-за нативной ошибки objective_c на симуляторе),
  // поле _audioPlayer не инициализируется — флаг защищает от обращения к нему.
  bool _audioReady = false;
  bool _isPlaying = false;
  bool _isRepeating = false;
  double _playbackRate = 1.0;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isLoading = true;
  bool _isHandlingComplete = false;
  // Значение слайдера, пока пользователь его тянет (в мс). Пока не null,
  // ползунок показывает его, а не позицию из positionStream, и seek
  // выполняется один раз — когда палец отпущен.
  double? _dragValue;

  // КРИТИЧЕСКОЕ ИСПРАВЛЕНИЕ: Добавляем подписки для правильной очистки
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      final player = await AudioService().loadAudio(widget.fileName);
      // Виджет мог быть удалён, пока шла загрузка: dispose() уже отработал
      // с _audioReady == false и плеер не освободил. Освобождаем его здесь,
      // иначе он утечёт, а его стримы продолжат слать события.
      if (!mounted) {
        AudioService().unregisterPlayer(player);
        await player.dispose();
        return;
      }
      _audioPlayer = player;
      _audioReady = true;

      // КРИТИЧЕСКОЕ ИСПРАВЛЕНИЕ: Сохраняем подписки для отмены в dispose
      _durationSubscription = _audioPlayer.durationStream.listen((duration) {
        if (mounted) {
          setState(() {
            _duration = duration ?? Duration.zero;
            _isLoading = false;
          });
        }
      });

      _positionSubscription = _audioPlayer.positionStream.listen((position) {
        if (mounted) {
          setState(() {
            // Ограничиваем позицию, чтобы она не превышала длительность
            if (_duration > Duration.zero && position > _duration) {
              _position = _duration;
            } else {
              _position = position;
            }
          });

          // Проверяем, достиг ли плеер конца (вне setState)
          // Если режим повтора включен, не обрабатываем завершение
          if (_duration > Duration.zero &&
              position >= _duration &&
              _isPlaying &&
              !_isRepeating &&
              !_isHandlingComplete) {
            _handlePlaybackComplete();
          }
        }
      });

      _playerStateSubscription = _audioPlayer.playerStateStream.listen((state) {
        if (mounted) {
          setState(() {
            _isPlaying = state.playing;
          });

          // Обрабатываем завершение воспроизведения (вне setState)
          // Если режим повтора включен, не обрабатываем завершение
          if (state.processingState == ProcessingState.completed &&
              !_isRepeating &&
              !_isHandlingComplete) {
            _handlePlaybackComplete();
          }
        }
      });
    } catch (e) {
      AppLogger.e('Error initializing audio', e);
      if (!mounted) return;

      // Захватываем всё из context синхронно, пока виджет ещё активен
      final messenger = ScaffoldMessenger.of(context);
      final l10n = AppLocalizations.of(context);
      final theme = Provider.of<ThemeProvider>(
        context,
        listen: false,
      ).selectedTheme;

      setState(() {
        _isLoading = false;
      });

      if (l10n != null) {
        // Показываем только короткое локализованное сообщение — без полного
        // дампа исключения (он раздувал SnackBar на весь экран). Подробности
        // остаются в логах выше. Показ обёрнут в try/catch: при ошибке
        // инициализации дерево может демонтироваться, и showSnackBar способен
        // бросить «deactivated widget's ancestor».
        try {
          messenger.showSnackBar(
            SnackBar(
              content: Text(l10n.audioLoadError),
              duration: const Duration(seconds: 3),
              backgroundColor: theme.errorColor,
            ),
          );
        } catch (_) {
          // Виджет/Scaffold уже демонтируется — безопасно игнорируем.
        }
      }
    }
  }

  Future<void> _handlePlaybackComplete() async {
    if (_isHandlingComplete) return; // Предотвращаем множественные вызовы

    _isHandlingComplete = true;

    try {
      // Останавливаем воспроизведение
      await _audioPlayer.pause();
      // Возвращаем позицию на начало
      await _audioPlayer.seek(Duration.zero);

      if (mounted) {
        setState(() {
          _position = Duration.zero;
          _isPlaying = false;
        });
      }
    } finally {
      // Сбрасываем флаг через небольшую задержку
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          _isHandlingComplete = false;
        }
      });
    }
  }

  Future<void> _togglePlayPause() async {
    if (!_audioReady) return;
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      // Останавливаем все остальные плееры перед запуском этого
      await AudioService().stopAllExcept(_audioPlayer);
      await _audioPlayer.play();
    }
  }

  Future<void> _toggleRepeat() async {
    if (!_audioReady) return;
    setState(() {
      _isRepeating = !_isRepeating;
    });
    await _audioPlayer.setLoopMode(_isRepeating ? LoopMode.one : LoopMode.off);
  }

  Future<void> _cyclePlaybackRate() async {
    if (!_audioReady) return;
    setState(() {
      if (_playbackRate == 1.0) {
        _playbackRate = 1.5;
      } else if (_playbackRate == 1.5) {
        _playbackRate = 2.0;
      } else {
        _playbackRate = 1.0;
      }
    });
    await _audioPlayer.setSpeed(_playbackRate);
    if (!_isPlaying) {
      // Останавливаем все остальные плееры перед запуском этого
      await AudioService().stopAllExcept(_audioPlayer);
      await _audioPlayer.play();
    }
    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(duration: 50);
    }
  }

  Future<void> _seekTo(double value) async {
    final target = Duration(milliseconds: value.toInt());
    // Сразу ставим позицию, чтобы ползунок не прыгнул на старое место,
    // пока плеер не прислал новую позицию.
    setState(() {
      _position = target;
      _dragValue = null;
    });
    await _audioPlayer.seek(target);
  }

  double _clampPosition(double position, double maxDuration) {
    if (maxDuration <= 0) return 0.0;
    // Ограничиваем позицию, чтобы она не превышала длительность
    return position.clamp(0.0, maxDuration);
  }

  @override
  void dispose() {
    // КРИТИЧЕСКОЕ ИСПРАВЛЕНИЕ: Отменяем все подписки перед dispose
    _durationSubscription?.cancel();
    _positionSubscription?.cancel();
    _playerStateSubscription?.cancel();

    // Удаляем плеер из списка активных перед удалением.
    // Только если инициализация прошла успешно — иначе _audioPlayer (late)
    // не присвоен, и обращение к нему бросило бы LateInitializationError.
    if (_audioReady) {
      AudioService().unregisterPlayer(_audioPlayer);
      _audioPlayer.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.selectedTheme;
    final metrics = ResponsiveMetrics.of(context);

    final l10n = AppLocalizations.of(context)!;
    final playSize = metrics.isTablet ? 56.0 : 48.0;
    final iconColor = theme.textColor.withValues(alpha: 0.65);

    return Row(
      children: [
        // Кнопка на месте и во время загрузки: вёрстка не прыгает.
        Tooltip(
          message: _isPlaying ? l10n.playerPause : l10n.playerPlay,
          child: Material(
            color: theme.primaryColor,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _audioReady ? _togglePlayPause : null,
              child: SizedBox.square(
                dimension: playSize,
                child: _isLoading
                    ? Padding(
                        padding: EdgeInsets.all(playSize * 0.3),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.onPrimaryColor,
                        ),
                      )
                    : Icon(
                        _isPlaying
                            ? PlatformIcons.pause
                            : PlatformIcons.playArrow,
                        color: theme.onPrimaryColor,
                        size: playSize * 0.46,
                      ),
              ),
            ),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
              activeTrackColor: theme.primaryColor,
              inactiveTrackColor: theme.primaryColor.withValues(alpha: 0.20),
              disabledActiveTrackColor: theme.borderColor,
              disabledInactiveTrackColor: theme.borderColor,
              disabledThumbColor: theme.secondaryTextColor,
              thumbColor: theme.primaryColor,
              overlayColor: theme.primaryColor.withValues(alpha: 0.12),
            ),
            child: Slider(
              value: _clampPosition(
                _dragValue ?? _position.inMilliseconds.toDouble(),
                _duration.inMilliseconds.toDouble(),
              ),
              min: 0,
              max: _duration.inMilliseconds > 0
                  ? _duration.inMilliseconds.toDouble()
                  : 1.0,
              semanticFormatterCallback: (value) =>
                  _clock(Duration(milliseconds: value.toInt())),
              // Если загрузка аудио упала, _audioPlayer не инициализирован —
              // слайдер отключаем (onChanged: null), иначе
              // LateInitializationError.
              onChanged: _audioReady
                  ? (value) => setState(() => _dragValue = value)
                  : null,
              onChangeEnd: _audioReady ? _seekTo : null,
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.playerSpeed,
          onPressed: _audioReady ? _cyclePlaybackRate : null,
          icon: Text(
            '${_playbackRate == _playbackRate.roundToDouble() ? _playbackRate.toInt() : _playbackRate}×',
            textDirection: TextDirection.ltr,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _playbackRate > 1.0
                  ? theme.primaryAccentTextColor
                  : iconColor,
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.playerRepeat,
          isSelected: _isRepeating,
          onPressed: _audioReady ? _toggleRepeat : null,
          icon: Icon(
            PlatformIcons.repeat,
            size: 20,
            color: _isRepeating ? theme.primaryAccentTextColor : iconColor,
          ),
        ),
      ],
    );
  }

  static String _clock(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}
