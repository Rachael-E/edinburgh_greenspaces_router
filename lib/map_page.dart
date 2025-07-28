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

class _GreenSpaceMapState extends State<MapPage> {
  Future<MobileMapPackage>? _mobileMapPackageFuture;
  bool? _alreadyDownloaded;

  String info =
      'This app uses mobile map package data downloaded from ArcGIS Online to find greener walking routes in Edinburgh.'
      'Disclaimer: This app is for inspiration and planning only. Route results may not reflect real-world walkability. The routing does not account for elevation differences (e.g. bridges or underpasses), safe road crossings, or whether streets are pedestrian-only or vehicle-accessible.';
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
                                title: const Text('App Information'),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.info_outline,
                                          color: Colors.blue,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'This app uses mobile map package data downloaded from ArcGIS Online to calculate nature first routes in Edinburgh.',
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 18),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.warning_amber_rounded,
                                          color: Colors.orange,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Disclaimer: This app is for inspiration only. Route results may not reflect real-world walkability. The routing does not account for elevation differences (e.g. bridges or underpasses) or whether streets are pedestrian-only or vehicle-accessible.',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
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
