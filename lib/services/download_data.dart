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

import 'dart:io';
import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:http/http.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

Future<void> downloadData(List<String> portalItemIds) async {
  const portal = 'https://arcgis.com';
  // Location where files are saved to on the device. Persists while the app persists.
  final appDirPath = (await getApplicationDocumentsDirectory()).absolute.path;

  for (final itemId in portalItemIds) {
    final portalItem = PortalItem.withUri(
      Uri.parse('$portal/home/item.html?id=$itemId'),
    );
    if (portalItem == null) {
      debugPrint('PortalItem for $itemId is null');
      continue;
    }
    await portalItem.load();
    final itemName = portalItem.name;
    final filePath = '$appDirPath/$itemName';
    final file = File(filePath);
    if (file.existsSync()) {
      debugPrint('File already exists: $filePath');
      continue;
    }
    final request = await _fetchData(portal, itemId);
    file.createSync(recursive: true);
    file.writeAsBytesSync(request.bodyBytes, flush: true);
  }
}

Future<Response> _fetchData(String portal, String itemId) async {
  return get(Uri.parse('$portal/sharing/rest/content/items/$itemId/data'));
}

Future<bool> isDataAlreadyDownloaded(List<String> filenames) async {
  final appDir = await getApplicationDocumentsDirectory();
  for (final filename in filenames) {
    final file = File('${appDir.path}/$filename');
    if (!file.existsSync()) return false;
  }
  return true;
}
