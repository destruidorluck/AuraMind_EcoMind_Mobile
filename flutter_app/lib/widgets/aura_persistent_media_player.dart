import 'dart:async';

import 'package:flutter/material.dart';

import '../core/constants/app_route.dart';
import '../core/theme/aura_colors.dart';
import '../core/theme/aura_radii.dart';
import '../state/aura_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AuraPersistentMediaControls {
  AuraPersistentMediaControls({
    required this.play,
    required this.pause,
    required this.stop,
    required this.toggle,
  });

  final Future<void> Function() play;
  final Future<void> Function() pause;
  final Future<void> Function() stop;
  final Future<void> Function() toggle;
}

class AuraMediaPlayerScope extends InheritedWidget {
  const AuraMediaPlayerScope({
    super.key,
    required this.controls,
    required super.child,
  });

  final AuraPersistentMediaControls controls;

  static AuraPersistentMediaControls? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AuraMediaPlayerScope>()
        ?.controls;
  }

  @override
  bool updateShouldNotify(AuraMediaPlayerScope oldWidget) {
    return controls != oldWidget.controls;
  }
}

class AuraPersistentMediaPlayer extends StatefulWidget {
  const AuraPersistentMediaPlayer({
    super.key,
    required this.controller,
    required this.child,
  });

  final AuraController controller;
  final Widget child;

  /// Altura do mini player + espaco ate o conteudo. As telas usam isso para
  /// reservar espaco embaixo e o mini player nao cobrir botoes nem o chat.
  static const double miniPlayerReservedHeight = 76;

  /// O mini player aparece quando ha musica, fora da aba Midia e com o
  /// teclado fechado (ao digitar no chat ele some para liberar a tela).
  static bool isMiniVisible(AuraController controller, BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return controller.currentMedia.hasPlayableAudio &&
        controller.route.mainRoute != AuraRoute.play &&
        !keyboardOpen;
  }

  @override
  State<AuraPersistentMediaPlayer> createState() =>
      _AuraPersistentMediaPlayerState();
}

class _AuraPersistentMediaPlayerState extends State<AuraPersistentMediaPlayer> {
  late final AuraPersistentMediaControls _controls;

  @override
  void initState() {
    super.initState();
    _controls = AuraPersistentMediaControls(
      play: widget.controller.resumeMusicPlayback,
      pause: widget.controller.pauseMusicPlayback,
      stop: widget.controller.stopMusicPlayback,
      toggle: _toggle,
    );
  }

  Future<void> _toggle() {
    return widget.controller.currentMedia.isPlaying
        ? widget.controller.pauseMusicPlayback()
        : widget.controller.resumeMusicPlayback();
  }

  Future<bool> _confirmClose(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Fechar player'),
            content: const Text('Deseja fechar o player de mídia?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Fechar'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final media = widget.controller.currentMedia;
    final isMobile = MediaQuery.sizeOf(context).width < 720;
    final showMini = AuraPersistentMediaPlayer.isMiniVisible(
      widget.controller,
      context,
    );

    return AuraMediaPlayerScope(
      controls: _controls,
      child: Stack(
        children: [
          widget.child,
          if (showMini)
            Positioned(
              left: isMobile ? 12 : null,
              right: 12,
              bottom: isMobile ? 96 : 18,
              width: isMobile ? null : 380,
              child: Dismissible(
                key: ValueKey(
                  'persistent-media-player-${media.id}-${media.audioUrl}',
                ),
                direction: DismissDirection.horizontal,
                confirmDismiss: (_) => _confirmClose(context),
                onDismissed: (_) {
                  unawaited(widget.controller.stopMusicPlayback());
                },
                background: _MiniDismissBackground(
                  alignment: Alignment.centerLeft,
                ),
                secondaryBackground: _MiniDismissBackground(
                  alignment: Alignment.centerRight,
                ),
                child: _MiniMediaPlayer(
                  title: media.title,
                  artist: media.artist,
                  imageUrl: media.imageUrl,
                  videoId: media.videoId,
                  playing: media.isPlaying,
                  onTap: () => widget.controller.go(AuraRoute.play),
                  onToggle: _toggle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniDismissBackground extends StatelessWidget {
  const _MiniDismissBackground({required this.alignment});

  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final isLeft = alignment == Alignment.centerLeft;
    return Container(
      alignment: alignment,
      padding: EdgeInsets.only(left: isLeft ? 24 : 0, right: isLeft ? 0 : 24),
      decoration: BoxDecoration(
        color: AuraColors.zinc900.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AuraRadii.lg),
        border: Border.all(color: AuraColors.purple400.withValues(alpha: 0.38)),
      ),
      child: const Icon(LucideIcons.square, color: AuraColors.white),
    );
  }
}

class _MiniMediaPlayer extends StatelessWidget {
  const _MiniMediaPlayer({
    required this.title,
    required this.artist,
    required this.imageUrl,
    required this.videoId,
    required this.playing,
    required this.onTap,
    required this.onToggle,
  });

  final String title;
  final String artist;
  final String imageUrl;
  final String videoId;
  final bool playing;
  final VoidCallback onTap;
  final Future<void> Function() onToggle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AuraRadii.lg),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AuraColors.blue500.withValues(alpha: 0.94),
                AuraColors.purple500.withValues(alpha: 0.92),
              ],
            ),
            borderRadius: BorderRadius.circular(AuraRadii.lg),
            border: Border.all(
              color: AuraColors.cyan400.withValues(alpha: 0.48),
            ),
            boxShadow: [
              BoxShadow(
                color: AuraColors.purple500.withValues(alpha: 0.28),
                blurRadius: 24,
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AuraRadii.md),
                child: SizedBox(
                  width: 72,
                  height: 52,
                  child: _MiniArtwork(imageUrl: imageUrl, videoId: videoId),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      playing ? 'Tocando' : 'Pausado',
                      style: const TextStyle(
                        color: AuraColors.indigo100,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AuraColors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AuraColors.indigo100,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => onToggle(),
                icon: Icon(
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
                iconSize: 30,
                color: AuraColors.white,
                tooltip: playing ? 'Pausar' : 'Reproduzir',
                style: IconButton.styleFrom(
                  backgroundColor: AuraColors.white.withValues(alpha: 0.16),
                  fixedSize: const Size.square(44),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniArtwork extends StatelessWidget {
  const _MiniArtwork({required this.imageUrl, required this.videoId});

  final String imageUrl;
  final String videoId;

  @override
  Widget build(BuildContext context) {
    final source = imageUrl.trim().startsWith('http')
        ? imageUrl.trim()
        : videoId.trim().isEmpty
        ? ''
        : 'https://i.ytimg.com/vi/${videoId.trim()}/hqdefault.jpg';
    if (source.isEmpty) {
      return const ColoredBox(
        color: AuraColors.zinc900,
        child: Icon(LucideIcons.music, color: AuraColors.white),
      );
    }
    return Image.network(
      source,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const ColoredBox(
        color: AuraColors.zinc900,
        child: Icon(LucideIcons.music, color: AuraColors.white),
      ),
    );
  }
}
