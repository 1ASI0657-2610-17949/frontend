import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';
import 'package:vector_map_tiles_pmtiles/vector_map_tiles_pmtiles.dart';
import 'package:vector_tile_renderer/vector_tile_renderer.dart' as vtr;

import '../../map/theme/peru_map_theme.dart';

/// Read-only map for a delivery: shows the pickup (restaurant) and shelter
/// markers plus the live courier position. Reuses the same PMTiles source and
/// v4 theme as the rest of the app. Recenters on the courier as it moves.
const String _tileSourceUrl =
    'https://ztreep-geo-maps-tiles.s3.us-east-1.amazonaws.com/protomaps/peru.pmtiles';

class DeliveryTrackingMap extends StatefulWidget {
  const DeliveryTrackingMap({
    super.key,
    required this.pickup,
    required this.shelter,
    this.courier,
  });

  final LatLng pickup;
  final LatLng shelter;
  final LatLng? courier;

  @override
  State<DeliveryTrackingMap> createState() => _DeliveryTrackingMapState();
}

class _DeliveryTrackingMapState extends State<DeliveryTrackingMap> {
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

  @override
  void didUpdateWidget(covariant DeliveryTrackingMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final courier = widget.courier;
    if (courier != null && courier != oldWidget.courier) {
      // Follow the courier as new positions arrive.
      _mapController.move(courier, _mapController.camera.zoom);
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
        return FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: widget.courier ?? widget.pickup,
            initialZoom: 14,
            minZoom: 4,
            maxZoom: 19,
          ),
          children: [
            VectorTileLayer(
              theme: _mapTheme,
              tileProviders: TileProviders({'protomaps': snapshot.data!}),
            ),
            MarkerLayer(markers: _markers()),
          ],
        );
      },
    );
  }

  List<Marker> _markers() {
    final markers = <Marker>[
      _marker(widget.pickup, Icons.restaurant, Colors.deepOrange),
      _marker(widget.shelter, Icons.home, Colors.green),
    ];
    final courier = widget.courier;
    if (courier != null) {
      markers.add(_marker(courier, Icons.local_shipping, Colors.blue));
    }
    return markers;
  }

  Marker _marker(LatLng point, IconData icon, Color color) {
    return Marker(
      point: point,
      width: 40,
      height: 40,
      child: Icon(icon, color: color, size: 34),
    );
  }
}
