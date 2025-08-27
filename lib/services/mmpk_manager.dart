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

import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:http/http.dart';

class MMPKManager {
  static const String _mmpkFilename = 'EdiGreenSpaces.mmpk';
  static const List<String> _downloadIds = ['1dff0347c7e64eb78a65aba363ea081b'];

  Future<void> downloadData(List<String> portalItemIds) async {
    const portal = 'https://arcgis.com';
    final appDirPath = (await getApplicationDocumentsDirectory()).absolute.path;

    for (final itemId in portalItemIds) {
      final portalItem = PortalItem.withUri(
        Uri.parse('$portal/home/item.html?id=$itemId'),
      );
      if (portalItem == null) {
        continue;
      }
      await portalItem.load();
      final itemName = portalItem.name;
      final filePath = '$appDirPath/$itemName';
      final file = File(filePath);
      if (file.existsSync()) {
        continue;
      }
      final request = await get(
        Uri.parse('$portal/sharing/rest/content/items/$itemId/data'),
      );
      file.createSync(recursive: true);
      file.writeAsBytesSync(request.bodyBytes, flush: true);
    }
  }

  Future<bool> isMMPKAlreadyDownloaded([List<String>? filenames]) async {
    final filesToCheck = filenames ?? [_mmpkFilename];
    final appDir = await getApplicationDocumentsDirectory();
    for (final filename in filesToCheck) {
      final file = File('${appDir.path}/$filename');
      if (!file.existsSync()) return false;
    }
    return true;
  }

  Future<MobileMapPackage> downloadAndLoadMMPK() async {
    await downloadData(_downloadIds);
    return await loadMMPK();
  }

  Future<MobileMapPackage> loadMMPK() async {
    final appDir = await getApplicationDocumentsDirectory();
    final mmpkFile = File('${appDir.absolute.path}/$_mmpkFilename');
    final mmpk = MobileMapPackage.withFileUri(mmpkFile.uri);
    await mmpk.load();
    return mmpk;
  }
}
