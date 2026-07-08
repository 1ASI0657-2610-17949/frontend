import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';
import 'package:vector_map_tiles_pmtiles/vector_map_tiles_pmtiles.dart';
import 'package:vector_tile_renderer/vector_tile_renderer.dart' as vtr;

import '../../map/theme/peru_map_theme.dart';

/// Same PMTiles source and v4 theme as `MapView`, but as an interactive
/// picker: a fixed center crosshair marks the chosen point; panning the map
/// updates it. Reports the map center via [onChanged] as the user moves.
const String _tileSourceUrl =
    'https://ztreep-geo-maps-tiles.s3.us-east-1.amazonaws.com/protomaps/peru.pmtiles';

const double _initialZoom = 16;
const double _maxZoom = 19;
const double _minZoom = 4;

class LocationPickerMap extends StatefulWidget {
  const LocationPickerMap({
    super.key,
    required this.initialCenter,
    required this.onChanged,
  });

  final LatLng initialCenter;
  final ValueChanged<LatLng> onChanged;

  @override
  State<LocationPickerMap> createState() => _LocationPickerMapState();
}

class _LocationPickerMapState extends State<LocationPickerMap> {
  late final Future<PmTilesVectorTileProvider> _tileProviderFuture;
  final MapController _mapController = MapController();

  final vtr.Theme _mapTheme = buildPeruMapTheme(
    logger: kDebugMode ? const vtr.Logger.console() : null,
  );

  @override
  void initState() {
    super.initState();
    _tileProviderFuture = PmTilesVectorTileProvider.fromSource(_tileSourceUrl);
  }

  Future<void> _goToMyLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      final target = LatLng(position.latitude, position.longitude);
      _mapController.move(target, _initialZoom);
      widget.onChanged(target);
    } catch (_) {
      // Location unavailable (e.g. tests / no GPS) — ignore silently.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PmTilesVectorTileProvider>(
      future: _tileProviderFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No se pudo cargar el mapa.\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return Stack(
          alignment: Alignment.center,
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: widget.initialCenter,
                initialZoom: _initialZoom,
                minZoom: _minZoom,
                maxZoom: _maxZoom,
                onPositionChanged: (position, hasGesture) {
                  widget.onChanged(position.center);
                },
              ),
              children: [
                VectorTileLayer(
                  theme: _mapTheme,
                  tileProviders: TileProviders({'protomaps': snapshot.data!}),
                ),
              ],
            ),
            // Fixed center crosshair = the selected point.
            const IgnorePointer(
              child: Icon(Icons.location_pin, size: 44, color: Colors.red),
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton(
                heroTag: 'locationPickerMyLocation',
                onPressed: _goToMyLocation,
                tooltip: 'Mi ubicación',
                child: const Icon(Icons.my_location),
              ),
            ),
          ],
        );
      },
    );
  }
}
