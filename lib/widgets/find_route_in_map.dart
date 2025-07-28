import 'package:flutter/material.dart';
import 'package:arcgis_maps/arcgis_maps.dart';
import 'search_box.dart';
import 'route_info_row.dart';
import '../handlers/geocode_handler.dart';

const String appBarTitle = 'WalkGreen: Edinburgh Greenspaces';

class MMPKData {
  final ArcGISMap map;
  final dynamic locatorTask;

  MMPKData({required this.map, this.locatorTask});
}

class FindRouteInMap extends StatefulWidget {
  final MMPKData mmpkData;
  final Widget Function(BuildContext, FindRouteInMapState)?
  actionButtonsBuilder;

  const FindRouteInMap({
    super.key,
    required this.mmpkData,
    this.actionButtonsBuilder,
  });

  @override
  State<FindRouteInMap> createState() => FindRouteInMapState();
}

class FindRouteInMapState extends State<FindRouteInMap>
    with SampleStateSupport {
  late ArcGISMapViewController _mapViewController;
  final TextEditingController _fromSearchController = TextEditingController();
  final TextEditingController _toSearchController = TextEditingController();

  late ArcGISMap _map;
  final GraphicsOverlay _markerOverlay = GraphicsOverlay();
  GraphicsOverlay? _shortestRouteOverlay;
  GraphicsOverlay? _greenestRouteOverlay;
  FeatureLayer? _featureLayer;

  RouteTask? _routeTask;
  TravelMode? _walkingGreenMode;
  TravelMode? _walkingShortestMode;

  Graphic? selectedGraphic;
  Graphic? _fromMarker;
  Graphic? _toMarker;

  List<String> _fromSuggestions = [];
  bool _showFromSuggestions = false;
  List<String> _toSuggestions = [];
  bool _showToSuggestions = false;

  double? _shortestLengthKm;
  double? _greenestLengthKm;
  double _shortestPercent = 0.0;
  double _greenestPercent = 0.0;
  final double _averageWalkingSpeedKmh = 5.0; // Average walking speed in km/h

  var _ready = false;

  final _worldLocatorTask = LocatorTask.withUri(
    Uri.parse(
      'https://geocode-api.arcgis.com/arcgis/rest/services/World/GeocodeServer',
    ),
  );

  String? _selectedRouteType;

  GeocodeHandler? _geocodeHandler;

  final FocusNode _fromFocusNode = FocusNode();
  final FocusNode _toFocusNode = FocusNode();

  static const String searchPromptMessage = 'Search or tap map to add location';

  @override
  void initState() {
    super.initState();
    _mapViewController = ArcGISMapView.createController();
    _geocodeHandler = GeocodeHandler(
      locatorTask: _worldLocatorTask,
      setState: setState,
    );
    _fromFocusNode.addListener(() {
      if (_fromFocusNode.hasFocus) {
        setState(() => _showToSuggestions = false);
      } else {
        if (_fromMarker == null &&
            _fromSearchController.text.trim().isNotEmpty &&
            _fromSearchController.text != searchPromptMessage) {
          setState(() {
            _fromSearchController.text = searchPromptMessage;
          });
        }
      }
    });
    _toFocusNode.addListener(() {
      if (_toFocusNode.hasFocus) {
        setState(() => _showFromSuggestions = false);
      } else {
        if (_toMarker == null &&
            _toSearchController.text.trim().isNotEmpty &&
            _toSearchController.text != searchPromptMessage) {
          setState(() {
            _toSearchController.text = searchPromptMessage;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _fromFocusNode.dispose();
    _toFocusNode.dispose();
    _mapViewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool showNoOptimumGreenerRoute =
        _shortestPercent.toStringAsFixed(2) ==
        _greenestPercent.toStringAsFixed(2);

    String greenerStatsMessage = setInsightsTextMessage(
      showNoOptimumGreenerRoute,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text(appBarTitle)),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusScope.of(context).unfocus();
          setState(() {
            _showFromSuggestions = false;
            _showToSuggestions = false;
          });
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(
                top: 58,
                left: 5,
                right: 5,
                bottom: 5,
              ),
              child: Material(
                elevation: 2,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SearchBox(
                        controller: _fromSearchController,
                        hintText: setSearchHintText(_fromMarker),
                        showSuggestions: _showFromSuggestions,
                        suggestions: _fromSuggestions,
                        onChanged: _onFromSearchChanged,
                        onSuggestionTap: (suggestion) async {
                          _fromSearchController.text = suggestion;
                          setState(() => _showFromSuggestions = false);
                          await geocodeAddress(suggestion, isFrom: true);
                          if (_fromMarker != null) {
                            setState(() => selectedGraphic = _fromMarker);
                          }
                          await updateRoute();
                          FocusScope.of(context).unfocus();
                        },
                        prefixIcon: Icons.search,
                        focusNode: _fromFocusNode,
                      ),
                      const SizedBox(height: 5),
                      SearchBox(
                        controller: _toSearchController,
                        hintText: setSearchHintText(_toMarker),
                        showSuggestions: _showToSuggestions,
                        suggestions: _toSuggestions,
                        onChanged: _onToSearchChanged,
                        onSuggestionTap: (suggestion) async {
                          _toSearchController.text = suggestion;
                          setState(() => _showToSuggestions = false);
                          await geocodeAddress(suggestion, isFrom: false);
                          if (_toMarker != null) {
                            debugPrint(
                              'Selected to marker: ${_toMarker!.geometry}',
                            );
                            setState(() => selectedGraphic = _toMarker);
                          } else {
                            debugPrint('No to marker selected');
                          }
                          await updateRoute();
                          FocusScope.of(context).unfocus();
                        },
                        prefixIcon: Icons.flag,
                        focusNode: _toFocusNode,
                      ),
                      const SizedBox(height: 5),
                      Column(
                        children: [
                          RouteInfoRow(
                            label: 'Shortest',
                            selected:
                                _selectedRouteType == 'shortest' &&
                                _shortestLengthKm != null,
                            color: Colors.purple,
                            walkingTimeMinutes: getWalkingTimeMinutes(
                              _shortestLengthKm,
                            ),
                            lengthKm: _shortestLengthKm,
                            percentGreen: _shortestPercent,
                            isDisabled: _shortestLengthKm == null,
                            onTap: () {
                              setState(() {
                                if (_selectedRouteType == 'shortest') {
                                  _selectedRouteType = null;
                                  _shortestRouteOverlay?.clearSelection();
                                } else {
                                  _selectedRouteType = 'shortest';
                                  centerOnRoute(_shortestRouteOverlay!);
                                }
                              });
                            },
                            icon: Icons.horizontal_rule,
                          ),
                          const SizedBox(height: 2),
                          RouteInfoRow(
                            label: 'Greenest',
                            selected:
                                _selectedRouteType == 'greenest' &&
                                _greenestLengthKm != null,
                            color: const Color(0xFF15B650),
                            walkingTimeMinutes: getWalkingTimeMinutes(
                              _greenestLengthKm,
                            ),
                            lengthKm: _greenestLengthKm,
                            percentGreen: _greenestPercent,
                            isDisabled:
                                _greenestLengthKm ==
                                null, // Disable if no route
                            onTap: () {
                              setState(() {
                                if (_selectedRouteType == 'greenest') {
                                  _selectedRouteType = null;
                                  _greenestRouteOverlay?.clearSelection();
                                } else {
                                  _selectedRouteType = 'greenest';
                                  centerOnRoute(_greenestRouteOverlay!);
                                }
                              });
                            },
                            icon: Icons.horizontal_rule,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 5.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.insights,
                                  color: const Color.fromARGB(255, 33, 160, 37),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    (_shortestLengthKm == null &&
                                            _greenestLengthKm == null)
                                        ? 'Tap or search for places to draw routes'
                                        : (showNoOptimumGreenerRoute
                                            ? 'No optimum greener route found'
                                            : (greenerStatsMessage.isNotEmpty
                                                ? greenerStatsMessage
                                                : '—')),
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    // textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  ArcGISMapView(
                    key: ValueKey(
                      'arcgis_map_view_${widget.mmpkData.map.item?.itemId}',
                    ),
                    controllerProvider: () => _mapViewController,
                    onMapViewReady: onMapViewReady,
                    onTap: (localPosition) {
                      onTap(localPosition);
                      setState(() {
                        _selectedRouteType = null;
                        _shortestRouteOverlay?.clearSelection();
                        _greenestRouteOverlay?.clearSelection();
                      });
                    },
                  ),
                  if (widget.actionButtonsBuilder != null)
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 12,
                      child: widget.actionButtonsBuilder!(context, this),
                    ),
                  Visibility(
                    visible: !_ready,
                    child: SizedBox.expand(
                      child: Container(
                        color: Colors.white30,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String setInsightsTextMessage(bool showNoOptimumGreenerRoute) {
    String greenerStatsMessage = '';
    if (_shortestLengthKm != null &&
        _greenestLengthKm != null &&
        !showNoOptimumGreenerRoute) {
      final double greenestTime =
          (_greenestLengthKm! / _averageWalkingSpeedKmh) * 60;
      final double shortestTime =
          (_shortestLengthKm! / _averageWalkingSpeedKmh) * 60;
      final double timeDiff = greenestTime - shortestTime;
      final double percentDiff = _greenestPercent - _shortestPercent;
      greenerStatsMessage =
          'Greenest route is ${timeDiff.abs().toStringAsFixed(1)} min ${timeDiff >= 0 ? "longer" : "shorter"} & '
          '${percentDiff.abs().toStringAsFixed(1)}% ${percentDiff >= 0 ? "greener" : "less green"}';
    }
    return greenerStatsMessage;
  }

  double? getWalkingTimeMinutes(double? lengthKm) {
    double? walkingTimeMinutes;

    if (lengthKm != null) {
      walkingTimeMinutes = (lengthKm / _averageWalkingSpeedKmh) * 60;
    }
    return walkingTimeMinutes;
  }

  String setSearchHintText(Graphic? markerGraphic) {
    String searchHintText =
        (markerGraphic == null &&
                _toSearchController.text.trim().isEmpty &&
                !_toFocusNode.hasFocus)
            ? '$searchPromptMessage...'
            : '';
    return searchHintText;
  }

  void onMapViewReady() async {
    _map = widget.mmpkData.map;

    final center = _map.initialViewpoint?.targetGeometry.extent.center;
    if (center != null) {
      _map.initialViewpoint = Viewpoint.fromCenter(center, scale: 15000.0);
    }

    _mapViewController.arcGISMap = _map;
    // _map = map;
    if (_map.operationalLayers.isNotEmpty &&
        _map.operationalLayers[0] is FeatureLayer) {
      _featureLayer = _map.operationalLayers[0] as FeatureLayer;
    }

    await _worldLocatorTask.load();

    final symbol = SimpleMarkerSymbol(
      style: SimpleMarkerSymbolStyle.circle,
      color: const Color(0xFF006400),
      size: 20,
    );
    _markerOverlay.renderer = SimpleRenderer(symbol: symbol);
    _mapViewController.graphicsOverlays.add(_markerOverlay);

    if (_map.transportationNetworks.isNotEmpty) {
      final dataset = _map.transportationNetworks.first;
      _routeTask = RouteTask.withDataset(dataset);
      await _routeTask!.load();
      final routeTaskInfo = _routeTask!.getRouteTaskInfo();

      final travelModes = routeTaskInfo.travelModes;

      _walkingGreenMode = travelModes.firstWhere(
        (mode) => mode.name == "WalkGreen",
      );
      _walkingShortestMode = travelModes.firstWhere(
        (mode) => mode.name == "WalkShortest",
      );

      final purpleLine = SimpleLineSymbol(
        style: SimpleLineSymbolStyle.solid,
        color: Colors.purple.withValues(alpha: 0.4),

        width: 13.0,
      );
      _shortestRouteOverlay =
          GraphicsOverlay()..renderer = SimpleRenderer(symbol: purpleLine);

      final greenLine = SimpleLineSymbol(
        style: SimpleLineSymbolStyle.solid,
        color: const Color(0xFF15B650).withValues(alpha: 0.4),
        width: 13.0,
      );
      _greenestRouteOverlay =
          GraphicsOverlay()..renderer = SimpleRenderer(symbol: greenLine);

      _mapViewController.graphicsOverlays.add(_shortestRouteOverlay!);
      _mapViewController.graphicsOverlays.add(_greenestRouteOverlay!);
    }

    setState(() => _ready = true);
  }

  void onTap(Offset localPosition) async {
    Geometry? featureLayerExtent = _featureLayer?.fullExtent;

    final location = _mapViewController.screenToLocation(screen: localPosition);
    if (featureLayerExtent != null &&
        location != null &&
        !GeometryEngine.contains(
          geometry1: featureLayerExtent,
          geometry2: location,
        )) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Choose a location within the visible map area'),
            duration: Duration(seconds: 2),
          ),
        );
      });
      return;
    }

    if (selectedGraphic != null) {
      selectedGraphic!.isSelected = false;
      setState(() => selectedGraphic = null);
    }

    setState(() {
      _showFromSuggestions = false;
      _showToSuggestions = false;
    });

    final result = await _mapViewController.identifyGraphicsOverlay(
      _markerOverlay,
      screenPoint: localPosition,
      tolerance: 12.0,
    );

    Graphic? graphicToSelect;
    if (result.graphics.isNotEmpty) {
      graphicToSelect = result.graphics.first;
      graphicToSelect.isSelected = true;
      setState(() => selectedGraphic = graphicToSelect);
      return;
    } else {
      if (_fromMarker != null && _toMarker != null) {
        return;
      }

      final location = _mapViewController.screenToLocation(
        screen: localPosition,
      );
      if (location != null) {
        final reverseGeocodeResult = await _worldLocatorTask.reverseGeocode(
          location: location,
          parameters: ReverseGeocodeParameters()..maxResults = 1,
        );

        String address = '';
        if (reverseGeocodeResult.isNotEmpty) {
          final attributes = reverseGeocodeResult.first.attributes;
          final street = attributes['Address'] as String? ?? '';
          final city = attributes['City'] as String? ?? '';
          address =
              street.isNotEmpty && city.isNotEmpty
                  ? '$street, $city'
                  : street + city;
        } else {
          address = 'Unknown location';
        }

        setState(() {
          if (_fromMarker == null) {
            if (_fromMarker != null) {
              _markerOverlay.graphics.remove(_fromMarker);
            }
            _fromMarker = Graphic(geometry: location);
            _markerOverlay.graphics.add(_fromMarker!);
            _fromSearchController.text = address;
          } else if (_toMarker == null) {
            if (_toMarker != null) _markerOverlay.graphics.remove(_toMarker);
            _toMarker = Graphic(geometry: location);
            _markerOverlay.graphics.add(_toMarker!);
            _toSearchController.text = address;
          }
          selectedGraphic = (_toMarker ?? _fromMarker);
        });
        graphicToSelect = _toMarker ?? _fromMarker;
        if (graphicToSelect != null) {
          graphicToSelect.isSelected = true;
          setState(() => selectedGraphic = graphicToSelect);
        }
        await updateRoute();
      }
    }
  }

  Future<void> updateRoute() async {
    if (_routeTask == null || _fromMarker == null || _toMarker == null) {
      _shortestRouteOverlay?.graphics.clear();
      _greenestRouteOverlay?.graphics.clear();
      return;
    }

    final stops = [
      Stop(_fromMarker!.geometry! as ArcGISPoint),
      Stop(_toMarker!.geometry! as ArcGISPoint),
    ];

    try {
      final shortestParams = await _routeTask!.createDefaultParameters();
      shortestParams.clearStops();
      shortestParams.setStops(stops);
      shortestParams.travelMode = _walkingShortestMode!;
      final shortestResult = await _routeTask!.solveRoute(shortestParams);
      _shortestRouteOverlay?.graphics.clear();
      double? shortestLength;
      double shortestPercent = 0.0;

      if (shortestResult.routes.isNotEmpty) {
        final shortestRoute = shortestResult.routes.first;
        final routeGeometry = shortestRoute.routeGeometry;
        _shortestRouteOverlay?.graphics.add(Graphic(geometry: routeGeometry));
        shortestLength = shortestRoute.totalLength;
        shortestPercent = await showRoutePolygonOverlapPercent(
          routeGeometry as Polyline,
        );

        _shortestLengthKm = shortestLength / 1000;
        _shortestPercent = shortestPercent;
      }

      final greenestParams = await _routeTask!.createDefaultParameters();
      greenestParams.clearStops();
      greenestParams.setStops(stops);
      greenestParams.travelMode = _walkingGreenMode!;
      final greenestResult = await _routeTask!.solveRoute(greenestParams);
      _greenestRouteOverlay?.graphics.clear();
      double? greenLength;
      double greenestPercent = 0.0;

      if (greenestResult.routes.isNotEmpty) {
        final greenestRoute = greenestResult.routes.first;
        final routeGeometry = greenestRoute.routeGeometry;
        _greenestRouteOverlay?.graphics.add(Graphic(geometry: routeGeometry));
        greenLength = greenestRoute.totalLength;
        greenestPercent = await showRoutePolygonOverlapPercent(
          routeGeometry as Polyline,
        );

        _greenestLengthKm = greenLength / 1000;
        _greenestPercent = greenestPercent;
      }

      setState(() {
        if (_greenestRouteOverlay != null &&
            _greenestRouteOverlay!.graphics.isNotEmpty) {
          _selectedRouteType = 'greenest';
          centerOnRoute(_greenestRouteOverlay!);
        }
      });
    } on ArcGISException catch (e, stack) {
      _shortestRouteOverlay?.graphics.clear();
      _greenestRouteOverlay?.graphics.clear();
      showError(e);
      print('ArcGIS error: $e\n$stack');
    }
  }

  Future<void> reset() async {
    _markerOverlay.graphics.clear();
    _shortestRouteOverlay?.graphics.clear();
    _greenestRouteOverlay?.graphics.clear();
    final center = _featureLayer?.fullExtent?.center;
    if (center != null) {
      await _mapViewController.setViewpointAnimated(
        Viewpoint.fromCenter(center, scale: 30000.0, rotation: 0),
        duration: 1,
      );
    }
    setState(() {
      selectedGraphic = null;
      _fromMarker = null;
      _toMarker = null;
      _fromSearchController.clear();
      _toSearchController.clear();
      _shortestLengthKm = null;
      _greenestLengthKm = null;
      _shortestPercent = 0.0;
      _greenestPercent = 0.0;
    });
  }

  void deleteMarker() async {
    _markerOverlay.graphics.remove(selectedGraphic);
    setState(() {
      if (selectedGraphic == _fromMarker) {
        _fromMarker = null;
        _fromSearchController.clear();
      } else if (selectedGraphic == _toMarker) {
        _toMarker = null;
        _toSearchController.clear();
      }
      selectedGraphic = null;
    });
    await updateRoute();
  }

  void showError(ArcGISException e) {
    if (mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(content: Text(e.message)),
      );
    }
  }

  Future<List<String>> getAddressSuggestions(String query) async {
    Geometry? featureLayerExtent = _featureLayer?.fullExtent;

    return await _geocodeHandler?.fetchSuggestions(
          query,
          searchArea: featureLayerExtent,
        ) ??
        [];
  }

  void _onFromSearchChanged(String value) =>
      _handleSearchChanged(value, (results) {
        setState(() {
          _fromSuggestions = results.take(3).toList();
          _showFromSuggestions = _fromSuggestions.isNotEmpty;
        });
      });

  void _onToSearchChanged(String value) =>
      _handleSearchChanged(value, (results) {
        setState(() {
          _toSuggestions = results.take(3).toList();
          _showToSuggestions = _toSuggestions.isNotEmpty;
        });
      });

  void _handleSearchChanged(
    String value,
    void Function(List<String>) updateSuggestions,
  ) async {
    if (value.isEmpty) {
      updateSuggestions([]);
      return;
    }
    final results = await getAddressSuggestions(value);
    updateSuggestions(results);
  }

  Future<void> geocodeAddress(String address, {required bool isFrom}) async {
    Geometry? featureLayerExtent = _featureLayer?.fullExtent;

    if (isFrom && _fromMarker != null) {
      _markerOverlay.graphics.remove(_fromMarker);
      _fromMarker = null;
    } else if (!isFrom && _toMarker != null) {
      _markerOverlay.graphics.remove(_toMarker);
      _toMarker = null;
    }

    final geocodeResult = await _geocodeHandler?.geocodeAddress(
      address: address,
      isFrom: isFrom,
      searchArea: featureLayerExtent,
      markerOverlay: _markerOverlay,
      setFromMarker: (g) => setState(() => _fromMarker = g),
      setToMarker: (g) => setState(() => _toMarker = g),
      setSelectedGraphic: (g) => setState(() => selectedGraphic = g),
      fromSearchController: _fromSearchController,
      toSearchController: _toSearchController,
    );
    if (geocodeResult != null && geocodeResult.displayLocation is ArcGISPoint) {
      await _mapViewController.setViewpointCenter(
        geocodeResult.displayLocation as ArcGISPoint,
        scale: 15000.0,
      );
    }
  }

  Future<double> showRoutePolygonOverlapPercent(Geometry routeGeometry) async {
    final featureTable = _featureLayer?.featureTable;

    final queryParams = QueryParameters();
    final queryResult = await featureTable?.queryFeatures(queryParams);
    if (queryResult == null || queryResult.features().isEmpty) {
      return 0.0;
    }
    final polygons =
        queryResult
            .features()
            .map((f) => f.geometry)
            .whereType<Polygon>()
            .toList();
    if (polygons.isEmpty) {
      return 0.0;
    }
    final firstPolygon = polygons.first;
    final unionPolygon = firstPolygon;

    final intersection = GeometryEngine.intersection(
      geometry1: routeGeometry,
      geometry2: unionPolygon,
    );

    final routeLength = GeometryEngine.length(routeGeometry);
    final intersectionLength = GeometryEngine.length(intersection);

    final percent =
        routeLength > 0 ? (intersectionLength / routeLength) * 100 : 0.0;

    return percent;
  }

  Future<void> centerOnRoute(GraphicsOverlay graphicsOverlay) async {
    _shortestRouteOverlay!.clearSelection();

    _greenestRouteOverlay!.clearSelection();

    if (graphicsOverlay.graphics.isEmpty) return;

    final routeGraphic = graphicsOverlay.graphics.first;

    for (final graphic in graphicsOverlay.graphics) {
      graphic.isSelected = false;
    }
    routeGraphic.isSelected = true;

    final geometry = routeGraphic.geometry;
    if (geometry != null) {
      final extent = geometry.extent;
      await _mapViewController.setViewpointGeometry(
        extent,
        paddingInDiPs: 48.0,
      );
      _mapViewController.setViewpointRotation(angleDegrees: 0);
    }

    setState(() {});
  }

  bool get hasAnyGraphics {
    final overlays = [
      _markerOverlay,
      _shortestRouteOverlay,
      _greenestRouteOverlay,
    ];
    for (final overlay in overlays) {
      if (overlay != null && overlay.graphics.isNotEmpty) return true;
    }
    return false;
  }
}

mixin SampleStateSupport<T extends StatefulWidget> on State<T> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }
}
