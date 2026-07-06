import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';
import 'package:vector_map_tiles_pmtiles/vector_map_tiles_pmtiles.dart';
import 'package:vector_tile_renderer/vector_tile_renderer.dart' as vtr;

import '../theme/peru_map_theme.dart';

/// Single PMTiles archive hosted on S3. The provider only downloads the
/// archive header/directories once and then fetches individual tiles for
/// the visible area via HTTP range requests — the 776 MB file is never
/// downloaded whole.
const String _tileSourceUrl =
    'https://ztreep-geo-maps-tiles.s3.us-east-1.amazonaws.com/protomaps/peru.pmtiles';

/// Lima, Plaza de Armas — fallback center until GPS reports a position.
const LatLng _initialCenter = LatLng(-12.0464, -77.0428);

/// Street names render clearly from ~z15; the archive's native max zoom is
/// 15 and the renderer overzooms beyond that up to [_maxZoom].
const double _initialZoom = 16;
const double _maxZoom = 19;
const double _minZoom = 4;

/// Full-bleed vector map with real-time GPS tracking, meant to be embedded
/// as the body of the role home screens (InDriver-style map-first home).
/// Self-contained: requests the location permission, shows a my-location
/// button (bottom right) and a notice banner when location is unavailable.
class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  late final Future<PmTilesVectorTileProvider> _tileProviderFuture;

  /// peru.pmtiles was generated with the Protomaps Basemap v4 schema
  /// (metadata `version: 4.14.3`), so the theme must be a v4 variant.
  final vtr.Theme _mapTheme = buildPeruMapTheme(
    logger: kDebugMode ? const vtr.Logger.console() : null,
  );

  late AlignOnUpdate _alignPositionOnUpdate;
  late final StreamController<double?> _alignPositionStreamController;
  String? _locationNotice;

  @override
  void initState() {
    super.initState();
    _tileProviderFuture = PmTilesVectorTileProvider.fromSource(_tileSourceUrl);
    _alignPositionOnUpdate = AlignOnUpdate.always;
    _alignPositionStreamController = StreamController<double?>();
    _ensureLocationPermission();
  }

  @override
  void dispose() {
    _alignPositionStreamController.close();
    super.dispose();
  }

  Future<void> _ensureLocationPermission() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showLocationNotice(
          'Activa el servicio de ubicación para ver tu posición.',
        );
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showLocationNotice(
          'Permiso de ubicación denegado. El mapa funcionará sin tu posición.',
        );
      }
    } catch (_) {
      // Platform without geolocation support (e.g. widget tests).
      _showLocationNotice('La ubicación no está disponible en este entorno.');
    }
  }

  void _showLocationNotice(String message) {
    if (!mounted) return;
    setState(() => _locationNotice = message);
  }

  void _followMyLocation() {
    setState(() => _alignPositionOnUpdate = AlignOnUpdate.always);
    _alignPositionStreamController.add(_initialZoom);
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
          children: [
            _buildMap(snapshot.data!),
            if (_locationNotice != null)
              Positioned(
                left: 16,
                right: 16,
                top: 16,
                child: Material(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      _locationNotice!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton(
                heroTag: 'mapViewMyLocation',
                onPressed: _followMyLocation,
                tooltip: 'Mi ubicación',
                child: const Icon(Icons.my_location),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMap(PmTilesVectorTileProvider tileProvider) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: _initialCenter,
        initialZoom: _initialZoom,
        minZoom: _minZoom,
        maxZoom: _maxZoom,
        // A manual drag stops the camera from chasing the GPS position;
        // the my-location button re-enables following.
        onPositionChanged: (position, hasGesture) {
          if (hasGesture && _alignPositionOnUpdate != AlignOnUpdate.never) {
            setState(() => _alignPositionOnUpdate = AlignOnUpdate.never);
          }
        },
      ),
      children: [
        VectorTileLayer(
          theme: _mapTheme,
          tileProviders: TileProviders({'protomaps': tileProvider}),
        ),
        CurrentLocationLayer(
          alignPositionStream: _alignPositionStreamController.stream,
          alignPositionOnUpdate: _alignPositionOnUpdate,
        ),
        RichAttributionWidget(
          attributions: [
            TextSourceAttribution('Protomaps © OpenStreetMap contributors'),
          ],
        ),
      ],
    );
  }
}
