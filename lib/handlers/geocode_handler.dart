import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:flutter/material.dart';

class GeocodeHandler {
  final LocatorTask locatorTask;
  final void Function(VoidCallback) setState;

  GeocodeHandler({required this.locatorTask, required this.setState});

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
      debugPrint('Suggestion error: $e');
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
      if (searchArea != null &&
          !GeometryEngine.contains(
            geometry1: searchArea,
            geometry2: projectedLocation as ArcGISPoint,
          )) {
        return null;
      }
      if (isFrom) {
        setFromMarker(null);
        final fromMarker = Graphic(geometry: projectedLocation);
        markerOverlay.graphics.add(fromMarker);
        fromMarker.isSelected = true;
        setFromMarker(fromMarker);
        setSelectedGraphic(fromMarker);
        fromSearchController.text = address;
      } else {
        setToMarker(null);
        final toMarker = Graphic(geometry: projectedLocation);
        markerOverlay.graphics.add(toMarker);
        toMarker.isSelected = true;
        setToMarker(toMarker);
        setSelectedGraphic(toMarker);
        toSearchController.text = address;
      }
      return geocodeResults.first;
    } catch (e) {
      debugPrint('Geocode error: $e');
      return null;
    }
  }
}
