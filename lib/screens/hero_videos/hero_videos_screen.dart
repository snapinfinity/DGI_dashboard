import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/services/hero_video_service.dart';

/// The video that plays behind the website's home page.
class HeroVideosScreen extends StatefulWidget {
  const HeroVideosScreen({super.key});

  @override
  State<HeroVideosScreen> createState() => _HeroVideosScreenState();
}

class _HeroVideosScreenState extends State<HeroVideosScreen> {
  final _service = HeroVideoService();
  late final Stream<HeroVideo?> _video = _service.getVideo();
  bool _uploading = false;

  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _upload(HeroVideo? current) async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'webm', 'mov'],
      withData: true,
    );
    final file = picked?.files.single;
    if (file?.bytes == null) return;
    setState(() => _uploading = true);
    try {
      await _service.replaceVideo(file!.bytes!, file.name, current);
      _toast('Video uploaded. The website shows it on the next page load.');
    } catch (e) {
      _toast('Upload failed: $e');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _remove(HeroVideo current) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text(
          'Remove the video?',
          style: TextStyle(color: AppTheme.white),
        ),
        content: Text(
          'The home page goes back to the clips the website ships with. '
          'The uploaded video is deleted and cannot be brought back.',
          style: TextStyle(color: AppTheme.white.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (yes != true) return;
    setState(() => _uploading = true);
    try {
      await _service.removeVideo(current);
      _toast('Video removed. The website plays its own clips again.');
    } catch (e) {
      _toast('Could not remove it: $e');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final side = MediaQuery.of(context).size.width > 800 ? 72.0 : 24.0;

    return StreamBuilder<HeroVideo?>(
      stream: _video,
      builder: (context, snap) {
        final video = snap.data;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(side, 24, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hero video',
                        style: TextStyle(
                          color: AppTheme.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Plays on a loop behind the home page, starting while it downloads.',
                        style: TextStyle(
                          color: AppTheme.white.withOpacity(0.6),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Keep the file under 10 MB. Above that, the website has to '
                        'fetch it afresh for every visitor and the home page is slow '
                        'to appear; under it, the video is served instantly. '
                        'About 30 seconds at 1080p, or 80 seconds at 720p, fits.',
                        style: TextStyle(
                          color: AppTheme.white.withOpacity(0.45),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Recommended: MP4 (H.264) · 1280 × 720 or 1920 × 1080 landscape (16:9) · no sound needed (plays muted)',
                        style: TextStyle(
                          color: AppTheme.white.withOpacity(0.45),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (video != null)
                        TextButton.icon(
                          onPressed: _uploading ? null : () => _remove(video),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 18,
                          ),
                          label: const Text(
                            'Remove',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      if (video != null) const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed:
                            _uploading ||
                                snap.connectionState == ConnectionState.waiting
                            ? null
                            : () => _upload(video),
                        icon: _uploading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppTheme.white,
                                ),
                              )
                            : const Icon(
                                Icons.upload,
                                color: AppTheme.white,
                                size: 18,
                              ),
                        label: Text(
                          _uploading
                              ? 'Uploading…'
                              : (video == null
                                    ? 'Upload video'
                                    : 'Replace video'),
                          style: const TextStyle(
                            color: AppTheme.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBurgundy,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (snap.hasError)
                Text(
                  'Could not load the video: ${snap.error}',
                  style: const TextStyle(color: Colors.red),
                )
              else if (snap.connectionState == ConnectionState.waiting)
                const Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.primaryBurgundy,
                  ),
                )
              else if (video == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: Text(
                      'No video yet: the website plays its built-in clips.',
                      style: TextStyle(color: AppTheme.white.withOpacity(0.5)),
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: _VideoCard(
                    video: video,
                    onPlay: () => showDialog(
                      context: context,
                      builder: (_) => _VideoDialog(video: video),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The current video: its opening frame (tap to play) and file name.
class _VideoCard extends StatelessWidget {
  final HeroVideo video;
  final VoidCallback onPlay;

  const _VideoCard({required this.video, required this.onPlay});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF232323),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: InkWell(
              onTap: onPlay,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  video.thumbUrl.isNotEmpty
                      ? Image.network(video.thumbUrl, fit: BoxFit.cover)
                      : _FirstFrame(key: ValueKey(video.url), url: video.url),
                  Container(color: Colors.black26),
                  const Center(
                    child: Icon(
                      Icons.play_circle_fill,
                      color: Colors.white,
                      size: 56,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              video.name,
              style: const TextStyle(color: AppTheme.white, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// For uploads without a saved thumbnail: the video itself, paused on its
/// first frame.
class _FirstFrame extends StatefulWidget {
  final String url;
  const _FirstFrame({super.key, required this.url});

  @override
  State<_FirstFrame> createState() => _FirstFrameState();
}

class _FirstFrameState extends State<_FirstFrame> {
  late final VideoPlayerController _controller =
      VideoPlayerController.networkUrl(Uri.parse(widget.url));

  @override
  void initState() {
    super.initState();
    _controller
        .initialize()
        .then((_) {
          if (mounted) setState(() {});
        })
        .catchError((_) {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const ColoredBox(color: Colors.black);
    }
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: _controller.value.size.width,
        height: _controller.value.size.height,
        child: VideoPlayer(_controller),
      ),
    );
  }
}

/// Plays one hero video in a popup, looping and muted, as on the website.
class _VideoDialog extends StatefulWidget {
  final HeroVideo video;
  const _VideoDialog({required this.video});

  @override
  State<_VideoDialog> createState() => _VideoDialogState();
}

class _VideoDialogState extends State<_VideoDialog> {
  late final VideoPlayerController _controller =
      VideoPlayerController.networkUrl(Uri.parse(widget.video.url));
  Object? _error;

  @override
  void initState() {
    super.initState();
    _controller
        .initialize()
        .then((_) {
          _controller
            ..setVolume(0)
            ..setLooping(true)
            ..play();
          if (mounted) setState(() {});
        })
        .catchError((e) {
          if (mounted) setState(() => _error = e);
        });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _controller.value.isInitialized;
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.video.name,
                    style: const TextStyle(color: AppTheme.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppTheme.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          AspectRatio(
            aspectRatio: ready ? _controller.value.aspectRatio : 16 / 9,
            child: _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'This video can\'t play on this device: $_error',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  )
                : ready
                ? GestureDetector(
                    onTap: () => setState(
                      () => _controller.value.isPlaying
                          ? _controller.pause()
                          : _controller.play(),
                    ),
                    child: VideoPlayer(_controller),
                  )
                : const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryBurgundy,
                    ),
                  ),
          ),
          if (ready) VideoProgressIndicator(_controller, allowScrubbing: true),
        ],
      ),
    );
  }
}
