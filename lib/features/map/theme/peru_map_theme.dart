import 'dart:convert';

// The published v4 themes label layers use MapLibre `format`/`case`
// expressions that vector_tile_renderer cannot parse; it silently drops
// every one of those layers, leaving the map with no street/place names.
// We import the raw layer list and rewrite the offending expressions to a
// supported `coalesce` before handing the style to the ThemeReader.
// ignore: implementation_imports
import 'package:vector_map_tiles_pmtiles/src/themes/v4/_package.dart' as v4;
import 'package:vector_tile_renderer/vector_tile_renderer.dart' as vtr;

/// Protomaps light v4 theme with label expressions rewritten so that
/// street and place names actually render with vector_tile_renderer.
vtr.Theme buildPeruMapTheme({vtr.Logger? logger}) {
  // Deep, mutable copy of the const layer list.
  final layers = jsonDecode(jsonEncode(v4.themeLight)) as List<dynamic>;

  for (final layer in layers.cast<Map<String, dynamic>>()) {
    final layout = layer['layout'];
    if (layout is! Map<String, dynamic>) continue;

    if (_usesUnsupportedExpression(layout['text-field'])) {
      // Prefer the local (Spanish) name, fall back to the English one.
      layout['text-field'] = [
        'coalesce',
        ['get', 'name'],
        ['get', 'name:en'],
      ];
    }
    if (_usesUnsupportedExpression(layout['text-font'])) {
      layout['text-font'] = ['Noto Sans Regular'];
    }
  }

  return vtr.ThemeReader(logger: logger).read({
    'version': 8,
    'sources': {
      'protomaps': {
        'type': 'vector',
        'attribution':
            '<a href="https://github.com/protomaps/basemaps">Protomaps</a> © <a href="https://openstreetmap.org">OpenStreetMap</a>',
        'url': 'https://example.com/tiles.json',
      },
    },
    'layers': layers,
    'glyphs':
        'https://protomaps.github.io/basemaps-assets/fonts/{fontstack}/{range}.pbf',
    'sprite': 'https://protomaps.github.io/basemaps-assets/sprites/v4/light',
  });
}

bool _usesUnsupportedExpression(Object? value) {
  if (value is! List) return false;
  if (value.isNotEmpty && (value.first == 'format' || value.first == 'case')) {
    return true;
  }
  return value.any(_usesUnsupportedExpression);
}
