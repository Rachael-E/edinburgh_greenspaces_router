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
