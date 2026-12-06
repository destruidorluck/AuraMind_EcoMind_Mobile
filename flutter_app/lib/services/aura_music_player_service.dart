import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import '../models/aura_models.dart';

class AuraMusicPlayerSnapshot {
  const AuraMusicPlayerSnapshot({
    required this.playing,
    required this.position,
    required this.duration,
    this.error = '',
  });

  final bool playing;
  final Duration position;
  final Duration duration;
  final String error;
}

class AuraMusicPlayerService {
  AuraMusicPlayerService._(this._handler, this._ownsHandler) {
    _subscriptions
      ..add(_handler.player.positionStream.listen((_) => _emit()))
      ..add(_handler.player.durationStream.listen((_) => _emit()))
      ..add(_handler.player.playerStateStream.listen((_) => _emit()))
      ..add(
        _handler.player.errorStream.listen((error) {
          _lastError = error.message ?? 'Falha ao reproduzir o áudio.';
          _emit();
        }),
      );
  }

  factory AuraMusicPlayerService.local() {
    return AuraMusicPlayerService._(_AuraMusicAudioHandler(), true);
  }

  static Future<AuraMusicPlayerService> initializeBackground() async {
    final session = await AudioSession.instance;
    await session.configure(AudioSessionConfiguration.music());
    final handler = await AudioService.init<_AuraMusicAudioHandler>(
      builder: _AuraMusicAudioHandler.new,
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.auramind.mobile.audio',
        androidNotificationChannelName: 'Reprodução de música',
        androidNotificationOngoing: false,
        androidStopForegroundOnPause: true,
      ),
    );
    return AuraMusicPlayerService._(handler, false);
  }

  final _AuraMusicAudioHandler _handler;
  final bool _ownsHandler;
  final StreamController<AuraMusicPlayerSnapshot> _snapshots =
      StreamController<AuraMusicPlayerSnapshot>.broadcast();
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  String _lastError = '';

  Stream<AuraMusicPlayerSnapshot> get snapshots => _snapshots.stream;

  bool get isPlaying => _handler.player.playing;

  void configureRemoteControls({
    required Future<void> Function() onNext,
    required Future<void> Function() onPrevious,
  }) {
    _handler
      ..onNext = onNext
      ..onPrevious = onPrevious;
  }

  Future<void> play(AuraMedia media) async {
    final url = media.audioUrl.trim();
    if (url.isEmpty) throw StateError('audio_url_missing');
    _lastError = '';
    await _handler.loadAndPlay(media);
  }

  Future<void> pause() => _handler.pause();

  Future<void> stop() => _handler.stop();

  Future<void> seek(Duration position) => _handler.seek(position);

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    if (_ownsHandler) await _handler.dispose();
    await _snapshots.close();
  }

  void _emit() {
    if (_snapshots.isClosed || _handler.mediaItem.value == null) return;
    _snapshots.add(
      AuraMusicPlayerSnapshot(
        playing: _handler.player.playing,
        position: _handler.player.position,
        duration: _handler.player.duration ?? Duration.zero,
        error: _lastError,
      ),
    );
  }
}

class _AuraMusicAudioHandler extends BaseAudioHandler with SeekHandler {
  _AuraMusicAudioHandler() {
    player.playbackEventStream.map(_transformEvent).pipe(playbackState);
    // Igual ao site: quando a musica termina, toca a proxima automaticamente.
    player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) _autoAdvance();
    });
  }

  bool _advancing = false;

  Future<void> _autoAdvance() async {
    if (_advancing) return;
    _advancing = true;
    try {
      await skipToNext();
    } catch (_) {
      // Sem proxima musica: o player apenas fica parado no fim.
    } finally {
      _advancing = false;
    }
  }

  static const Map<String, String> _backendAudioHeaders = {
    'ngrok-skip-browser-warning': 'true',
    'User-Agent': 'AuraMind/1.0',
  };

  final AudioPlayer player = AudioPlayer();
  Future<void> Function()? onNext;
  Future<void> Function()? onPrevious;
  String _loadedUrl = '';

  Future<void> loadAndPlay(AuraMedia media) async {
    final url = media.audioUrl.trim();
    if (url.isEmpty) throw StateError('audio_url_missing');
    mediaItem.add(
      MediaItem(
        id: media.id.trim().isEmpty ? url : media.id,
        album: 'Aura Mind',
        title: media.title.trim().isEmpty ? 'Música' : media.title,
        artist: media.artist.trim().isEmpty ? null : media.artist,
        duration: media.duration > Duration.zero ? media.duration : null,
        artUri: _httpsUri(media.imageUrl),
        extras: {
          'audio_url': url,
          'video_id': media.videoId,
          'youtube_url': media.youtubeUrl,
        },
      ),
    );

    if (_loadedUrl != url) {
      _loadedUrl = url;
      await _setUrlWithSingleRefresh(url);
      if (media.position > Duration.zero) {
        await player.seek(media.position);
      }
    }
    await play();
  }

  Future<void> _setUrlWithSingleRefresh(String url) async {
    try {
      await player.setUrl(url, headers: _headersFor(url));
    } on PlayerException {
      final uri = Uri.tryParse(url);
      if (uri == null || !uri.path.contains('/api/music/audio/')) rethrow;
      final refreshed = uri.replace(
        queryParameters: {...uri.queryParameters, 'refresh': '1'},
      );
      _loadedUrl = refreshed.toString();
      await player.setUrl(_loadedUrl, headers: _headersFor(_loadedUrl));
    }
  }

  Map<String, String>? _headersFor(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final isBackendAudio = uri.path.contains('/api/music/audio/');
    final isNgrok = uri.host.contains('ngrok');
    return isBackendAudio || isNgrok ? _backendAudioHeaders : null;
  }

  @override
  Future<void> play() => player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> stop() async {
    await player.stop();
    _loadedUrl = '';
    mediaItem.add(null);
  }

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> skipToNext() async {
    final callback = onNext;
    if (callback != null) await callback();
  }

  @override
  Future<void> skipToPrevious() async {
    final callback = onPrevious;
    if (callback != null) await callback();
  }

  Future<void> dispose() => player.dispose();

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 3],
      processingState: switch (player.processingState) {
        ProcessingState.idle => AudioProcessingState.idle,
        ProcessingState.loading => AudioProcessingState.loading,
        ProcessingState.buffering => AudioProcessingState.buffering,
        ProcessingState.ready => AudioProcessingState.ready,
        ProcessingState.completed => AudioProcessingState.completed,
      },
      playing: player.playing,
      updatePosition: player.position,
      bufferedPosition: player.bufferedPosition,
      speed: player.speed,
      queueIndex: event.currentIndex,
    );
  }

  Uri? _httpsUri(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null && uri.scheme == 'https' ? uri : null;
  }
}
