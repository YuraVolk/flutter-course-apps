import 'package:yandex_maps_mapkit/mapkit.dart';

final class MapTapInputListener implements MapInputListener {
  const MapTapInputListener({required this.onTap});

  final void Function(Point point) onTap;

  @override
  void onMapTap(Map map, Point point) {
    onTap(point);
  }

  @override
  void onMapLongTap(Map map, Point point) {}
}
