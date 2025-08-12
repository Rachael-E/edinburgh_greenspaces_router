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
