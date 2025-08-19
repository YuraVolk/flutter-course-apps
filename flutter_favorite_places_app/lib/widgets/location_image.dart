import 'package:flutter/material.dart';
import 'package:yandex_maps_mapkit/mapkit.dart';
import 'package:yandex_maps_mapkit/mapkit_factory.dart';
import 'package:yandex_maps_mapkit/yandex_map.dart';
import 'package:yandex_maps_mapkit/image.dart' as ip;

class LocationImage extends StatefulWidget {
  const LocationImage({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  State<StatefulWidget> createState() {
    return _LocationImageState();
  }
}

class _LocationImageState extends State<LocationImage> {
  MapWindow? _mapWindow;

  void _onMapCreated(MapWindow mapWindow) {
    _mapWindow = mapWindow;
    mapkit.onStart();
    final point = Point(latitude: widget.latitude, longitude: widget.longitude);
    _mapWindow!.map.move(
      CameraPosition(
        point,
        zoom: 16.0,
        azimuth: 0.0,
        tilt: 0.0,
      ),
    );

    _mapWindow!.map.mapObjects.addPlacemark()
      ..geometry = point
      ..setIcon(
        ip.ImageProvider.fromImageProvider(
          const AssetImage("assets/image_asset/3.0x/pin_red.png"),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: YandexMap(
        onMapCreated: _onMapCreated,
      ),
    );
  }
}
