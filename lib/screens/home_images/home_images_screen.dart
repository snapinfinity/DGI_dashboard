import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/services/home_images_service.dart';

class HomeImagesScreen extends StatefulWidget {
  const HomeImagesScreen({super.key});

  @override
  State<HomeImagesScreen> createState() => _HomeImagesScreenState();
}

class _HomeImagesScreenState extends State<HomeImagesScreen> {
  final _service = HomeImagesService();
  // Built once: the service hands back a new stream object on every call, so
  // building it in build() made StreamBuilder resubscribe on each rebuild and
  // risk missing an emission that arrived in the gap.
  late final Stream<ProcessImages> _images = _service.watch();
  ProcessSlot? _busy;

  Future<void> _replace(ProcessSlot slot, String oldUrl) async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'avif'],
      withData: true,
    );
    final file = picked?.files.firstOrNull;
    if (file?.bytes == null) return;

    setState(() => _busy = slot);
    try {
      await _service.replace(slot, file!.bytes!, file.name, oldUrl);
      _say('${slot.label} picture updated');
    } catch (e) {
      _say('Could not upload: $e');
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _reset(ProcessSlot slot, String currentUrl) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          'Reset the ${slot.label} picture?',
          style: const TextStyle(color: AppTheme.white),
        ),
        content: Text(
          'The website goes back to the picture it ships with. The uploaded '
          'one is deleted and cannot be brought back.',
          style: TextStyle(color: AppTheme.white.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _busy = slot);
    try {
      await _service.reset(slot, currentUrl);
      _say('${slot.label} picture reset');
    } catch (e) {
      _say('Could not reset: $e');
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Not the theme's text styles: those are coloured darkText for a
          // light background, and this content area is near-black.
          const Text(
            'Home images',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppTheme.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'The two pictures side by side in the Design / Build section of '
            'the website home page.',
            style: TextStyle(color: AppTheme.white.withValues(alpha: 0.6)),
          ),
          const SizedBox(height: 4),
          Text(
            'Recommended: landscape, at least 1600 px wide. Each panel is tall '
            'and narrow on phones, so keep the subject near the middle.',
            style: TextStyle(
              color: AppTheme.white.withValues(alpha: 0.45),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 24),
          StreamBuilder<ProcessImages>(
            stream: _images,
            builder: (context, snapshot) {
              final images = snapshot.data ?? ProcessImages.empty;
              final wide = MediaQuery.sizeOf(context).width >= 900;
              final cards = ProcessSlot.values
                  .map((slot) => _SlotCard(
                        slot: slot,
                        url: images.urlFor(slot),
                        busy: _busy == slot,
                        onReplace: () => _replace(slot, images.urlFor(slot)),
                        onReset: () => _reset(slot, images.urlFor(slot)),
                      ))
                  .toList();
              return wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 16),
                        Expanded(child: cards[1]),
                      ],
                    )
                  : Column(
                      children: [
                        cards[0],
                        const SizedBox(height: 16),
                        cards[1],
                      ],
                    );
            },
          ),
        ],
      ),
    );
  }
}

class _SlotCard extends StatelessWidget {
  const _SlotCard({
    required this.slot,
    required this.url,
    required this.busy,
    required this.onReplace,
    required this.onReset,
  });

  final ProcessSlot slot;
  final String url;
  final bool busy;
  final VoidCallback onReplace;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final custom = url.isNotEmpty;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  slot.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  custom ? 'uploaded' : 'built in',
                  style: const TextStyle(
                    color: AppTheme.greyText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AspectRatio(
              aspectRatio: 16 / 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: custom
                    ? Image.network(
                        url,
                        key: ValueKey(url),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const _Missing(),
                      )
                    : Image.asset(slot.builtInAsset, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: busy ? null : onReplace,
                  icon: busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upload),
                  label: Text(busy ? 'Uploading' : 'Replace'),
                ),
                if (custom) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: busy ? null : onReset,
                    child: const Text('Reset'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Missing extends StatelessWidget {
  const _Missing();

  @override
  Widget build(BuildContext context) => Container(
        color: const Color(0xFF2A2A2A),
        alignment: Alignment.center,
        child: Text(
          'Could not load this picture',
          style: TextStyle(
            color: AppTheme.white.withValues(alpha: 0.6),
            fontSize: 12,
          ),
        ),
      );
}
