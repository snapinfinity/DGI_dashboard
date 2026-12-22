import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dgi_dashboard/services/app_release_service.dart';

/// The "Download app" entry, for whichever nav is on screen: the sidebar on a
/// wide window, the drawer on a narrow one. `builder` supplies that nav's own
/// item widget so the lookup and the download live in one place.
///
/// Renders nothing until an APK is published, so neither nav ever offers a
/// build that does not exist.
class DownloadAppItem extends StatefulWidget {
  const DownloadAppItem({super.key, required this.builder});

  final Widget Function(String title, VoidCallback onTap) builder;

  @override
  State<DownloadAppItem> createState() => _DownloadAppItemState();
}

class _DownloadAppItemState extends State<DownloadAppItem> {
  // Built once: watch() hands back a new stream object on every call, so
  // building it in build() made StreamBuilder resubscribe on each rebuild,
  // which blanked the entry back to SizedBox.shrink until the first snapshot
  // arrived again. Stateful only so the stream has somewhere to live.
  final AppReleaseService _service = AppReleaseService();
  late final Stream<AppRelease?> _release = _service.watch();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppRelease?>(
      stream: _release,
      builder: (context, snapshot) {
        final release = snapshot.data;
        if (release == null || !release.isUsable) return const SizedBox.shrink();
        final version = release.version.isEmpty ? '' : ' ${release.version}';
        return widget.builder(
          'Download app$version',
          () => _download(context, release.url),
        );
      },
    );
  }

  Future<void> _download(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not start the download')),
      );
    }
  }
}
