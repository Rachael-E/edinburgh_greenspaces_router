//  Copyright [2025] [Rachael Ellen]

//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at

//      http://www.apache.org/licenses/LICENSE-2.0

//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.

import 'package:flutter/material.dart';
import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:edinburgh_greenspaces_router/pages/find_route_in_map.dart';
import 'package:edinburgh_greenspaces_router/services/mmpk_manager.dart';

class ManageMMPKPage extends StatefulWidget {
  const ManageMMPKPage({super.key});

  @override
  State<ManageMMPKPage> createState() => _ManageMMPKPageState();
}

class _ManageMMPKPageState extends State<ManageMMPKPage> {
  Future<MobileMapPackage>? _mobileMapPackageFuture;
  bool? _alreadyDownloaded;

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  void _initAndLoad() async {
    final mmpkManager = MMPKManager();

    final alreadyDownloaded = await mmpkManager.isMMPKAlreadyDownloaded();
    setState(() {
      _alreadyDownloaded = alreadyDownloaded;
      _mobileMapPackageFuture =
          alreadyDownloaded
              ? mmpkManager.loadMMPK()
              : mmpkManager.downloadAndLoadMMPK();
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
                child: Text('No data found. Check your internet connection.'),
              );
            }

            final map = mmpk.maps.first;
            final mmpkData = MMPKData(map: map, locatorTask: mmpk.locatorTask);

            return Stack(children: [FindRouteInMap(mmpkData: mmpkData)]);
          },
        ),
      ),
    );
  }
}
