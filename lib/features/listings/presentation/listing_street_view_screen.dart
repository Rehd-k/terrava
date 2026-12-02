import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:terrava/core/config/app_config.dart';
import 'package:terrava/core/theme/terrava_theme.dart';

class ListingStreetViewScreen extends StatefulWidget {
  const ListingStreetViewScreen({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.title,
  });

  final double latitude;
  final double longitude;
  final String title;

  @override
  State<ListingStreetViewScreen> createState() =>
      _ListingStreetViewScreenState();
}

class _ListingStreetViewScreenState extends State<ListingStreetViewScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TerravaColors.mapCanvas,
      body: Stack(
        children: [
          Positioned.fill(child: _buildMap()),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Material(
                  color: TerravaColors.surfaceContainerLowest,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Material(
                  color: TerravaColors.surfaceContainerLowest.withValues(
                    alpha: 0.94,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap() {
    if (kIsWeb) {
      return const Center(
        child: Text('Maps are available on iOS and Android.'),
      );
    }
    if (AppConfig.mapboxAccessToken.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Mapbox token missing.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return MapWidget(
      key: const ValueKey('listing-street-view'),
      styleUri: MapboxStyles.STANDARD,
      viewport: CameraViewportState(
        center: Point(
          coordinates: Position(widget.longitude, widget.latitude),
        ),
        zoom: 17.5,
        bearing: 20,
        pitch: 65,
      ),
      onMapCreated: _onMapCreated,
    );
  }

  Future<void> _onMapCreated(MapboxMap map) async {
    await map.compass.updateSettings(CompassSettings(enabled: false));
    await map.scaleBar.updateSettings(ScaleBarSettings(enabled: false));
    final circles = await map.annotations.createCircleAnnotationManager();
    await circles.create(
      CircleAnnotationOptions(
        geometry: Point(
          coordinates: Position(widget.longitude, widget.latitude),
        ),
        circleRadius: 8,
        circleColor: 0xFF006C4A,
        circleStrokeWidth: 3,
        circleStrokeColor: 0xFFFFFFFF,
      ),
    );
  }
}
