import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:flutter/material.dart';

class GeocodeHandler {
  final LocatorTask locatorTask;
  final void Function(String) onMessage;
  final void Function(VoidCallback) setState;

  GeocodeHandler({
    required this.locatorTask,
    required this.onMessage,
    required this.setState,
  });

  Future<void> reverseGeocode(Graphic graphic) async {
    final reverseGeocodeParameters = ReverseGeocodeParameters()..maxResults = 1;
    final reverseGeocodeResult = await locatorTask.reverseGeocode(
      location: graphic.geometry as ArcGISPoint,
      parameters: reverseGeocodeParameters,
    );
    final String address;
    if (reverseGeocodeResult.isEmpty) {
      address = 'No address found';
    } else {
      final attributes = reverseGeocodeResult.first.attributes;
      final street = attributes['Address'] as String? ?? '';
      final city = attributes['City'] as String? ?? '';
      final region = attributes['Region'] as String? ?? '';
      address = '$street, $city, $region';
    }
    setState(() => onMessage(address));
  }

  Future<List<String>> fetchSuggestions(
    String query, {
    Geometry? searchArea,
  }) async {
    if (query.isEmpty) return [];
    try {
      final params =
          SuggestParameters()
            ..countryCode = 'GBR'
            ..searchArea = searchArea;
      final results = await locatorTask.suggest(
        searchText: query,
        parameters: params,
      );
      return results.where((s) => s.label.contains(',')).map((s) {
        final parts = s.label.split(',');
        if (parts.length >= 2) {
          return '${parts[0].trim()}, ${parts[1].trim()}';
        }
        return s.label.trim();
      }).toList();
    } catch (e) {
      setState(() => onMessage('Geocode suggestion error: $e'));
      return [];
    }
  }

  Future<GeocodeResult?> geocodeAddress({
    required String address,
    required bool isFrom,
    required Geometry? searchArea,
    required GraphicsOverlay markerOverlay,
    required void Function(Graphic?) setFromMarker,
    required void Function(Graphic?) setToMarker,
    required void Function(Graphic?) setSelectedGraphic,
    required TextEditingController fromSearchController,
    required TextEditingController toSearchController,
  }) async {
    try {
      final params =
          GeocodeParameters()
            ..countryCode = 'GBR'
            ..searchArea = searchArea;
      final geocodeResults = await locatorTask.geocode(
        searchText: address,
        parameters: params,
      );
      if (geocodeResults.isEmpty) {
        setState(() => onMessage('Address not found in map area'));
        return null;
      }
      final location = geocodeResults.first.displayLocation;
      Geometry? projectedLocation = location;
      if (searchArea != null &&
          location != null &&
          location.spatialReference != searchArea.spatialReference &&
          searchArea.spatialReference != null) {
        projectedLocation = GeometryEngine.project(
          location,
          outputSpatialReference: searchArea.spatialReference!,
        );
      }
      if (projectedLocation == null) {
        setState(() => onMessage('Address not found in map area'));
        return null;
      }
      if (searchArea != null &&
          !GeometryEngine.contains(
            geometry1: searchArea,
            geometry2: projectedLocation,
          )) {
        setState(
          () => onMessage('Choose a location within the visible map area'),
        );
        return null;
      }
      if (isFrom) {
        setFromMarker(null);
        final fromMarker = Graphic(geometry: projectedLocation);
        markerOverlay.graphics.add(fromMarker);
        fromMarker.isSelected = true;
        setFromMarker(fromMarker);
        setSelectedGraphic(fromMarker);
        final parts = address.split(',');
        setState(
          () => onMessage(
            parts.length >= 2
                ? '${parts[0].trim()}, ${parts[1].trim()}'
                : address.trim(),
          ),
        );
        fromSearchController.text = address;
      } else {
        setToMarker(null);
        final toMarker = Graphic(geometry: projectedLocation);
        markerOverlay.graphics.add(toMarker);
        toMarker.isSelected = true;
        setToMarker(toMarker);
        setSelectedGraphic(toMarker);
        final parts = address.split(',');
        setState(
          () => onMessage(
            parts.length >= 2
                ? '${parts[0].trim()}, ${parts[1].trim()}'
                : address.trim(),
          ),
        );
        toSearchController.text = address;
      }
      return geocodeResults.first;
    } catch (e) {
      setState(() => onMessage('Geocode error: $e'));
      return null;
    }
  }
}
