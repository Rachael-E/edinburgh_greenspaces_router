import 'package:flutter/material.dart';
import 'package:arcgis_maps/arcgis_maps.dart';

class RouteUIController {
  void reset({
    required GraphicsOverlay markerOverlay,
    required GraphicsOverlay? shortestRouteOverlay,
    required GraphicsOverlay? greenestRouteOverlay,
    required TextEditingController fromController,
    required TextEditingController toController,
    required void Function() clearState,
  }) {
    markerOverlay.graphics.clear();
    shortestRouteOverlay?.graphics.clear();
    greenestRouteOverlay?.graphics.clear();
    fromController.clear();
    toController.clear();
    clearState();
  }

  Future<void> deleteMarker({
    required GraphicsOverlay markerOverlay,
    required Graphic? selectedGraphic,
    required Graphic? fromMarker,
    required Graphic? toMarker,
    required TextEditingController fromController,
    required TextEditingController toController,
    required void Function({bool from, bool to}) clearMarkerState,
    required Future<void> Function() updateRoute,
  }) async {
    markerOverlay.graphics.remove(selectedGraphic);
    clearMarkerState(
      from: selectedGraphic == fromMarker,
      to: selectedGraphic == toMarker,
    );
    await updateRoute();
  }
}
