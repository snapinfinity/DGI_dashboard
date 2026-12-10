import 'dart:convert';
import 'package:http/http.dart' as http;

/// Searches the Iconify icon library (200k+ open-source icons).
/// https://iconify.design/docs/api/
class IconLibraryService {
  static const String _baseUrl = 'https://api.iconify.design';

  final Map<String, String> _svgCache = {};

  /// Outline-only icon sets, so every category icon shares one line style.
  static const String _outlineSets = 'ph,tabler,lucide';

  /// Solid variants inside those sets (e.g. `ph:house-fill`).
  static final RegExp _solidVariant = RegExp(
    r'-(fill|filled|solid|duotone|bold)$',
  );

  /// Returns outline icon ids such as `ph:armchair`, tintable to match the
  /// website.
  Future<List<String>> search(String query, {int limit = 96}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final uri = Uri.parse('$_baseUrl/search').replace(
      queryParameters: {
        'query': trimmed,
        'limit': '$limit',
        'palette': 'false',
        'prefixes': _outlineSets,
      },
    );
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Icon search failed (${response.statusCode})');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return (body['icons'] as List<dynamic>? ?? [])
        .cast<String>()
        .where((id) => !_solidVariant.hasMatch(id))
        .toList();
  }

  /// URL of an icon's SVG, used for previews in the picker.
  String svgUrl(String iconId) {
    final parts = iconId.split(':');
    return '$_baseUrl/${parts[0]}/${parts[1]}.svg';
  }

  /// Downloads an icon's SVG markup.
  Future<String> fetchSvg(String iconId) async {
    final cached = _svgCache[iconId];
    if (cached != null) return cached;

    final response = await http.get(Uri.parse(svgUrl(iconId)));
    if (response.statusCode != 200 || !response.body.contains('<svg')) {
      throw Exception('Could not load icon $iconId');
    }
    return _svgCache[iconId] = response.body;
  }
}
