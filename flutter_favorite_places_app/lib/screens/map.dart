import 'package:flutter/material.dart';
import 'package:flutter_favorite_places_app/classes/map_tap_listener.dart';
import 'package:flutter_favorite_places_app/model/place.dart';
import 'package:yandex_maps_mapkit/mapkit.dart' as ymaps;
import 'package:yandex_maps_mapkit/mapkit_factory.dart';
import 'package:yandex_maps_mapkit/yandex_map.dart';
import 'package:yandex_maps_mapkit/image.dart' as ip;

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    this.location = const PlaceLocation(
      latitude: 37.422,
      longitude: -122.084,
      address: '',
    ),
    this.isSelecting = true,
  });

  final PlaceLocation location;
  final bool isSelecting;

  @override
  State<StatefulWidget> createState() {
    return _MapScreenState();
  }
}

class _MapScreenState extends State<MapScreen> {
  ymaps.MapWindow? _mapWindow;
  ymaps.Point? _pickedLocation;
  ymaps.PlacemarkMapObject? _previousPlacemark;
  late MapTapInputListener _tapListener;

  @override
  void initState() {
    super.initState();
    _tapListener = MapTapInputListener(onTap: (point) {
      print(point);
      _pickedLocation = point;
      if (_previousPlacemark != null) {
        _mapWindow!.map.mapObjects.remove(_previousPlacemark!);
      }

      _previousPlacemark = _mapWindow!.map.mapObjects.addPlacemark()
        ..geometry = point
        ..setIcon(
          ip.ImageProvider.fromImageProvider(
            const AssetImage("assets/image_asset/3.0x/pin_red.png"),
          ),
        );
      _mapWindow!.map.moveWithAnimation(
        ymaps.CameraPosition(
          point,
          zoom: 16.0,
          azimuth: 0.0,
          tilt: 0.0,
        ),
        const ymaps.Animation(ymaps.AnimationType.Linear, duration: 1.0),
      );
    });
  }

  void _onMapCreated(ymaps.MapWindow mapWindow) {
    _mapWindow = mapWindow;
    mapkit.onStart();
    final point = ymaps.Point(
      latitude: widget.location.latitude,
      longitude: widget.location.longitude,
    );

    _mapWindow!.map.move(
      ymaps.CameraPosition(
        point,
        zoom: 16.0,
        azimuth: 0.0,
        tilt: 0.0,
      ),
    );

    if (widget.isSelecting) {
      _mapWindow!.map.addInputListener(_tapListener);
    } else {
      _mapWindow!.map.mapObjects.addPlacemark()
        ..geometry = point
        ..setIcon(
          ip.ImageProvider.fromImageProvider(
            const AssetImage("assets/image_asset/3.0x/pin_red.png"),
          ),
        );
    }
  }

  void _onSave() {
    Navigator.of(context).pop(_pickedLocation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.isSelecting ? 'Pick your Location' : 'Your Location'),
        actions: [
          if (widget.isSelecting)
            IconButton(
              onPressed: _onSave,
              icon: const Icon(Icons.save),
            ),
        ],
      ),
      body: YandexMap(
        onMapCreated: _onMapCreated,
      ),
    );
  }
}
