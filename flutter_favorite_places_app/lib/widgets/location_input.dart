import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_favorite_places_app/model/place.dart';
import 'package:flutter_favorite_places_app/screens/map.dart';
import 'package:flutter_favorite_places_app/widgets/location_image.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart';
import 'package:yandex_maps_mapkit/mapkit.dart' as ymaps;

class LocationInput extends StatefulWidget {
  const LocationInput({super.key, required this.onSelectLocation});

  final void Function(PlaceLocation location) onSelectLocation;

  @override
  State<StatefulWidget> createState() {
    return _LocationInputState();
  }
}

class _LocationInputState extends State<LocationInput> {
  PlaceLocation? _pickedLocation;
  var _isGettingLocation = false;

  Future<void> _savePlace(double latitude, double longitude) async {
    final uri = Uri.parse(
      "https://nominatim.openstreetmap.org/reverse?lat=${latitude}&lon=${longitude}&format=json",
    );

    final response = await http.get(
      uri,
      headers: {
        'User-Agent': 'YourAppName/1.0 (your@email.com)',
      },
    );

    if (response.statusCode != 200) {
      setState(() {
        _isGettingLocation = false;
      });

      return;
    }

    final responseData = json.decode(response.body);
    setState(() {
      _pickedLocation = PlaceLocation(
        latitude: latitude,
        longitude: longitude,
        address: responseData["display_name"],
      );

      _isGettingLocation = false;
    });

    widget.onSelectLocation(_pickedLocation!);
  }

  void _getCurrentLocation() async {
    Location location = Location();
    bool serviceEnabled;
    PermissionStatus permissionGranted;
    LocationData locationData;
    serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return;
      }
    }

    permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return;
      }
    }

    setState(() {
      _isGettingLocation = true;
    });

    locationData = await location.getLocation();
    final lat = locationData.latitude;
    final lon = locationData.longitude;
    if (lat == null || lon == null) {
      return;
    }

    _savePlace(lat, lon);
  }

  void _selectOnMap() async {
    final pickedLocation = await Navigator.of(context).push<ymaps.Point>(
      MaterialPageRoute(
        builder: (ctx) => const MapScreen(),
      ),
    );

    if (pickedLocation == null) {
      return;
    }

    _savePlace(pickedLocation.latitude, pickedLocation.longitude);
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (_isGettingLocation) {
      content = const CircularProgressIndicator();
    } else if (_pickedLocation != null) {
      content = LocationImage(
        latitude: _pickedLocation!.latitude,
        longitude: _pickedLocation!.longitude,
      );
    } else {
      content = Text(
        'No location chosen',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      );
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 170,
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
            ),
          ),
          child: Center(
            child: content,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: _getCurrentLocation,
              label: const Text('Get Current Location'),
              icon: const Icon(Icons.location_on),
            ),
            TextButton.icon(
              onPressed: _selectOnMap,
              label: const Text('Select on Map'),
              icon: const Icon(Icons.map),
            ),
          ],
        ),
      ],
    );
  }
}
