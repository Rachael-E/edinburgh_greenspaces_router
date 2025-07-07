import 'package:flutter/material.dart';
import 'package:arcgis_maps/arcgis_maps.dart';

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
  final _markerOverlay = GraphicsOverlay();
  Graphic? selectedGraphic;
  var _message = '';
  GraphicsOverlay? _routeOverlay;
  RouteTask? _routeTask;
  RouteParameters? _routeParameters;
  var _ready = false;
  Graphic? _fromMarker;
  Graphic? _toMarker;

  TravelMode? _walkingGreenMode;
  TravelMode? _walkingShortestMode;
  TravelMode? _selectedTravelMode;

  final TextEditingController _searchController = TextEditingController();
  List<String> _suggestions = []; // Replace with your suggestion type
  bool _showSuggestions = false;

  TextEditingController _toSearchController = TextEditingController();
  List<String> _toSuggestions = [];
  bool _showToSuggestions = false;

  final _worldLocatorTask = LocatorTask.withUri(
    Uri.parse(
      'https://geocode-api.arcgis.com/arcgis/rest/services/World/GeocodeServer',
    ),
  );

  @override
  void initState() {
    super.initState();
    _mapViewController = ArcGISMapView.createController();
  }

  @override
  void dispose() {
    _mapViewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Edinburgh Greenspace Router')),
      body: Container(
        color: Colors.white,

        child: SafeArea(
          left: false,
          top: false,
          right: false,
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: ArcGISMapView(
                      key: ValueKey(
                        'arcgis_map_view_${widget.mmpkData.map.item?.itemId}',
                      ),

                      controllerProvider: () => _mapViewController,
                      onMapViewReady: onMapViewReady,
                      onTap: onTap,
                    ),
                  ),
                ],
              ),
              if (widget.actionButtonsBuilder != null)
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 24,
                  child: widget.actionButtonsBuilder!(context, this),
                ),
              SafeArea(
                child: IgnorePointer(
                  child: Visibility(
                    visible: _message.isNotEmpty,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      color: Colors.black.withOpacity(0.7),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 80,
                left: 24,
                right: 24,
                child: Material(
                  elevation: 2,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // "From" search box
                        TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search for a place...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: Icon(Icons.search),
                          ),
                          onChanged: _onFromSearchChanged,
                        ),
                        if (_showSuggestions)
                          buildSuggestionsList(
                            suggestions: _suggestions,
                            onSuggestionTap: (suggestion) {
                              _searchController.text = suggestion;
                              setState(() => _showSuggestions = false);
                              geocodeAddress(suggestion);
                              FocusScope.of(context).unfocus();
                            },
                          ),
                        const SizedBox(height: 12),
                        // "To" search box
                        TextField(
                          controller: _toSearchController,
                          decoration: InputDecoration(
                            hintText: 'To...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: Icon(Icons.flag),
                          ),
                          onChanged: _onToSearchChanged,
                        ),
                        if (_showToSuggestions)
                          buildSuggestionsList(
                            suggestions: _toSuggestions,
                            onSuggestionTap: (suggestion) {
                              _toSearchController.text = suggestion;
                              setState(() => _showToSuggestions = false);
                              geocodeAddress(suggestion);
                              FocusScope.of(context).unfocus();
                            },
                          ),
                        const SizedBox(height: 12),
                        // Suggest greener route button
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      _selectedTravelMode ==
                                              _walkingShortestMode
                                          ? Theme.of(
                                            context,
                                          ).colorScheme.primary
                                          : Colors.grey[300],
                                  foregroundColor:
                                      _selectedTravelMode ==
                                              _walkingShortestMode
                                          ? Colors.white
                                          : Colors.black,
                                ),
                                onPressed:
                                    (_markerOverlay.graphics.length >= 2 &&
                                            _walkingShortestMode != null)
                                        ? () async {
                                          setState(() {
                                            _selectedTravelMode =
                                                _walkingShortestMode;
                                          });
                                          await updateRoute();
                                        }
                                        : null,
                                child: const Text('Shortest Route'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      _selectedTravelMode == _walkingGreenMode
                                          ? Theme.of(
                                            context,
                                          ).colorScheme.primary
                                          : Colors.grey[300],
                                  foregroundColor:
                                      _selectedTravelMode == _walkingGreenMode
                                          ? Colors.white
                                          : Colors.black,
                                ),
                                onPressed:
                                    (_markerOverlay.graphics.length >= 2 &&
                                            _walkingGreenMode != null)
                                        ? () async {
                                          setState(() {
                                            _selectedTravelMode =
                                                _walkingGreenMode;
                                          });
                                          await updateRoute();
                                        }
                                        : null,
                                child: const Text('Greenest Route'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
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
      ),
    );
  }

  void onMapViewReady() async {
    final map = widget.mmpkData.map;
    final center = map.initialViewpoint?.targetGeometry.extent.center;
    if (center != null) {
      map.initialViewpoint = Viewpoint.fromCenter(center, scale: 15000.0);
    }
    _mapViewController.arcGISMap = map;
    await _worldLocatorTask.load();

    if (center == null) {
      setState(() => _message = 'Map center not available');
    }

    final symbol = SimpleMarkerSymbol(
      style: SimpleMarkerSymbolStyle.circle,
      color: const Color(0xFF006400), // Dark green
      size: 20,
    );
    _markerOverlay.renderer = SimpleRenderer(symbol: symbol);
    _mapViewController.graphicsOverlays.add(_markerOverlay);

    if (map.transportationNetworks.isNotEmpty) {
      final dataset = map.transportationNetworks.first;
      _routeTask = RouteTask.withDataset(dataset);
      _routeParameters = await _routeTask!.createDefaultParameters();

      final routeTaskInfo = await _routeTask!.getRouteTaskInfo();
      final travelModes = routeTaskInfo.travelModes;
      for (var mode in travelModes) {
        print('Travel mode: ${mode.name}');
      }

      // Store travel modes for later use
      _walkingGreenMode = travelModes.firstWhere(
        (mode) => mode.name == "WalkGreen",
      );
      _walkingShortestMode = travelModes.firstWhere(
        (mode) => mode.name == "WalkShortest",
      );

      _selectedTravelMode = _walkingGreenMode;

      // final driveTimeTravelMode = travelModes.firstWhere(
      //   (mode) => mode.name == "Walking Time",
      // );

      // _routeParameters = await _routeTask!.createDefaultParameters();
      _routeParameters!.travelMode = _selectedTravelMode;

      final routeSymbol = SimpleLineSymbol(
        style: SimpleLineSymbolStyle.solid,
        color: const Color.fromARGB(255, 21, 182, 80),
        width: 5.0,
      );
      // Create a graphics overlay to display the route and add it to the list of overlays.
      _routeOverlay =
          GraphicsOverlay()..renderer = SimpleRenderer(symbol: routeSymbol);
      _mapViewController.graphicsOverlays.add(_routeOverlay!);
    } else {
      print("Map transportation network empty");
    }

    setState(() => _ready = true);
  }

  void onTap(Offset localPosition) async {
    // Deselect any previously selected graphic.
    if (selectedGraphic != null) {
      selectedGraphic!.isSelected = false;
      setState(() => selectedGraphic = null);
    }

    // Perform an identify operation to determine if a graphic was tapped.
    final result = await _mapViewController.identifyGraphicsOverlay(
      _markerOverlay,
      screenPoint: localPosition,
      tolerance: 12.0,
    );

    Graphic? graphicToSelect;
    if (result.graphics.isNotEmpty) {
      graphicToSelect = result.graphics.first;
    } else {
      final location = _mapViewController.screenToLocation(
        screen: localPosition,
      );
      if (location != null) {
        graphicToSelect = Graphic(geometry: location);
        _markerOverlay.graphics.add(graphicToSelect);
        final geometry = graphicToSelect.geometry as ArcGISPoint;
        debugPrint(
          'Added new marker at x: ${geometry.x}, y: ${geometry.y}, spatialReference: ${geometry.spatialReference?.wkid ?? 'unknown'}',
        );
      }
    }
    if (graphicToSelect != null) {
      graphicToSelect.isSelected = true;
      setState(() => selectedGraphic = graphicToSelect);
      await reverseGeocode(graphicToSelect);
    }

    await updateRoute();
  }

  Future<void> reverseGeocode(Graphic graphic) async {
    final reverseGeocodeParameters =
        ReverseGeocodeParameters()
          // ..resultAttributeNames.addAll(['Address', 'City', 'Region'])
          ..maxResults = 1;

    // if (widget.mmpkData.locatorTask == null) {
    //   setState(() => _message = 'No locator task available');
    //   return;
    // }
    // final results = await widget.mmpkData.locatorTask!.reverseGeocode(
    //   location: graphic.geometry as ArcGISPoint,
    //   parameters: reverseGeocodeParameters,
    // );

    final reverseGeocodeResult = await _worldLocatorTask.reverseGeocode(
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
    setState(() => _message = address);
  }

  Future<void> updateRoute() async {
    if (_routeTask == null ||
        _routeParameters == null ||
        _routeOverlay == null ||
        _markerOverlay.graphics.length < 2) {
      _routeOverlay?.graphics.clear();
      return;
    }

    final stops =
        _markerOverlay.graphics
            .map((g) => Stop(g.geometry! as ArcGISPoint))
            .toList();
    _routeParameters!.clearStops();
    _routeParameters!.setStops(stops);

    try {
      // Solve the route.
      _routeParameters!.travelMode = _selectedTravelMode;
      final result = await _routeTask!.solveRoute(_routeParameters!);
      if (result.routes.isNotEmpty) {
        var routeCount = result.routes.length;
        debugPrint('Route found with ${result.routes.length} routes.');
        // If a route was found, display it on the map using the _routeOverlay.
        var firstResultRoute = result.routes.first;
        double? cost;
        try {
          cost = firstResultRoute.getCost(attributeName: 'GreenScoreCost');
          // cost = firstResultRoute.getCost(attributeName: `);
        } on ArcGISException catch (_) {
          cost = firstResultRoute.totalLength;
        }
        if (cost == null) {
          _message = 'Route found, but GreenScore not available';
        }
        setState(() {
          _message = 'Route found with cost: $cost + $routeCount route(s)';
        });
        final routeGeometry = firstResultRoute.routeGeometry;
        _routeOverlay!.graphics.clear();
        _routeOverlay!.graphics.add(Graphic(geometry: routeGeometry));
      }
    } on ArcGISException catch (e) {
      // If an error occurs, clear the route overlay and display the error.
      _routeOverlay!.graphics.clear();
      showError(e);
    }
  }

  void deleteMarker() async {
    // Remove the selected graphic from the location marker overlay.
    _markerOverlay.graphics.remove(selectedGraphic);
    setState(() {
      selectedGraphic = null;
      _message = '';
    });

    // Update the route to account for the deleted marker.
    await updateRoute();
  }

  void reset() {
    // Clear all location markers and the route overlay.
    _markerOverlay.graphics.clear();
    _routeOverlay?.graphics.clear();
    setState(() {
      selectedGraphic = null;
      _message = '';
    });
  }

  void showError(ArcGISException e) {
    if (mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(content: Text(e.message)),
      );
    }
  }

  Future<List<String>> fetchSuggestions(String query) async {
    if (query.isEmpty) return [];
    try {
      final params =
          SuggestParameters()
            ..countryCode = 'GBR'
            ..searchArea = _mapViewController.arcGISMap?.maxExtent;

      final results = await _worldLocatorTask.suggest(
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
      setState(() => _message = 'Geocode suggestion error: $e');
      return [];
    }
  }

  void _onFromSearchChanged(String value) =>
      _handleSearchChanged(value, (results) {
        setState(() {
          _suggestions = results.take(3).toList();
          _showSuggestions = _suggestions.isNotEmpty;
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
    final results = await fetchSuggestions(value);
    updateSuggestions(results);
  }

  Future<void> geocodeAddress(String address) async {
    try {
      final params =
          GeocodeParameters()
            ..countryCode = 'GBR'
            ..searchArea = _mapViewController.arcGISMap?.maxExtent;

      final geocodeResults = await _worldLocatorTask.geocode(
        searchText: address,
        parameters: params,
      );

      if (geocodeResults.isEmpty) {
        setState(() => _message = 'No location found for "$address"');
        return;
      }
      final location = geocodeResults.first.displayLocation;
      if (location == null) {
        setState(() => _message = 'No location found for "$address"');
        return;
      }

      // Create and add a marker at the found location
      final marker = Graphic(geometry: location);
      _markerOverlay.graphics.add(marker);

      setState(() {
        selectedGraphic = marker;
        // Show the first two parts of the address (e.g., street and city)
        final parts = address.split(',');
        if (parts.length >= 2) {
          _message = '${parts[0].trim()}, ${parts[1].trim()}';
        } else {
          _message = address.trim();
        }
      });

      // Zoom to the found location
      await _mapViewController.setViewpointCenter(location, scale: 15000.0);
    } catch (e) {
      setState(() => _message = 'Geocode error: $e');
    }
  }

  Widget buildSuggestionsList({
    required List<String> suggestions,
    required void Function(String) onSuggestionTap,
  }) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 150),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          final suggestion = suggestions[index];
          return ListTile(
            title: Text(suggestion),
            onTap: () => onSuggestionTap(suggestion),
          );
        },
      ),
    );
  }
}

mixin SampleStateSupport<T extends StatefulWidget> on State<T> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }
}
