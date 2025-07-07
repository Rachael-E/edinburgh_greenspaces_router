import 'package:flutter/material.dart';
import 'package:arcgis_maps/arcgis_maps.dart';
import 'dart:typed_data';
import 'package:edinburgh_greenspaces_router/services/download_data.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:edinburgh_greenspaces_router/widgets/find_route_in_map.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _GreenSpaceMapState();
}

class _GreenSpaceMapState extends State<MapPage> with SampleStateSupport {
  late final Future<MobileMapPackage> _mobileMapPackageFuture;
  bool? _alreadyDownloaded;

  // static const String _mmpkFilename = 'EdinGreenSpaces.mmpk';
  static const String _mmpkFilename = 'EdiGreenSpaces.mmpk';

  @override
  void initState() {
    super.initState();
    _mobileMapPackageFuture = _initAndLoad();
  }

  Future<MobileMapPackage> _initAndLoad() async {
    final alreadyDownloaded = await isDataAlreadyDownloaded([_mmpkFilename]);
    setState(() {
      _alreadyDownloaded = alreadyDownloaded;
    });
    if (!alreadyDownloaded) {
      await downloadData(['1dff0347c7e64eb78a65aba363ea081b']);
      // await downloadData(['bc932584330e4d8bae8ef1f469ce2823']);
    }
    final appDir = await getApplicationDocumentsDirectory();
    final mmpkFile = File('${appDir.absolute.path}/$_mmpkFilename');
    final mmpk = MobileMapPackage.withFileUri(mmpkFile.uri);
    await mmpk.load();
    return mmpk;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<MobileMapPackage>(
          future: _mobileMapPackageFuture,
          builder: (context, snapshot) {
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
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed:
                              findRouteInMapState.selectedGraphic == null
                                  ? null
                                  : findRouteInMapState.deleteMarker,
                          child: const Text('Delete Marker'),
                        ),
                        ElevatedButton(
                          onPressed: findRouteInMapState.reset,
                          child: const Text('Reset'),
                        ),
                        FloatingActionButton(
                          heroTag: 'infoBtn',
                          mini: true,
                          child: const Icon(Icons.info_outline),
                          onPressed: () {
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
                        ),
                      ],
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
