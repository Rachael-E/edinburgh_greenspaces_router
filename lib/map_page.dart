import 'package:flutter/material.dart';
import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:edinburgh_greenspaces_router/widgets/find_route_in_map.dart';
import 'package:edinburgh_greenspaces_router/widgets/map_action_buttons_panel.dart';
import 'package:edinburgh_greenspaces_router/services/mmpk_loader.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _GreenSpaceMapState();
}

class _GreenSpaceMapState extends State<MapPage> with SampleStateSupport {
  Future<MobileMapPackage>? _mobileMapPackageFuture;
  bool? _alreadyDownloaded;

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  void _initAndLoad() async {
    final alreadyDownloaded = await MMPKLoader.isAlreadyDownloaded();
    setState(() {
      _alreadyDownloaded = alreadyDownloaded;
      _mobileMapPackageFuture =
          alreadyDownloaded
              ? MMPKLoader.loadOnly()
              : MMPKLoader.downloadAndLoad();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<MobileMapPackage>(
          future: _mobileMapPackageFuture,
          builder: (context, snapshot) {
            if (_mobileMapPackageFuture == null) {
              // Show a loading indicator until the future is initialized
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 20),
                    Text(
                      _alreadyDownloaded == true
                          ? 'Data already downloaded, loading app...'
                          : 'Downloading data...',
                    ),
                  ],
                ),
              );
            }

            final mmpk = snapshot.data;
            if (mmpk == null || mmpk.maps.isEmpty) {
              return const Center(
                child: Text('No maps found. Check if download succeeded.'),
              );
            }

            final map = mmpk.maps.first;
            final mmpkData = MMPKData(map: map, locatorTask: mmpk.locatorTask);

            return Stack(
              children: [
                FindRouteInMap(
                  mmpkData: mmpkData,
                  actionButtonsBuilder: (context, findRouteInMapState) {
                    return MapActionButtonsPanel(
                      hasSelectedGraphic:
                          findRouteInMapState.selectedGraphic != null,
                      hasAnyGraphics: findRouteInMapState.hasAnyGraphics,
                      onDeleteMarker: findRouteInMapState.deleteMarker,
                      onReset: findRouteInMapState.reset,
                      onShowInfo: () {
                        showDialog(
                          context: context,
                          builder:
                              (context) => AlertDialog(
                                title: const Text('Map Data'),
                                content: Text(map.item?.name ?? 'Unknown'),
                                actions: [
                                  TextButton(
                                    onPressed:
                                        () => Navigator.of(context).pop(),
                                    child: const Text('OK'),
                                  ),
                                ],
                              ),
                        );
                      },
                      mapName: map.item?.name,
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// A page for a specific map loaded from a mobile map package.

mixin SampleStateSupport<T extends StatefulWidget> on State<T> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }
}
